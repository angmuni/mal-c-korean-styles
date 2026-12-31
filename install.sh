#!/usr/bin/env bash
# MAL-C(말씨) 전역 설치 스크립트 (macOS, Linux)
# 사용법: ./install.sh [--style 스타일이름] [--uninstall]
set -euo pipefail

rootDir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
styleName=""
defaultStyle="mal-c-embedded-sw"
mode="install"
claudeDir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
codexDir="${CODEX_HOME:-$HOME/.codex}"
geminiDirs=("$HOME/.gemini")
# Gemini CLI는 GEMINI_CLI_HOME이 있으면 그 아래의 .gemini를 읽습니다. Antigravity는 ~/.gemini를 읽습니다.
if [ -n "${GEMINI_CLI_HOME:-}" ] && [ "${GEMINI_CLI_HOME%/}" != "${HOME%/}" ]; then geminiDirs+=("${GEMINI_CLI_HOME%/}/.gemini"); fi
geminiMaxBytes=24000 # Antigravity는 규칙 파일에서 이 크기를 넘는 부분을 읽지 않습니다.
startMark="<!-- mal-c:start -->"
endMark="<!-- mal-c:end -->"

info() { printf '%s\n' "$1"; }
fail() { printf '오류: %s\n' "$1" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --style) [ $# -ge 2 ] || fail "--style 뒤에 스타일 이름을 적으세요."; styleName="$2"; shift 2 ;;
    --uninstall) mode="uninstall"; shift ;;
    *) fail "알 수 없는 옵션입니다: $1" ;;
  esac
done
# 지금 등록된 mal-c 스타일을 찾습니다. 없으면 기본 스타일을 돌려줍니다.
findCurrentStyle() {
  local current=""
  if [ -f "$claudeDir/settings.json" ]; then
    current="$(sed -n 's/.*"outputStyle"[[:space:]]*:[[:space:]]*"\(mal-c-[a-z0-9-]*\)".*/\1/p' "$claudeDir/settings.json" | head -n 1)"
  fi
  if [ -n "$current" ] && [ -f "$rootDir/output-styles/$current.md" ]; then
    printf '%s' "$current"
  else
    printf '%s' "$defaultStyle"
  fi
}

# 번호로 스타일을 고릅니다. curl | bash에서도 입력받도록 /dev/tty를 씁니다.
chooseStyle() {
  local names=() name index answer
  styleName="$(findCurrentStyle)"
  if ! { : < /dev/tty > /dev/tty; } 2>/dev/null; then return 0; fi
  while IFS= read -r name; do names+=("$name"); done < <(
    for name in "$rootDir"/output-styles/*.md; do basename "$name" .md; done | LC_ALL=C sort)
  {
    printf '설치할 스타일을 고르세요.\n'
    index=1
    for name in "${names[@]}"; do
      printf '  %d) %s\n     %s\n' "$index" "$name" "$(sed -n 's/^description: *//p' "$rootDir/output-styles/$name.md" | head -n 1)"
      index=$((index + 1))
    done
  } > /dev/tty
  while true; do
    printf '번호를 입력하세요. Enter만 누르면 %s 스타일을 설치합니다: ' "$styleName" > /dev/tty
    IFS= read -r answer < /dev/tty || { printf '\n' > /dev/tty; return 0; }
    case "$answer" in
      "") return 0 ;;
      [1-9]) if [ "$answer" -le "${#names[@]}" ]; then styleName="${names[$((answer - 1))]}"; return 0; fi ;;
    esac
    printf '1부터 %d까지의 번호를 입력하세요.\n' "${#names[@]}" > /dev/tty
  done
}

if [ -z "$styleName" ]; then
  if [ "$mode" = "install" ]; then chooseStyle; else styleName="$defaultStyle"; fi
fi
case "$styleName" in *[!a-z0-9-]*|"") fail "스타일 이름이 올바르지 않습니다: $styleName" ;; esac
# -explanatory 스타일은 원래 스타일과 짧은 버전을 함께 씁니다.
shortFile="$rootDir/short/${styleName%-explanatory}.md"
[ -f "$rootDir/output-styles/$styleName.md" ] || fail "output-styles 폴더에 $styleName.md가 없습니다."

workDir="$(mktemp -d)"
trap 'rm -rf "$workDir"' EXIT

# 처음 한 번만 원본을 백업합니다.
backupOnce() {
  if [ -f "$1" ] && [ ! -e "$1.mal-c.bak" ]; then cp -p "$1" "$1.mal-c.bak"; fi
}

# settings.json의 outputStyle만 바꿉니다. 빈 값을 받으면 mal-c 스타일일 때만 지웁니다.
editJson() {
  local source="$1" value="$2"
  if command -v jq >/dev/null 2>&1; then
    jq --arg v "$value" 'if type != "object" then error("not an object")
      elif $v != "" then .outputStyle = $v
      elif ((.outputStyle // "") | tostring | startswith("mal-c-")) then del(.outputStyle) else . end' "$source"
  elif command -v node >/dev/null 2>&1; then
    node -e 'const d=JSON.parse(require("fs").readFileSync(0,"utf8").replace(/^\uFEFF/,""));const v=process.argv[1];
      if(!d||typeof d!=="object"||Array.isArray(d))throw new Error("not an object");
      if(v)d.outputStyle=v;else if(String(d.outputStyle||"").startsWith("mal-c-"))delete d.outputStyle;
      process.stdout.write(JSON.stringify(d,null,2)+"\n")' "$value" < "$source"
  elif python3 -c '' >/dev/null 2>&1; then
    python3 -c 'import json,sys
d=json.loads(sys.stdin.buffer.read().decode("utf-8-sig")); v=sys.argv[1]
if not isinstance(d,dict): sys.exit("not an object")
if v: d["outputStyle"]=v
elif str(d.get("outputStyle") or "").startswith("mal-c-"): del d["outputStyle"]
sys.stdout.buffer.write((json.dumps(d,ensure_ascii=False,indent=2)+"\n").encode("utf-8"))' "$value" < "$source"
  else
    info "jq, node, python3 중 하나가 필요합니다." >&2
    return 1
  fi
}

updateSettings() {
  local file="$claudeDir/settings.json" value="$1"
  if [ ! -s "$file" ]; then
    [ -n "$value" ] || return 0
    printf '{\n  "outputStyle": "%s"\n}\n' "$value" > "$file"
    return 0
  fi
  editJson "$file" "$value" > "$workDir/settings.json" ||
    fail "${file}을 수정하지 못했습니다. JSON 문법을 확인한 뒤 다시 실행하세요. 파일은 바꾸지 않았습니다."
  backupOnce "$file"
  cat "$workDir/settings.json" > "$file"
}

# 지침 파일에서 mal-c 구역만 바꿉니다. 두 번째 인자가 없으면 구역을 지웁니다.
updateBlock() {
  local file="$1" source="${2:-}" out="$workDir/block.md"
  : > "$out"
  if [ -f "$file" ]; then
    awk -v s="$startMark" -v e="$endMark" '
      { line=$0; sub(/\r$/,"",line) }
      line==s { if (skip) exit 3; skip=1; next }
      line==e { if (!skip) exit 3; skip=0; next }
      skip { next }
      line=="" { blank=blank $0 "\n"; next }
      { printf "%s%s\n", blank, $0; blank="" }
      END { if (skip) exit 3 }' "$file" > "$out" ||
      fail "${file}의 mal-c 시작과 끝 표시가 맞지 않습니다. 표시를 직접 정리한 뒤 다시 실행하세요."
    backupOnce "$file"
  elif [ -z "$source" ]; then
    return 0
  fi
  if [ -n "$source" ]; then
    if [ -s "$out" ]; then printf '\n' >> "$out"; fi
    { printf '%s\n' "$startMark"; cat "$source"; printf '\n%s\n' "$endMark"; } >> "$out"
  fi
  cat "$out" > "$file"
}

# Codex는 AGENTS.override.md에 내용이 있으면 AGENTS.md를 읽지 않습니다.
codexFile="$codexDir/AGENTS.md"
if [ -s "$codexDir/AGENTS.override.md" ]; then codexFile="$codexDir/AGENTS.override.md"; fi

if [ "$mode" = "uninstall" ]; then
  updateSettings ""
  for source in "$rootDir"/output-styles/*.md; do rm -f "$claudeDir/output-styles/$(basename "$source")"; done
  rm -f "$claudeDir/rules/mal-c.md"
  blockFiles=("$codexDir/AGENTS.md" "$codexDir/AGENTS.override.md")
  for geminiDir in "${geminiDirs[@]}"; do blockFiles+=("$geminiDir/GEMINI.md"); done
  for file in "${blockFiles[@]}"; do
    if [ -f "$file" ] && grep -qF "$startMark" "$file"; then updateBlock "$file"; fi
  done
  info "MAL-C를 제거했습니다. 백업 파일(*.mal-c.bak)은 남겨 두었습니다."
  exit 0
fi

mkdir -p "$claudeDir/output-styles" "$claudeDir/rules"
updateSettings "$styleName"
cp "$rootDir"/output-styles/*.md "$claudeDir/output-styles/"
cp "$shortFile" "$claudeDir/rules/mal-c.md"
info "Claude Code: $styleName 스타일을 기본값으로 등록하고 rule을 설치했습니다."

if [ -d "$codexDir" ]; then
  updateBlock "$codexFile" "$rootDir/instructions/$styleName.md"
  info "Codex: ${codexFile}에 지침을 넣었습니다."
else
  info "Codex: $codexDir 폴더가 없어서 건너뛰었습니다."
fi
for geminiDir in "${geminiDirs[@]}"; do
  if [ ! -d "$geminiDir" ]; then
    info "Antigravity, Gemini CLI: $geminiDir 폴더가 없어서 건너뛰었습니다."
    continue
  fi
  updateBlock "$geminiDir/GEMINI.md" "$rootDir/instructions/$styleName.md"
  info "Antigravity, Gemini CLI: $geminiDir/GEMINI.md에 지침을 넣었습니다."
  fileBytes="$(($(wc -c < "$geminiDir/GEMINI.md")))"
  if [ "$fileBytes" -gt "$geminiMaxBytes" ]; then
    info "경고: 이 파일은 ${fileBytes}바이트입니다. Antigravity는 ${geminiMaxBytes}바이트를 넘는 부분을 읽지 않으므로, 기존 내용을 줄이세요." >&2
  fi
done
info "실행 중인 도구를 다시 시작하면 적용됩니다."
