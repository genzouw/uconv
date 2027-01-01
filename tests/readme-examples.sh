#!/usr/bin/env bash
# README.md の「## Usage」のコードブロックにある例を、引数で受け取ったイメージで実行する。
# 終了コードが 0、標準エラー出力が空、標準出力が README の出力と一致する、の 3 つを確かめる。
#
# 使い方: bash tests/readme-examples.sh <イメージ名>
#
# 例は「$ echo <入力> | docker run -i --rm ghcr.io/genzouw/uconv <uconv の引数>」の 1 行と、
# 続く空行までの期待出力からなる。README の行はシェルとして実行せず、この形に合う行だけを分解して実行する。
# 形に合わない行、期待出力の無い例、例が 0 件の README は失敗にする (検証しないまま成功扱いにしないため)。
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "使い方: $0 <イメージ名>" >&2
  exit 2
fi
image="$1"
readme="$(cd "$(dirname "$0")/.." && pwd)/README.md"

# 入力は空白を含まない 1 語、引数は英数字・空白・_・- だけに限る。
# 形に --rm を含めるため、README の例から --rm が消えても失敗する。
example_pattern='^[$] echo ([^ ]+) [|] docker run -i --rm ghcr[.]io/genzouw/uconv ([A-Za-z0-9_ -]+)$'

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

# 「## Usage」の節にある最初のコードブロックの中身を取り出す
if ! awk '
  in_block && /^```/ { closed = 1; exit }
  in_block { print; next }
  /^## / { in_usage = ($0 == "## Usage"); next }
  in_usage && /^```/ { in_block = 1; next }
  END { if (!closed) exit 1 }
' "$readme" >"$work_dir/block"; then
  echo "NG: README.md の「## Usage」に、閉じたコードブロックがありません" >&2
  exit 1
fi

total=0
failed=0
command_line=""
expected_lines=()

# command_line の例を実行し、結果を expected_lines と比べる
run_example() {
  total=$((total + 1))
  if [[ ! "$command_line" =~ $example_pattern ]]; then
    echo "NG: 対応していない形式です: ${command_line}" >&2
    failed=$((failed + 1))
    return
  fi
  local input="${BASH_REMATCH[1]}"
  local arg_text="${BASH_REMATCH[2]}"
  local -a args
  read -r -a args < <(printf '%s\n' "$arg_text")
  if [ "${#expected_lines[@]}" -eq 0 ]; then
    echo "NG: 期待出力がありません: ${command_line}" >&2
    failed=$((failed + 1))
    return
  fi
  printf '%s\n' "${expected_lines[@]}" >"$work_dir/expected"

  # --pull=never: イメージが手元に無いときに、レジストリの公開イメージを pull して検証しないようにする
  local status=0
  printf '%s\n' "$input" |
    docker run --pull=never -i --rm "$image" "${args[@]}" >"$work_dir/stdout" 2>"$work_dir/stderr" ||
    status=$?

  if [ "$status" -eq 0 ] && [ ! -s "$work_dir/stderr" ] && cmp -s "$work_dir/expected" "$work_dir/stdout"; then
    echo "ok: ${command_line}"
    return
  fi
  failed=$((failed + 1))
  {
    echo "NG: ${command_line} (終了コード ${status})"
    echo "--- README の出力"
    cat "$work_dir/expected"
    echo "--- 標準出力"
    cat "$work_dir/stdout"
    echo "--- 標準エラー出力"
    cat "$work_dir/stderr"
  } >&2
}

while IFS= read -r line || [ -n "$line" ]; do
  if [[ "$line" == '$ '* ]]; then
    if [ -n "$command_line" ]; then
      run_example
    fi
    command_line="$line"
    expected_lines=()
  elif [ -z "$line" ]; then
    if [ -n "$command_line" ]; then
      run_example
    fi
    command_line=""
    expected_lines=()
  elif [ -n "$command_line" ]; then
    expected_lines+=("$line")
  else
    echo "NG: コマンドの行より前に出力があります: ${line}" >&2
    failed=$((failed + 1))
  fi
done <"$work_dir/block"
if [ -n "$command_line" ]; then
  run_example
fi

if [ "$total" -eq 0 ]; then
  echo "NG: README.md の「## Usage」のコードブロックに例がありません" >&2
  exit 1
fi
if [ "$failed" -gt 0 ]; then
  echo "NG: ${failed} 件の問題があります (例 ${total} 件)" >&2
  exit 1
fi
echo "ok: README の例 ${total} 件が、すべて README どおりに動きました"
