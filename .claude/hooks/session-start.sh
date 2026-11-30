#!/bin/bash
# SessionStart フック（リモートセッション専用・D-ENV3／D-CIQUOTA）
#
# 目的: リモート環境（claude.ai/code = Web/デスクトップ/スマホ）で Job A（lint と NUnit）をコンテナ内で回せるようにする。
#  1. Job A の道具を入れる——.NET SDK 8 と editorconfig-checker（Go のモジュールのプロキシ経由）
#  2. 成否にかかわらず「この環境で実行できる検証」をセッション冒頭のコンテキストへ出力する
#     （Claude はこの出力を環境判定の正とし、実行不可な検証を試行しない）
#
# 道具の取得元がネットワークポリシーで遮断されている場合、導入は失敗する。その場合も本フックは
# エラー終了せず、足りない段を通知して正常終了する（graceful degradation）。
# 足りない段は push → CI の手動実行（検証経路③・D-ENV4）で回せる。ただし CI の分の無料枠はアカウントの
# リポジトリ全体で共有するので、コンテナで回せる段は CI へ回さない（D-CIQUOTA）。
set -uo pipefail

TEST_PROJECT="Tests/T2font.Tests.csproj"

# ローカル PC（dotnet/Unity 完備）では何もしない
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

LOG=/tmp/session-start.log
: > "$LOG"

add_path() {
  export PATH="$1:$PATH"
  if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
    echo "export PATH=\"$1:\$PATH\"" >>"$CLAUDE_ENV_FILE"
  fi
}

# Unity 側の検査と生成物と CI の使い方は、道具の有無と無関係なので、すべての判定に添える。
note_common() {
  cat <<'MSG'
- Unity 側（RunTime・Editor・Play Mode）はコンテナでは回せない。検査の正はユーザーのローカル（①）の EditMode・Play Mode の
  全通過で、CI の Job B は PR にラベル unity-ci が付いているときだけ回る（ユーザーが付ける・D-CIQUOTA）。
  Claude は Job B を監視しない（D-AGENTOPS）。Unity 側に触れた段も Job A の緑を見て次へ進み、段ごとにコミットを分けて push する
- 生成物は、dotnet が使えるなら UPDATE_GENERATED=1 dotnet test で書き出して同じコミットに含める。
  dotnet が無いときだけ、コミットメッセージに [regen] を含めて push する（D-REGEN・D-CIQUOTA）
- CI の手動実行（quality.yml・Job A だけ）は、コンテナで回せない段があるときの予備（docs/guides/working-agreement.md「検証経路③」）
- 未実施の検証は PR 本文のチェックリストに記載する（docs には書かない・D-ENV3）
MSG
}

ensure_dotnet() {
  command -v dotnet >/dev/null 2>&1 && return 0
  # 経路 1: Ubuntu apt（ネットワークポリシーが 80 番ポートを通す環境でだけ成功する）
  if apt-get update -qq >>"$LOG" 2>&1 && apt-get install -y -qq dotnet-sdk-8.0 >>"$LOG" 2>&1; then
    return 0
  fi
  # 経路 2: 公式 dotnet-install スクリプト
  if curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh >>"$LOG" 2>&1 \
     && bash /tmp/dotnet-install.sh --channel 8.0 --install-dir "$HOME/.dotnet" >>"$LOG" 2>&1; then
    export PATH="$HOME/.dotnet:$PATH"
    if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
      echo 'export PATH="$HOME/.dotnet:$PATH"' >>"$CLAUDE_ENV_FILE"
    fi
    command -v dotnet >/dev/null 2>&1 && return 0
  fi
  return 1
}

ensure_editorconfig_checker() {
  command -v editorconfig-checker >/dev/null 2>&1 && return 0
  command -v go >/dev/null 2>&1 || return 1
  # CI のアクション（action-editorconfig-checker@main）も最新の版を入れるので、ここも latest に揃える。
  GOBIN="$HOME/go/bin" go install github.com/editorconfig-checker/editorconfig-checker/v3/cmd/editorconfig-checker@latest >>"$LOG" 2>&1 || return 1
  add_path "$HOME/go/bin"
  command -v editorconfig-checker >/dev/null 2>&1
}

# 段ごとの可否を集める（段の名前は Tools/CI/job-a.sh と同じ）。
ok_stages=()
missing=()
if ensure_dotnet && dotnet restore "${CLAUDE_PROJECT_DIR:-.}/${TEST_PROJECT}" >>"$LOG" 2>&1; then
  ok_stages+=(restore format test)
else
  missing+=("restore format test（dotnet の導入か NuGet の復元に失敗）")
fi
if ensure_editorconfig_checker; then
  ok_stages+=(editorconfig)
else
  missing+=("editorconfig（editorconfig-checker を入れられない）")
fi

if [ "${#missing[@]}" -eq 0 ]; then
  cat <<'MSG'
[T2font 環境判定] リモートセッション: Job A の道具がすべて揃った。
- コンテナ内で実行可能な検証: Job A の全段＝ bash Tools/CI/job-a.sh（CI の Job A と同じ手順）
  段を選ぶときは bash Tools/CI/job-a.sh test のように段の名前を並べる（restore・format・test・editorconfig）
- コミットの前に全段を回す。CI の手動実行は使わない（D-CIQUOTA）
MSG
else
  echo "[T2font 環境判定] リモートセッション: Job A の道具の一部が入らなかった（記録は $LOG）。"
  if [ "${#ok_stages[@]}" -gt 0 ]; then
    echo "- コンテナ内で実行可能な段: bash Tools/CI/job-a.sh ${ok_stages[*]}"
  else
    echo "- コンテナ内で実行可能な段: なし（NUnit・dotnet build を試行しないこと。必ず失敗する）"
  fi
  for m in "${missing[@]}"; do
    echo "- 実行不可: $m"
  done
  echo "- 実行不可の段は、作業ブランチを push して quality.yml を手動実行して回す（検証経路③）"
fi
note_common
exit 0
