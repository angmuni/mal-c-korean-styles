#!/usr/bin/env bash
# MAL-C(말씨) 한 줄 설치 스크립트 (macOS, Linux). 받은 옵션은 install.sh에 그대로 전달합니다.
set -euo pipefail

# 내려받다가 끊긴 스크립트가 일부만 실행되지 않도록 함수로 감쌉니다.
main() {
  local baseUrl="${MAL_C_BASE_URL:-https://github.com/__REPO__/releases/latest/download}"
  workDir="$(mktemp -d)"
  trap 'rm -rf "$workDir"' EXIT
  curl -fsSL "$baseUrl/mal-c-korean-styles.tar.gz" -o "$workDir/mal-c.tar.gz"
  tar -xzf "$workDir/mal-c.tar.gz" -C "$workDir"
  bash "$workDir/mal-c-korean-styles/install.sh" "$@"
}

main "$@"
