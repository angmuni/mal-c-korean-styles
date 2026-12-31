# MAL-C (말씨) - 한국어 출력 스타일 모음

MAL-C는 "말씨"라고 읽습니다. AI가 대화와 문서에서 읽기 쉬운 한국어를 쓰게 하는 지침 모음입니다. Claude, Claude Code, ChatGPT, Codex, Gemini, Antigravity에서 쓸 수 있습니다.

## 스타일 고르기

| 이름 | 설명 |
|--|--|
| `mal-c-embedded-sw` | 임베디드 SW 엔지니어가 한 번 읽고 이해할 수 있는 한국어로 답합니다. |
| `mal-c-sw` | 웹, 앱, 서버 등 여러 분야의 소프트웨어 엔지니어가 이해할 수 있는 한국어로 답합니다. |
| `mal-c-office` | 개발 지식이 없는 직장 동료와 상사가 이해할 수 있게 답하고, 이메일, 보고서, 회의록을 씁니다. |
| `mal-c-personal` | 일상적인 질문에 누구나 이해할 수 있는 쉬운 한국어로 답합니다. |

이름 뒤에 `-explanatory`가 붙은 스타일은 같은 규칙에 더해, 이유를 Insight 블록으로 설명합니다.

| 이름 | Insight 블록에서 설명하는 내용 |
|--|--|
| `mal-c-embedded-sw-explanatory` | 왜 그렇게 구현했는지 설명합니다. |
| `mal-c-sw-explanatory` | 왜 그렇게 구현했는지 설명합니다. |
| `mal-c-office-explanatory` | 문서와 자료를 왜 그렇게 정리하고 판단했는지 설명합니다. |
| `mal-c-personal-explanatory` | 답의 이유와 원리, 알아 두면 도움이 되는 내용을 설명합니다. |

스타일마다 필요한 규칙이 모두 들어 있으므로 하나만 골라서 설치합니다.

## 파일 형식 고르기

같은 스타일을 도구에 맞게 네 가지 형식으로 제공합니다. 아래 폴더는 저장소 안에 있는 원본이며, 설치되는 위치는 "설치 위치" 절에 있습니다.

| 폴더 | 쓰는 곳 |
|--|--|
| `output-styles/` | Claude Code의 output style |
| `instructions/` | 항상 적용되는 지침 파일(`AGENTS.md`, `GEMINI.md`, rule)과 프로젝트 지침 |
| `skills/` | 필요할 때 불러 쓰는 스킬 |
| `short/` | 글자 수 제한이 있는 맞춤 지침 (1,500자 이하) |

`short/`에는 `-explanatory`가 없는 이름만 있습니다. `-explanatory` 스타일은 이름이 같은 원래 스타일의 짧은 버전을 함께 쓰며, 짧은 버전에는 Insight 설명이 없습니다.

## 스크립트로 설치하기 (권장)

Claude Code, Codex, Antigravity, Gemini CLI에 한 번에 전역으로 설치합니다. 최신 릴리스를 내려받아 설치하므로 저장소를 받을 필요가 없습니다.

Windows (PowerShell):

```powershell
irm https://github.com/angmuni/mal-c-korean-styles/releases/latest/download/get.ps1 | iex
```

macOS, Linux:

```bash
curl -fsSL https://github.com/angmuni/mal-c-korean-styles/releases/latest/download/get.sh | bash
```

실행하면 설치할 스타일을 번호로 고를 수 있습니다. 이미 설치한 사용자가 다시 실행하면 쓰고 있는 스타일이 기본값으로 표시되므로, Enter만 눌러 업데이트할 수 있습니다.

번호를 고르지 않고 바로 설치하려면 스타일 이름을 옵션으로 붙입니다. 자동화 스크립트처럼 입력을 받을 수 없는 환경에서는 묻지 않고, 쓰고 있는 스타일이나 `mal-c-embedded-sw`를 설치합니다.

```powershell
& ([scriptblock]::Create((irm https://github.com/angmuni/mal-c-korean-styles/releases/latest/download/get.ps1))) -Style mal-c-embedded-sw-explanatory
```

```bash
curl -fsSL https://github.com/angmuni/mal-c-korean-styles/releases/latest/download/get.sh | bash -s -- --style mal-c-embedded-sw-explanatory
```

내용을 먼저 확인하고 설치하려면 저장소를 내려받은 폴더에서 `powershell -ExecutionPolicy Bypass -File install.ps1`이나 `bash install.sh`를 실행합니다. 옵션은 똑같이 쓸 수 있습니다.

| 하려는 일 | Windows 옵션 | macOS, Linux 옵션 |
|--|--|--|
| 묻지 않고 Insight 설명이 있는 스타일을 설치합니다. | `-Style mal-c-embedded-sw-explanatory` | `--style mal-c-embedded-sw-explanatory` |
| 설치한 내용을 제거합니다. | `-Uninstall` | `--uninstall` |

### 설치 위치

사용자 홈 폴더 아래에 설치하므로 모든 프로젝트에 적용됩니다. `~`는 홈 폴더이고, Windows에서는 `C:\Users\사용자이름`입니다. 예를 들어 `~/.claude/rules/mal-c.md`는 Windows에서 `C:\Users\사용자이름\.claude\rules\mal-c.md`입니다.

| 도구 | 저장소의 원본 | 설치되는 파일 | 설치하는 방식 |
|--|--|--|--|
| Claude Code | `output-styles/` | `~/.claude/output-styles/mal-c-*.md` | 모든 스타일 파일을 복사합니다. |
| Claude Code | 없음 | `~/.claude/settings.json` | 고른 스타일의 이름을 `outputStyle` 값으로 등록합니다. |
| Claude Code | `short/` | `~/.claude/rules/mal-c.md` | 고른 스타일의 짧은 버전을 rule로 복사합니다. |
| Codex | `instructions/` | `~/.codex/AGENTS.md` | 고른 스타일의 전문을 파일 끝에 추가합니다. |
| Antigravity, Gemini CLI | `instructions/` | `~/.gemini/GEMINI.md` | 고른 스타일의 전문을 파일 끝에 추가합니다. |

`instructions/` 폴더 자체는 설치되지 않고, 그 안의 내용만 위 파일에 들어갑니다. `skills/`는 스크립트가 설치하지 않으므로, 스킬로 쓰려면 아래 "직접 설치하기"를 따르세요.

- **설치하지 않는 경우:** `~/.codex`나 `~/.gemini` 폴더가 없으면 그 도구는 건너뜁니다. 도구를 나중에 설치했다면 설치 명령을 다시 실행하세요.
- **기존 내용:** 지우지 않습니다. `settings.json`, `AGENTS.md`, `GEMINI.md`가 이미 있으면 처음 바꾸기 전에 같은 폴더에 `settings.json.mal-c.bak`처럼 백업합니다.
- **추가한 부분:** `AGENTS.md`와 `GEMINI.md`에서는 `<!-- mal-c:start -->`와 `<!-- mal-c:end -->` 사이가 추가한 내용입니다. 다시 설치하면 이 부분만 바뀝니다.
- **Codex의 다른 파일:** 내용이 있는 `~/.codex/AGENTS.override.md`가 있으면 Codex가 `AGENTS.md`를 읽지 않으므로, 그 파일에 추가합니다.
- **폴더를 바꾼 경우:** 환경 변수 `CLAUDE_CONFIG_DIR`이나 `CODEX_HOME`을 설정했으면 `~/.claude`나 `~/.codex` 대신 그 폴더에 설치합니다. `GEMINI_CLI_HOME`을 설정했으면 `~/.gemini`와 `GEMINI_CLI_HOME` 아래의 `.gemini` 폴더에 모두 설치합니다.
- **제거할 때:** 위에서 만들거나 추가한 내용을 지우고, 백업 파일은 남겨 둡니다.

macOS와 Linux에서 `settings.json`이 이미 있으면 `jq`, `node`, `python3` 중 하나가 필요합니다.

### 적용 범위와 한계

이 방식은 스킬과 달리 AI가 불러올지 판단하지 않고, 도구를 시작할 때마다 지침을 읽습니다. 다만 AI가 모든 문장에서 규칙을 지킨다고 보장하지는 못합니다. 프로젝트의 `.claude/settings.json`이나 `.claude/settings.local.json`에 다른 `outputStyle`이 있으면 그 설정이 우선합니다. 이때도 rule로 넣은 짧은 버전은 함께 적용됩니다.

다음 경우에는 지침이 일부만 적용되거나 적용되지 않을 수 있습니다.

- **Antigravity에서 `GEMINI.md`가 24,000바이트를 넘는 경우:** Antigravity가 넘는 부분을 잘라 냅니다. MAL-C 전문은 스타일에 따라 최대 약 16,000바이트이므로, 기존 내용이 8,000바이트를 넘으면 제한을 넘을 수 있습니다. 설치한 뒤 제한을 넘으면 스크립트가 경고를 표시합니다.
- **Gemini CLI의 지침 파일 이름을 바꾼 경우:** 스크립트는 Gemini CLI 설정에서 바꾼 파일 이름을 확인하지 않습니다. 이때는 `instructions/`의 내용을 실제로 쓰는 파일에 직접 넣으세요.

ChatGPT, Claude 앱, Gemini 앱은 스크립트로 설치할 수 없습니다. 휴대폰 앱도 마찬가지이므로 아래 방법으로 직접 넣어야 합니다.

## 직접 설치하기

아래 경로에서 `~`는 사용자 홈 폴더입니다. Windows에서는 `C:\Users\사용자이름`입니다. 이미 있는 `AGENTS.md`나 `GEMINI.md`는 덮어쓰지 말고, 파일 끝에 내용을 붙여 넣으세요.

### Claude Code

1. `output-styles/`에서 고른 파일을 `~/.claude/output-styles/`에 복사합니다.
2. Claude Code를 다시 시작합니다.
3. `/config`를 실행하고 output style에서 스타일을 선택합니다.

다른 output style과 함께 쓰려면 `instructions/`의 파일을 `~/.claude/rules/`에 복사합니다. 이때는 스타일을 선택하지 않아도 항상 적용됩니다.

### Codex

`instructions/`에서 고른 파일의 내용을 `~/.codex/AGENTS.md`에 넣습니다. 필요할 때만 쓰려면 `skills/`에서 고른 폴더를 `~/.agents/skills/`에 복사하고, `$mal-c-embedded-sw`처럼 불러옵니다.

### Antigravity

`instructions/`에서 고른 파일의 내용을 `~/.gemini/GEMINI.md`에 넣습니다. 특정 프로젝트에만 적용하려면 프로젝트 폴더의 `AGENTS.md`에 넣습니다.

기업 라이선스나 유료 API 키로 Gemini CLI를 쓰는 경우에도 `~/.gemini/GEMINI.md`를 함께 사용합니다.

### ChatGPT

1. 설정의 "개인 맞춤 설정"에서 "사용자 지정 지침"을 찾습니다.
2. ChatGPT 항목의 "편집" 버튼을 누릅니다. 휴대폰 앱에서는 설정의 "Customize ChatGPT"에서 "Custom Instructions"를 엽니다.
3. `short/`에서 고른 스타일의 내용을 붙여 넣고 저장합니다. 이미 쓰는 지침이 있으면 그 아래에 붙여 넣습니다.

무료와 Go 요금제에서는 1,500자, Plus 이상에서는 5,000자까지 저장할 수 있습니다. 메뉴 이름은 앱 버전에 따라 다를 수 있습니다.

### Claude 앱

- **모든 대화에 적용:** 설정의 Instructions에 `short/`에서 고른 스타일의 내용을 붙여 넣습니다.
- **프로젝트에만 적용:** 프로젝트 지침에 `instructions/`에서 고른 파일의 내용을 붙여 넣습니다.
- **스킬로 사용:** `skills/`에서 고른 폴더를 폴더째 zip으로 압축해서 올립니다. 코드 실행 기능이 켜져 있어야 합니다.

### Gemini 앱

- **모든 대화에 적용:** 설정의 Personal Intelligence에서 Instructions for Gemini를 열고, `short/`에서 고른 스타일의 내용을 붙여 넣습니다. 공식 문서에는 글자 수 제한이 나오지 않습니다. 저장되지 않으면 내용을 나누어 넣으세요.
- **스킬로 사용:** Customize의 Skills에서 고른 스타일의 `SKILL.md`를 올립니다. zip으로 올릴 때는 `SKILL.md`가 zip의 최상위에 있어야 합니다.

## 스타일 추가하기

`output-styles/`의 파일이 원본입니다. `instructions/`와 `skills/`는 스크립트가 원본에서 만들어 내므로 직접 고치지 않습니다.

1. `output-styles/`에 `mal-c-독자.md` 파일을 추가합니다. 프론트매터의 `name`은 파일 이름과 똑같이 적습니다.
2. `short/`에 이름이 같은 짧은 버전을 1,500자 이하로 작성합니다. Claude Code에 rule로 설치되는 내용입니다.
3. Insight 설명을 더한 스타일이 필요하면 `mal-c-독자-explanatory.md`를 만듭니다. Insight 설명 뒤에는 원래 스타일의 본문을 그대로 넣습니다. 두 본문이 다르면 다음 단계에서 오류가 표시됩니다.
4. Node.js가 설치된 환경에서 `node scripts/build.mjs`를 실행합니다. 글자 수나 파일 크기가 제한을 넘으면 오류가 표시됩니다.

설치 방법은 2026년 12월 31일에 각 도구의 문서를 기준으로 확인했습니다. 도구가 업데이트되면 메뉴 이름이나 경로가 달라질 수 있습니다.

## 릴리스하기

`v1.0.0` 형식의 태그를 GitHub에 올리면 GitHub Actions가 설치 파일을 만들어 릴리스에 등록합니다. 원본을 고친 뒤 `node scripts/build.mjs`를 실행하지 않았으면 릴리스가 중단됩니다.

## 라이선스

[MIT 라이선스](LICENSE)로 배포합니다. 저작권 표시를 유지하면 자유롭게 사용하고 고쳐서 배포할 수 있습니다.
