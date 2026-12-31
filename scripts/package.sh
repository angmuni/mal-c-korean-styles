#!/usr/bin/env bash
# 배포 파일을 dist/에 만듭니다. 사용법: bash scripts/package.sh GitHub계정/저장소
set -euo pipefail
repoName="${1:?GitHub계정/저장소를 적으세요.}"
cd "$(dirname "${BASH_SOURCE[0]}")/.."
node scripts/build.mjs
stageDir="$(mktemp -d)"
trap 'rm -rf "$stageDir" || true' EXIT
mkdir -p dist "$stageDir/mal-c-korean-styles"
cp -R install.ps1 install.sh README.md output-styles instructions skills short "$stageDir/mal-c-korean-styles/"
if [ -f LICENSE ]; then cp LICENSE "$stageDir/mal-c-korean-styles/"; fi
tar -czf - -C "$stageDir" mal-c-korean-styles > dist/mal-c-korean-styles.tar.gz
for name in get.ps1 get.sh; do sed "s|__REPO__|$repoName|" "scripts/$name" > "dist/$name"; done
