# MAL-C (말씨) - 한국어 출력 스타일 모음

MAL-C는 "말씨"라고 읽습니다. AI가 대화와 문서에서 읽기 쉬운 한국어를 쓰게 하는 지침 모음입니다. Claude, Claude Code, ChatGPT, Codex, Gemini, Antigravity에서 쓸 수 있습니다.

## 스타일 고르기

| 이름 | 설명 |
|--|--|
| `mal-c-embedded-sw` | 임베디드 SW 엔지니어가 한 번 읽고 이해할 수 있는 한국어로 답합니다. |
| `mal-c-embedded-sw-explanatory` | 위 스타일에 더해, 왜 그렇게 구현했는지를 Insight 블록으로 설명합니다. |

두 번째 스타일에는 첫 번째 스타일의 규칙이 모두 들어 있으므로 하나만 설치합니다.

## 파일 형식 고르기

같은 스타일을 도구에 맞게 네 가지 형식으로 제공합니다.

| 폴더 | 쓰는 곳 |
|--|--|
| `output-styles/` | Claude Code의 output style |
| `instructions/` | 항상 적용되는 지침 파일(`AGENTS.md`, `GEMINI.md`, rule)과 프로젝트 지침 |
| `skills/` | 필요할 때 불러 쓰는 스킬 |
| `short/` | 글자 수 제한이 있는 맞춤 지침 (1,500자 이하) |

`short/`에는 `mal-c-embedded-sw`만 있습니다.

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

스크립트는 다음 내용을 바꿉니다.

| 도구 | 바꾸는 내용 |
|--|--|
| Claude Code | `~/.claude/settings.json`의 `outputStyle`에 스타일을 등록하고, 짧은 버전을 `~/.claude/rules/mal-c.md`에 rule로 넣습니다. |
| Codex | `~/.codex/AGENTS.md`에 전문을 넣습니다. 내용이 있는 `AGENTS.override.md`가 있으면 그 파일에 넣습니다. |
| Antigravity, Gemini CLI | `~/.gemini/GEMINI.md`에 전문을 넣습니다. |

기존 내용은 지우지 않으며, 처음 바꾸기 전에 `*.mal-c.bak` 파일로 백업합니다. 다시 실행하면 MAL-C 구역만 새 내용으로 바뀝니다. 설치되지 않은 도구는 건너뜁니다. macOS와 Linux에서 `settings.json`이 이미 있으면 `jq`, `node`, `python3` 중 하나가 필요합니다.

### 적용 범위와 한계

이 방식은 스킬과 달리 AI가 불러올지 판단하지 않고, 도구를 시작할 때마다 지침을 읽습니다. 다만 AI가 모든 문장에서 규칙을 지킨다고 보장하지는 못합니다. 프로젝트의 `.claude/settings.json`이나 `.claude/settings.local.json`에 다른 `outputStyle`이 있으면 그 설정이 우선합니다. 이때도 rule로 넣은 짧은 버전은 함께 적용됩니다.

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

설정의 개인 맞춤 설정에서 맞춤 지침을 열고, `short/mal-c-embedded-sw.md`의 내용을 붙여 넣습니다. 맞춤 지침은 무료와 Go 요금제에서 1,500자, Plus 이상에서 5,000자까지 저장할 수 있습니다.

### Claude 앱

- **모든 대화에 적용:** 설정의 Instructions에 `short/mal-c-embedded-sw.md`의 내용을 붙여 넣습니다.
- **프로젝트에만 적용:** 프로젝트 지침에 `instructions/`에서 고른 파일의 내용을 붙여 넣습니다.
- **스킬로 사용:** `skills/`에서 고른 폴더를 폴더째 zip으로 압축해서 올립니다. 코드 실행 기능이 켜져 있어야 합니다.

### Gemini 앱

- **모든 대화에 적용:** 설정의 Personal Intelligence에서 Instructions for Gemini를 열고, `short/mal-c-embedded-sw.md`의 내용을 붙여 넣습니다. 공식 문서에는 글자 수 제한이 나오지 않습니다. 저장되지 않으면 내용을 나누어 넣으세요.
- **스킬로 사용:** Customize의 Skills에서 고른 스타일의 `SKILL.md`를 올립니다. zip으로 올릴 때는 `SKILL.md`가 zip의 최상위에 있어야 합니다.

## 스타일 추가하기

`output-styles/`의 파일이 원본입니다. `instructions/`와 `skills/`는 스크립트가 원본에서 만들어 내므로 직접 고치지 않습니다.

1. `output-styles/`에 `mal-c-독자.md` 파일을 추가합니다. 프론트매터의 `name`은 파일 이름과 똑같이 적습니다.
2. 짧은 버전이 필요하면 `short/`에 1,500자 이하로 직접 작성합니다.
3. Node.js가 설치된 환경에서 `node scripts/build.mjs`를 실행합니다. 글자 수나 파일 크기가 제한을 넘으면 오류가 표시됩니다.

설치 방법은 2026년 12월 31일에 각 도구의 문서를 기준으로 확인했습니다. 도구가 업데이트되면 메뉴 이름이나 경로가 달라질 수 있습니다.

## 릴리스하기

`v1.0.0` 형식의 태그를 GitHub에 올리면 GitHub Actions가 설치 파일을 만들어 릴리스에 등록합니다. 원본을 고친 뒤 `node scripts/build.mjs`를 실행하지 않았으면 릴리스가 중단됩니다.

## 라이선스

[MIT 라이선스](LICENSE)로 배포합니다. 저작권 표시를 유지하면 자유롭게 사용하고 고쳐서 배포할 수 있습니다.
