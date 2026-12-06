/*
 * pdf_extract.js - 브라우저용 PDF 텍스트 추출 모듈 (PDF.js 3.11.174, cdnjs 고정 버전)
 *
 * 전역: window.PdfExtract
 *
 *   PdfExtract.MAX_BYTES = 20 * 1024 * 1024   // 파일 크기 상한
 *   PdfExtract.MAX_PAGES = 100                // 추출할 최대 쪽수 (초과 시 앞 100쪽만)
 *   PdfExtract.MAX_CHARS = 300000             // 추출 텍스트 최대 글자 수
 *
 *   PdfExtract.extractText(file, options) -> Promise<{
 *       text,            // 쪽 순서대로 이어 붙인 텍스트 (쪽 사이는 빈 줄)
 *       pages,           // 실제로 읽은 쪽수
 *       totalPages,      // PDF 전체 쪽수
 *       pagesTruncated,  // 100쪽 초과로 앞 100쪽만 읽었는지
 *       charsTruncated,  // 300,000자 초과로 잘랐는지
 *       chars            // text.length
 *   }>
 *     file:    File (또는 Blob)
 *     options: { onProgress(done, total) }  // 선택. 쪽마다 호출 (total = 읽을 쪽수)
 *
 *   실패 시 Error 를 reject 한다. err.code 와 사용자에게 그대로 보여줄 한국어 err.message:
 *     'NOT_PDF'     PDF 아님
 *     'TOO_LARGE'   20MB 초과
 *     'ENCRYPTED'   암호가 걸린 PDF
 *     'NO_TEXT'     공백 제외 20자 미만 (스캔 이미지 PDF 가능성)
 *     'CORRUPT'     손상되었거나 읽을 수 없음
 *     'LOAD_FAILED' PDF.js 라이브러리를 CDN에서 불러오지 못함
 *
 * 외부 의존성은 PDF.js CDN 뿐이며 프레임워크는 쓰지 않는다. PDF 파일 바이트는 어디로도 전송하지 않는다.
 */
(function (global) {
  'use strict';

  var PDFJS_VERSION = '3.11.174';
  var CDN_BASE = 'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/' + PDFJS_VERSION + '/';
  var LIB_URL = CDN_BASE + 'pdf.min.js';
  var WORKER_URL = CDN_BASE + 'pdf.worker.min.js';
  // cdnjs 는 cmaps 를 제공하지 않아(403) 같은 버전의 jsDelivr(pdfjs-dist) 를 쓴다.
  // 한글/CJK 비임베디드 글꼴 PDF의 글자 복원용이며, 못 불러와도 임베디드 글꼴 PDF는 정상 추출된다.
  var CMAP_URL = 'https://cdn.jsdelivr.net/npm/pdfjs-dist@' + PDFJS_VERSION + '/cmaps/';
  var LOAD_TIMEOUT_MS = 30000;

  var MAX_BYTES = 20 * 1024 * 1024;
  var MAX_PAGES = 100;
  var MAX_CHARS = 300000;
  var MIN_TEXT_CHARS = 20;

  var MESSAGES = {
    NOT_PDF: 'PDF 파일만 올릴 수 있어요.',
    TOO_LARGE: '파일이 너무 커요(최대 20MB). 더 작은 PDF를 올려 주세요.',
    ENCRYPTED: '암호가 걸린 PDF예요. 암호를 해제한 파일을 올려 주세요.',
    NO_TEXT: '텍스트를 거의 읽지 못했어요. 스캔한 이미지 PDF일 수 있어요. 글자를 선택할 수 있는 PDF를 올려 주세요.',
    CORRUPT: 'PDF를 읽지 못했어요. 파일이 손상되었는지 확인해 주세요.',
    LOAD_FAILED: 'PDF 읽기 도구를 불러오지 못했어요. 인터넷 연결을 확인해 주세요.'
  };

  function makeError(code, cause) {
    var err = new Error(MESSAGES[code] || MESSAGES.CORRUPT);
    err.code = code;
    if (cause) { err.cause = cause; }
    return err;
  }

  // ---------------------------------------------------------------- 라이브러리 로드 (한 번만)
  var loadPromise = null;

  function loadLib() {
    if (loadPromise) { return loadPromise; }
    loadPromise = new Promise(function (resolve, reject) {
      function ready() {
        try {
          global.pdfjsLib.GlobalWorkerOptions.workerSrc = WORKER_URL;
          resolve(global.pdfjsLib);
        } catch (e) {
          reject(makeError('LOAD_FAILED', e));
        }
      }
      if (global.pdfjsLib) { ready(); return; }

      var done = false;
      var script = document.createElement('script');
      var timer = setTimeout(function () {
        if (done) { return; }
        done = true;
        script.remove();
        reject(makeError('LOAD_FAILED'));
      }, LOAD_TIMEOUT_MS);

      script.src = LIB_URL;
      script.async = true;
      script.onload = function () {
        if (done) { return; }
        done = true;
        clearTimeout(timer);
        if (global.pdfjsLib) { ready(); } else { reject(makeError('LOAD_FAILED')); }
      };
      script.onerror = function () {
        if (done) { return; }
        done = true;
        clearTimeout(timer);
        script.remove();
        reject(makeError('LOAD_FAILED'));
      };
      document.head.appendChild(script);
    }).catch(function (err) {
      loadPromise = null;   // 실패하면 다음 시도에서 다시 로드할 수 있게 한다
      throw err;
    });
    return loadPromise;
  }

  // ---------------------------------------------------------------- 파일 검사
  function isPdfByNameOrType(file) {
    var name = String(file.name || '').toLowerCase();
    var type = String(file.type || '').toLowerCase();
    return /\.pdf$/.test(name) || type === 'application/pdf';
  }

  function readBuffer(blob) {
    if (typeof blob.arrayBuffer === 'function') { return blob.arrayBuffer(); }
    return new Promise(function (resolve, reject) {
      var fr = new FileReader();
      fr.onload = function () { resolve(fr.result); };
      fr.onerror = function () { reject(fr.error || new Error('read failed')); };
      fr.readAsArrayBuffer(blob);
    });
  }

  function hasPdfSignature(buf) {
    var b = new Uint8Array(buf, 0, Math.min(4, buf.byteLength));
    return b.length === 4 && b[0] === 0x25 && b[1] === 0x50 && b[2] === 0x44 && b[3] === 0x46; // %PDF
  }

  // ---------------------------------------------------------------- 오류 분류
  function classify(err) {
    if (err && err.code && MESSAGES[err.code] && err instanceof Error && err.message === MESSAGES[err.code]) {
      return err;
    }
    var name = err && err.name;
    var msg = String((err && err.message) || '');
    if (name === 'PasswordException') { return makeError('ENCRYPTED', err); }
    if (/fake worker|importScripts|dynamically imported|Failed to fetch|NetworkError|Loading chunk/i.test(msg)) {
      return makeError('LOAD_FAILED', err);
    }
    return makeError('CORRUPT', err);
  }

  // ---------------------------------------------------------------- 텍스트 정리
  function normalizePage(items) {
    var out = '';
    var lastY = null;
    for (var i = 0; i < items.length; i++) {
      var it = items[i];
      if (!it || typeof it.str !== 'string') { continue; }
      var y = it.transform && it.transform.length > 5 ? it.transform[5] : null;
      if (out && lastY !== null && y !== null && !/\n$/.test(out)) {
        var h = it.height || 0;
        if (h > 0 && Math.abs(y - lastY) > h * 0.6) { out += '\n'; }
      }
      out += it.str;
      if (it.hasEOL) { out += '\n'; }
      if (y !== null) { lastY = y; }
    }
    try { out = out.normalize('NFC'); } catch (e) { /* 무시 */ }
    return out
      .replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g, '')
      .replace(/[  -​  　﻿]/g, ' ')
      .replace(/\r\n?/g, '\n')
      .replace(/[ \t]+/g, ' ')
      .split('\n').map(function (l) { return l.trim(); }).join('\n')
      .replace(/\n{3,}/g, '\n\n')
      .trim();
  }

  function yieldToUi() {
    return new Promise(function (resolve) { setTimeout(resolve, 0); });
  }

  // ---------------------------------------------------------------- 추출
  async function extractText(file, options) {
    var onProgress = options && typeof options.onProgress === 'function' ? options.onProgress : null;
    function progress(done, total) {
      if (!onProgress) { return; }
      try { onProgress(done, total); } catch (e) { /* 콜백 오류는 추출에 영향 없음 */ }
    }

    if (!file || typeof file.size !== 'number' || typeof file.slice !== 'function') {
      throw makeError('NOT_PDF');
    }
    if (file.size > MAX_BYTES) { throw makeError('TOO_LARGE'); }
    if (!isPdfByNameOrType(file)) { throw makeError('NOT_PDF'); }

    var buf;
    try {
      buf = await readBuffer(file);
    } catch (e) {
      throw makeError('CORRUPT', e);
    }
    if (!hasPdfSignature(buf)) { throw makeError('NOT_PDF'); }

    var pdfjs = await loadLib();   // LOAD_FAILED 는 여기서 던져짐

    var task = null;
    var doc = null;
    try {
      task = pdfjs.getDocument({
        data: new Uint8Array(buf),
        cMapUrl: CMAP_URL,
        cMapPacked: true,
        isEvalSupported: false
      });
      try {
        doc = await task.promise;
      } catch (e) {
        throw classify(e);
      }
      buf = null;

      var totalPages = doc.numPages;
      var readCount = Math.min(totalPages, MAX_PAGES);
      var pagesTruncated = totalPages > MAX_PAGES;
      var parts = [];
      var total = 0;
      var charsTruncated = false;
      var processed = 0;
      var failed = 0;

      progress(0, readCount);
      for (var i = 1; i <= readCount; i++) {
        try {
          var page = await doc.getPage(i);
          var content = await page.getTextContent();
          var pageText = normalizePage(content.items || []);
          page.cleanup();
          if (pageText) {
            parts.push(pageText);
            total += pageText.length + (parts.length > 1 ? 2 : 0);
          }
        } catch (e) {
          if (e && e.name === 'PasswordException') { throw classify(e); }
          failed++;   // 한 쪽이 깨져도 나머지는 계속 읽는다
        }
        processed = i;
        progress(i, readCount);
        if (total > MAX_CHARS) { charsTruncated = true; break; }
        await yieldToUi();
      }

      var text = parts.join('\n\n');
      if (text.length > MAX_CHARS) {
        text = text.slice(0, MAX_CHARS);
        charsTruncated = true;
      }

      if (text.replace(/\s/g, '').length < MIN_TEXT_CHARS) {
        if (failed > 0 && failed === processed) { throw makeError('CORRUPT'); }
        throw makeError('NO_TEXT');
      }

      return {
        text: text,
        pages: processed,
        totalPages: totalPages,
        pagesTruncated: pagesTruncated,
        charsTruncated: charsTruncated,
        chars: text.length
      };
    } catch (e) {
      throw classify(e);
    } finally {
      // 메모리 해제
      try { if (doc) { await doc.destroy(); } else if (task) { await task.destroy(); } } catch (e) { /* 무시 */ }
    }
  }

  global.PdfExtract = {
    MAX_BYTES: MAX_BYTES,
    MAX_PAGES: MAX_PAGES,
    MAX_CHARS: MAX_CHARS,
    PDFJS_VERSION: PDFJS_VERSION,
    extractText: extractText
  };
})(window);
