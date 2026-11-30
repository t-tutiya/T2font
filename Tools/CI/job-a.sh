#!/usr/bin/env bash
# Job A（lint と NUnit）の手順の正典。CI（.github/workflows/quality.yml の lint-and-unit）と
# リモートセッションのコンテナ（docs/guides/working-agreement.md「実行環境」②）が同じものを呼ぶ（D-CIQUOTA）。
#
# 使い方: bash Tools/CI/job-a.sh [段...]
#   段を省くと全段を順に回す。段は restore・format・test・editorconfig。
#   CI はステップごとに 1 段ずつ呼ぶ（ログを段ごとに分けて読むため）。
# 道具: dotnet（8.0）・editorconfig-checker。
#   コンテナでは .claude/hooks/session-start.sh が入れる。道具の無い段は失敗する（黙って飛ばさない）。
set -euo pipefail
cd "$(dirname "$0")/../.."

PROJ=Tests/T2font.Tests.csproj
# CI ではテストのログを詳しく出し、コンテナでは文脈を節約して要約だけを出す。
VERBOSITY=${CI:+normal}
VERBOSITY=${VERBOSITY:-minimal}

run_stage() {
  case "$1" in
    restore) dotnet restore "$PROJ" ;;
    # 空白整形の検査だけを掛ける（意味論の修正は Unity を壊す・docs/guides/code-quality.md「dotnet format は whitespace 限定」）。
    format) dotnet format whitespace "$PROJ" --verify-no-changes --no-restore ;;
    test) dotnet test "$PROJ" --no-restore --verbosity "$VERBOSITY" ;;
    # Unity 生成物の除外と indent 検査の無効化は .editorconfig-checker.json が持つ。
    editorconfig) editorconfig-checker ;;
    *)
      echo "job-a.sh: 知らない段です: $1（restore・format・test・editorconfig）" >&2
      exit 2
      ;;
  esac
}

if [ "$#" -eq 0 ]; then
  set -- restore format test editorconfig
fi
for stage in "$@"; do
  echo "== Job A: $stage"
  run_stage "$stage"
done
echo "== Job A: 通った段: $*"
