# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Status

**Study-04 is currently under setup** (preliminary phase). The directory contains only configuration files. This project will cover **Chapter 9: Command Chaining Maintenance** from the course materials.

---

## Project Overview

Based on the curriculum structure, Study-04 is intended to demonstrate advanced Claude Code workflows and command chaining:

- **Focus**: Managing complex multi-step automation tasks using Claude Code commands and custom PowerShell scripts
- **Context**: Building on Study-03's teacher dashboard and student data management features
- **Scope**: Command orchestration, error handling, and data pipeline automation

---

## Directory Structure (Planned)

```
Study-04/
├── CLAUDE.md                    # This file
├── .env                         # Configuration (API keys)
├── .claude/
│   └── commands/               # Custom PowerShell command scripts
│       ├── *.ps1               # Individual command implementations
│       └── *.md                # Command documentation
├── scripts/                     # Shared utility scripts
├── data/                        # Data files and examples
└── README.md                    # Project-specific documentation (when created)
```

---

## Key Concepts for Chapter 9

### Command Chaining
- Composing multiple commands/scripts in sequence
- Sharing state between command invocations
- Error propagation and handling across chains
- Logging and audit trails for complex workflows

### Custom Commands
- Creating `.claude/commands/*.ps1` scripts for reusable operations
- Using `$ARGUMENTS`, `$1`, `$2` for parameterization (from Study-03 pattern)
- Command documentation in paired `.md` files
- Integrating with Claude Code's command infrastructure

### Integration Points
- Teacher dashboard automation (from Study-03)
- Student data processing pipelines
- Report generation workflows
- Data validation and verification chains

---

## Development Workflow

### When Starting Development

1. **Define the command scope**
   - Identify multi-step workflows that benefit from automation
   - Document the step sequence and dependencies

2. **Create command infrastructure**
   - Add `.claude/commands/` directory structure
   - Implement individual PowerShell scripts with clear input/output
   - Add `.md` documentation for each command

3. **Design command chaining patterns**
   - Define how commands pass data to each other
   - Implement error handling and rollback mechanisms
   - Consider idempotency where appropriate

4. **Testing strategy**
   - Test individual commands in isolation
   - Test command chains with realistic data
   - Document edge cases and failure scenarios

---

## Common Development Patterns

### Single Command
```powershell
# .claude/commands/process-data.ps1
param([string]$InputFile, [string]$OutputFile)

# Process data from $InputFile
# Write results to $OutputFile
```

### Command Chain
1. `validate-data` → checks input integrity
2. `transform-data` → applies transformations
3. `export-results` → generates output files
4. `generate-report` → creates summary

### Error Handling
- Exit codes for each command (0 = success, non-zero = failure)
- Logging to files or console for debugging
- Graceful degradation where possible

---

## Code Style & Conventions

**PowerShell Scripts**:
- Use `-Confirm:$false` for non-interactive operations
- Escape special characters properly for Windows/PowerShell 5.1
- Handle both string and array outputs correctly
- Document parameter usage with `param()` comments

**Data Files**:
- Use JSON for structured data (compatible with PowerShell 5.1)
- Include schema documentation or comments
- Version data formats when they change

---

## Environment Setup

### API Key Configuration

API 키를 안전하게 관리하기 위한 설정 절차:

#### 1. `.env` 파일 설정
```bash
# .env 파일에 다음을 저장 (절대 git에 커밋 금지)
OPENROUTER_API_KEY=sk-or-v1-your-actual-key-here
```

#### 2. 보안 설정
- ✅ `.gitignore`에 `.env` 추가됨 (자동으로 git 제외)
- ✅ `.env.example` 생성됨 (구조 문서화용, 실제 키 없음)
- ✅ 개인 PC에서만 `.env` 파일 유지

#### 3. PowerShell에서 환경 변수 로드

**스크립트에서 사용:**
```powershell
# .env 파일에서 환경 변수 로드
if (Test-Path .env) {
    $envContent = Get-Content .env
    foreach ($line in $envContent) {
        if ($line -match '^\s*#' -or $line -match '^\s*$') { continue }
        $parts = $line -split '=', 2
        if ($parts.Count -eq 2) {
            $varName = $parts[0].Trim()
            $varValue = $parts[1].Trim()
            Set-Item -Path env:$varName -Value $varValue
        }
    }
}

# API 키 접근
$apiKey = $env:OPENROUTER_API_KEY
if (-not $apiKey) {
    Write-Error ".env 파일에서 OPENROUTER_API_KEY를 찾을 수 없습니다"
    exit 1
}
```

#### 4. Claude Code에서 사용

Claude Code의 명령어나 스크립트에서:
```powershell
# 환경 변수는 자동으로 사용 가능
$headers = @{
    "Authorization" = "Bearer $env:OPENROUTER_API_KEY"
    "Content-Type" = "application/json"
}

$body = @{
    "model" = "claude-opus-5-5"
    "messages" = @(
        @{ "role" = "user"; "content" = "Hello" }
    )
} | ConvertTo-Json

$response = Invoke-RestMethod `
    -Uri "https://openrouter.ai/api/v1/chat/completions" `
    -Method Post `
    -Headers $headers `
    -Body $body
```

### Environment Variables Reference

| 변수명 | 설명 | 필수 | 예시 |
|--------|------|------|------|
| `OPENROUTER_API_KEY` | OpenRouter API 키 | ✅ | `sk-or-v1-...` |
| `OPENROUTER_MODEL` | 사용할 모델 | ❌ | `claude-opus-5-5` |
| `LOG_LEVEL` | 로깅 레벨 | ❌ | `info`, `debug` |

---

## References & Dependencies

- **Study-03**: Teacher dashboard commands and student data structures
- **Course Materials**: Chapter 9 — Command Chaining Maintenance
- **OpenRouter**: https://openrouter.ai (API 키 발급)
- **API Documentation**: https://openrouter.ai/api/docs

---

## Next Steps

1. Define specific automation workflows for Study-04
2. Create initial command structure in `.claude/commands/`
3. Implement data processing pipelines
4. Document command usage and integration patterns
5. Test command chains with realistic scenarios

---

**Status**: Setup Phase  
**Last Updated**: 2026-12-06
