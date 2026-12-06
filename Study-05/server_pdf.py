# -*- coding: utf-8 -*-
"""PDF 요약 AI 로컬 서버 (Python 표준 라이브러리만 사용).

브라우저(PDF.js로 텍스트 추출) <-> 이 서버(127.0.0.1:8766) <-> summarizer.py(OpenRouter)

- API 키는 같은 폴더의 .env 에서만 읽고, 출력/로그/응답 어디에도 포함하지 않는다.
- 문서 내용(text)과 파일명은 로그/디스크에 남기지 않는다. 로그에는 메서드, 경로, 상태코드만 남긴다.
- summarizer 인터페이스:
    from summarizer import summarize, SummarizeError
    summarize(text, mode, api_key) -> {"summary": str, "model": str}
    SummarizeError(status, message, detail="")  (속성 .status/.message/.detail)
"""
import json
import socket
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HOST = "127.0.0.1"
PORT = 8766
BASE_DIR = Path(__file__).resolve().parent

MAX_BODY_BYTES = 2 * 1024 * 1024      # 요청 본문 상한 2MB
MAX_TEXT_CHARS = 300_000              # text 수신 상한
MODEL_CHARS = 30_000                  # 모델에 전달하는 최대 글자 수
MIN_TEXT_CHARS = 20                   # 공백 제외 최소 글자 수
MAX_DRAIN_BYTES = 16 * 1024 * 1024    # 413 응답 전에 버리고 읽어 줄 최대 바이트
BODY_READ_DEADLINE_SEC = 30           # 본문 전체 수신 제한 시간
VALID_MODES = ("normal", "brief", "detailed")

# 정적 파일 화이트리스트: 요청 경로 -> (파일명, Content-Type). 이 목록 밖은 전부 404.
STATIC_ROUTES = {
    "/": ("index_pdf.html", "text/html; charset=utf-8"),
    "/index_pdf.html": ("index_pdf.html", "text/html; charset=utf-8"),
    "/pdf_extract.js": ("pdf_extract.js", "application/javascript; charset=utf-8"),
}

MSG_BAD_REQUEST = "요청 내용이 올바르지 않아요. 페이지를 새로고침한 뒤 다시 시도해 주세요."
MSG_TOO_SHORT = "텍스트를 거의 읽지 못했어요. 스캔한 이미지 PDF일 수 있어요. 글자를 선택할 수 있는 PDF를 올려 주세요."
MSG_TOO_LARGE = "문서가 너무 커요. 쪽수를 줄이거나 일부만 나눠서 올려 주세요."
MSG_BUSY = "지금 무료 AI 사용량이 많아요. 1~2분 뒤에 다시 시도해 주세요."
MSG_NO_KEY = "서버 설정에 문제가 있어요. .env 파일에 OPENROUTER_API_KEY가 있는지 확인해 주세요."
MSG_UPSTREAM = "AI가 요약을 만들지 못했어요. 잠시 후 다시 시도해 주세요."
MSG_INTERNAL = "서버 내부에 문제가 생겼어요. 잠시 후 다시 시도해 주세요."
MSG_METHOD = "지원하지 않는 요청이에요."
MSG_NOT_FOUND = "찾을 수 없는 주소예요."
MSG_FORBIDDEN = "허용되지 않은 접속 경로예요. http://localhost:8766 으로 접속해 주세요."

# 다른 웹사이트가 브라우저를 통해 이 로컬 서버로 요약을 요청(무료 한도 소진)하거나
# DNS rebinding 으로 접근하는 것을 막기 위한 허용 목록.
ALLOWED_HOSTS = {f"localhost:{PORT}", f"127.0.0.1:{PORT}"}
ALLOWED_ORIGINS = {f"http://localhost:{PORT}", f"http://127.0.0.1:{PORT}"}

# 요약은 한 번에 하나만 처리(무료 모델 한도 보호). 진행 중 추가 요청은 429.
_SUMMARY_LOCK = threading.Lock()


# ---------------------------------------------------------------- .env 처리
def read_api_key() -> str:
    """.env 에서 OPENROUTER_API_KEY 만 직접 파싱해 돌려준다(요청마다 읽어 재시작 없이 반영)."""
    try:
        raw = (BASE_DIR / ".env").read_text(encoding="utf-8-sig")
    except OSError:
        return ""
    for line in raw.splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        if line.lower().startswith("export "):
            line = line[7:].strip()
        name, _, value = line.partition("=")
        if name.strip() != "OPENROUTER_API_KEY":
            continue
        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
            value = value[1:-1]
        return value.strip()
    return ""


def scrub(text, key: str = "", limit: int = 200) -> str:
    """detail 용 문자열 정리: 줄바꿈 제거, 길이 제한, 키가 섞여 있으면 가림."""
    s = " ".join(str(text if text is not None else "").split())[:limit]
    if key:
        s = s.replace(key, "***")
    return s


# ---------------------------------------------------------------- summarizer 로딩
_summarizer_mod = None


def load_summarizer():
    """summarizer 를 지연 import. 아직 없거나 오류면 (None, None) -> 요약 요청 시 500."""
    global _summarizer_mod
    if _summarizer_mod is None:
        try:
            if str(BASE_DIR) not in sys.path:
                sys.path.insert(0, str(BASE_DIR))
            import summarizer  # noqa: WPS433
            summarizer.summarize  # noqa: B018  (존재 확인)
            summarizer.SummarizeError  # noqa: B018
            _summarizer_mod = summarizer
        except Exception:  # noqa: BLE001  (파일 없음, 문법 오류 등 모두 포함)
            return None
    return _summarizer_mod


# ---------------------------------------------------------------- HTTP 핸들러
class Handler(BaseHTTPRequestHandler):
    server_version = "PdfSummary/1.0"
    timeout = 15  # 요청을 느리게/덜 보내는 연결이 스레드를 붙잡지 않도록

    # 로그: 메서드/경로/상태코드만. 본문, 파일명은 절대 남기지 않는다.
    def log_message(self, fmt, *args):  # noqa: D401
        pass

    def log_request(self, code="-", size="-"):
        path = (self.path or "").split("?", 1)[0][:100]
        print(f"[요청] {self.command} {path} -> {code}", flush=True)

    def log_error(self, fmt, *args):
        try:
            msg = (fmt % args)[:100]
        except Exception:  # noqa: BLE001
            msg = "요청 처리 오류"
        print("[경고] " + msg.replace("\n", " "), flush=True)

    def _send(self, status: int, body: bytes, ctype: str) -> None:
        self.send_response(status)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("X-Frame-Options", "DENY")
        self.send_header("Referrer-Policy", "no-referrer")
        self.end_headers()
        self.wfile.write(body)

    def _json(self, status: int, obj: dict) -> None:
        self._send(status, json.dumps(obj, ensure_ascii=False).encode("utf-8"),
                   "application/json; charset=utf-8")

    def _err(self, status: int, error: str, detail: str) -> None:
        self._json(status, {"error": error, "detail": detail})

    @staticmethod
    def _path(raw: str) -> str:
        return raw.split("?", 1)[0].split("#", 1)[0]

    # ---- GET
    def do_GET(self):
        try:
            path = self._path(self.path)
            if path == "/api/health":
                return self._json(200, {"ok": True, "has_key": bool(read_api_key())})
            if path == "/api/summarize":
                return self._method_not_allowed()
            route = STATIC_ROUTES.get(path)  # 정확히 일치하는 경로만. 디코딩/정규화 안 함 -> 경로 탈출 불가
            if route is None:
                return self._err(404, MSG_NOT_FOUND, "not found")
            filename, ctype = route
            try:
                data = (BASE_DIR / filename).read_bytes()
            except OSError:
                return self._err(404, MSG_NOT_FOUND, "not found")
            return self._send(200, data, ctype)
        except (BrokenPipeError, ConnectionError, socket.timeout):
            return
        except Exception as e:  # noqa: BLE001
            self._safe_err(500, MSG_INTERNAL, type(e).__name__)

    # ---- 허용되지 않는 메서드
    def _method_not_allowed(self):
        try:
            self._err(405, MSG_METHOD, "method not allowed")
        except (BrokenPipeError, ConnectionError, socket.timeout):
            pass

    do_PUT = do_DELETE = do_PATCH = do_OPTIONS = do_HEAD = _method_not_allowed

    def _safe_err(self, status, error, detail):
        try:
            self._err(status, error, detail)
        except Exception:  # noqa: BLE001
            pass

    # ---- 본문 읽기
    def _read_body(self, length: int):
        """제한 시간 안에 length 바이트를 읽는다. 실패하면 None."""
        deadline = time.monotonic() + BODY_READ_DEADLINE_SEC
        chunks, remaining = [], length
        while remaining > 0:
            if time.monotonic() > deadline:
                return None
            chunk = self.rfile.read(min(65536, remaining))
            if not chunk:
                return None
            chunks.append(chunk)
            remaining -= len(chunk)
        return b"".join(chunks)

    def _drain(self, length: int) -> None:
        """413 응답 전에 본문을 버려, 연결 리셋으로 응답이 유실되는 것을 막는다."""
        if length > MAX_DRAIN_BYTES:
            return
        deadline = time.monotonic() + BODY_READ_DEADLINE_SEC
        remaining = length
        try:
            while remaining > 0 and time.monotonic() < deadline:
                chunk = self.rfile.read(min(65536, remaining))
                if not chunk:
                    break
                remaining -= len(chunk)
        except (OSError, ValueError):
            pass

    # ---- POST
    def do_POST(self):
        try:
            self._handle_post()
        except (BrokenPipeError, ConnectionError, socket.timeout):
            return
        except Exception as e:  # noqa: BLE001
            self._safe_err(500, MSG_INTERNAL, type(e).__name__)

    def _handle_post(self):
        path = self._path(self.path)
        if path == "/api/health" or path in STATIC_ROUTES:
            return self._method_not_allowed()
        if path != "/api/summarize":
            return self._err(404, MSG_NOT_FOUND, "not found")

        self.close_connection = True
        host = (self.headers.get("Host") or "").strip().lower()
        origin = self.headers.get("Origin")
        if (host and host not in ALLOWED_HOSTS) or (origin is not None and origin.strip().lower() not in ALLOWED_ORIGINS):
            return self._err(403, MSG_FORBIDDEN, "forbidden origin")
        raw_len = self.headers.get("Content-Length")
        if raw_len is None or not raw_len.strip().isdigit() or not raw_len.strip().isascii():
            return self._err(400, MSG_BAD_REQUEST, "invalid content-length")
        length = int(raw_len.strip())
        if length > MAX_BODY_BYTES:
            self._drain(length)
            return self._err(413, MSG_TOO_LARGE, "body too large")
        if length == 0:
            return self._err(400, MSG_BAD_REQUEST, "empty body")

        raw = self._read_body(length)
        if raw is None:
            return self._err(400, MSG_BAD_REQUEST, "body read failed")
        try:
            body = json.loads(raw.decode("utf-8"))
        except (ValueError, UnicodeDecodeError):
            return self._err(400, MSG_BAD_REQUEST, "invalid json")
        del raw
        if not isinstance(body, dict):
            return self._err(400, MSG_BAD_REQUEST, "body must be object")

        text = body.get("text")
        if not isinstance(text, str):
            return self._err(400, MSG_BAD_REQUEST, "text missing or not string")
        mode = body.get("mode")
        if not isinstance(mode, str) or mode not in VALID_MODES:
            return self._err(400, MSG_BAD_REQUEST, "invalid mode")
        # filename 은 표시용 선택값. 검증만 하고 저장/로그/모델 전달은 하지 않는다.
        filename = body.get("filename")
        if filename is not None and not isinstance(filename, str):
            return self._err(400, MSG_BAD_REQUEST, "filename must be string")

        input_chars = len(text)
        if input_chars > MAX_TEXT_CHARS:
            return self._err(413, MSG_TOO_LARGE, "text too large")
        if len("".join(text.split())) < MIN_TEXT_CHARS:
            return self._err(400, MSG_TOO_SHORT, "text too short")

        key = read_api_key()
        if not key:
            return self._err(500, MSG_NO_KEY, "api key missing")
        mod = load_summarizer()
        if mod is None:
            return self._err(500, MSG_INTERNAL, "summarizer unavailable")

        truncated = input_chars > MODEL_CHARS
        used_text = text[:MODEL_CHARS]
        used_chars = len(used_text)

        if not _SUMMARY_LOCK.acquire(blocking=False):
            return self._err(429, MSG_BUSY, "server busy")
        try:
            try:
                result = mod.summarize(used_text, mode, key)
            except mod.SummarizeError as e:
                status = getattr(e, "status", 502)
                if not isinstance(status, int) or not 400 <= status <= 599:
                    status = 502
                message = getattr(e, "message", "")
                if not isinstance(message, str) or not message.strip():
                    message = MSG_UPSTREAM
                return self._err(status, message, scrub(getattr(e, "detail", ""), key))
            except Exception as e:  # noqa: BLE001
                return self._err(502, MSG_UPSTREAM, "unexpected " + type(e).__name__)
        finally:
            _SUMMARY_LOCK.release()
            used_text = None

        summary = result.get("summary") if isinstance(result, dict) else None
        if not isinstance(summary, str) or not summary.strip():
            return self._err(502, MSG_UPSTREAM, "empty summary")
        model = result.get("model")
        return self._json(200, {
            "summary": summary,
            "mode": mode,
            "model": model if isinstance(model, str) else "",
            "truncated": truncated,
            "cut": bool(result.get("cut")),
            "input_chars": input_chars,
            "used_chars": used_chars,
        })


class Server(ThreadingHTTPServer):
    daemon_threads = True
    # Windows 에서 SO_REUSEADDR 은 사용 중인 포트에도 바인딩을 허용하므로 끈다.
    allow_reuse_address = False

    def server_bind(self):
        excl = getattr(socket, "SO_EXCLUSIVEADDRUSE", None)
        if excl is not None:
            try:
                self.socket.setsockopt(socket.SOL_SOCKET, excl, 1)
            except OSError:
                pass
        super().server_bind()


def main() -> None:
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8")
        except Exception:  # noqa: BLE001
            pass
    try:
        httpd = Server((HOST, PORT), Handler)
    except OSError:
        print(f"[오류] 포트 {PORT}이 이미 사용 중이에요. 다른 요약 서버가 켜져 있는지 확인해 주세요.")
        sys.exit(1)
    print("PDF 요약 AI 서버를 시작했어요.")
    print(f"브라우저에서 http://localhost:{PORT} 로 접속하세요.")
    print("API 키: " + ("확인됨" if read_api_key() else "없음 (.env에 OPENROUTER_API_KEY 필요)"))
    print("종료하려면 Ctrl+C 를 누르세요.")
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n서버를 종료합니다.")
    finally:
        httpd.server_close()


if __name__ == "__main__":
    main()
