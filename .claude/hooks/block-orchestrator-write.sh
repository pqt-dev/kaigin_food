#!/usr/bin/env bash
# Fable5(オーケストレーター)がWrite/Edit/NotebookEditを直接呼び出そうとした場合、
# および実質的に同じ効果を持つBashコマンド(リダイレクトやtee/sed -i等によるファイル書き込み)
# を直接実行しようとした場合にブロックする。
# サブエージェント(coder-sonnet, coder-opus)から呼ばれた場合はagent_typeが入っているため通過する。
#
# 注意: Bashコマンドによる書き込み検知は正規表現による簡易的なヒューリスティックであり、
# shellコマンドの厳密な静的解析ではないため、完全な防止策ではない。

input="$(cat)"

tool_name="$(jq -r '.tool_name // empty' <<<"$input" 2>/dev/null)"
agent_type="$(jq -r '.agent_type // empty' <<<"$input" 2>/dev/null)"

BLOCK_MESSAGE="あなたはオーケストレーター(設計・レビュー担当)です。コードの実装は禁止されています。coder-sonnetまたはcoder-opusサブエージェントに委任してください。"

block() {
  echo "$BLOCK_MESSAGE" >&2
  exit 2
}

# サブエージェント(coder-sonnet, coder-opus等)からの呼び出しは常に許可する
if [[ -n "$agent_type" ]]; then
  exit 0
fi

# オーケストレーター自身によるWrite/Edit/NotebookEditの直接呼び出しはブロック
if [[ "$tool_name" =~ ^(Write|Edit|NotebookEdit)$ ]]; then
  block
fi

# オーケストレーター自身によるBash経由のファイル書き込みをヒューリスティックに検知してブロック
if [[ "$tool_name" == "Bash" ]]; then
  command_str="$(jq -r '.tool_input.command // empty' <<<"$input" 2>/dev/null)"

  if [[ -n "$command_str" ]]; then
    project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"
    project_dir_abs="$(cd "$project_dir" 2>/dev/null && pwd)"
    [[ -z "$project_dir_abs" ]] && project_dir_abs="$project_dir"

    # スクラッチ領域・デバイスファイル等、書き込んでも問題ない除外パスかどうか
    is_excluded_path() {
      local p="$1"
      case "$p" in
        /dev/null|/dev/stdout|/dev/stderr) return 0 ;;
        /tmp/*|/private/tmp/*|/var/folders/*) return 0 ;;
      esac
      return 1
    }

    # プロジェクト配下への書き込みとみなせるパスかどうか(相対パスも対象に含める)
    is_project_path() {
      local raw="$1"
      raw="${raw%\"}"; raw="${raw#\"}"
      raw="${raw%\'}"; raw="${raw#\'}"
      [[ -z "$raw" ]] && return 1
      if is_excluded_path "$raw"; then
        return 1
      fi
      if [[ "$raw" == /* ]]; then
        [[ "$raw" == "$project_dir_abs"/* || "$raw" == "$project_dir_abs" ]] && return 0
        return 1
      fi
      # 相対パス(./foo, foo/bar など)はプロジェクト配下とみなす
      return 0
    }

    matched=0

    # 1) 出力リダイレクト: > path / >> path (fd複製 "2>&1" のようなものは対象外)
    if [[ $matched -eq 0 ]]; then
      while IFS= read -r target; do
        [[ -z "$target" ]] && continue
        if is_project_path "$target"; then
          matched=1
          break
        fi
      done < <(grep -oE '[0-9]*>{1,2}[[:space:]]*[^[:space:]&<>;|]+' <<<"$command_str" \
                | sed -E 's/^[0-9]*>{1,2}[[:space:]]*//')
    fi

    # 2) tee path / tee -a path
    if [[ $matched -eq 0 ]]; then
      while IFS= read -r target; do
        [[ -z "$target" ]] && continue
        if is_project_path "$target"; then
          matched=1
          break
        fi
      done < <(grep -oE '(^|[[:space:];|&])tee[[:space:]]+(-a[[:space:]]+)?[^[:space:];|&]+' <<<"$command_str" \
                | sed -E 's/^.*tee[[:space:]]+(-a[[:space:]]+)?//')
    fi

    # 3) sed -i ... path / perl -i ... path
    if [[ $matched -eq 0 ]]; then
      while IFS= read -r seg; do
        [[ -z "$seg" ]] && continue
        target="$(awk '{print $NF}' <<<"$seg")"
        if is_project_path "$target"; then
          matched=1
          break
        fi
      done < <(grep -oE '(^|[[:space:];|&])(sed|perl)[[:space:]]+[^;|&]*-i[^;|&]*' <<<"$command_str")
    fi

    # 4) cp / mv / install の書き込み先(最後の引数を書き込み先とみなす簡易判定)
    if [[ $matched -eq 0 ]]; then
      while IFS= read -r seg; do
        [[ -z "$seg" ]] && continue
        target="$(awk '{print $NF}' <<<"$seg")"
        if is_project_path "$target"; then
          matched=1
          break
        fi
      done < <(grep -oE '(^|[[:space:];|&])(cp|mv|install)[[:space:]]+[^;|&]+' <<<"$command_str")
    fi

    # 5) dd of=path
    if [[ $matched -eq 0 ]]; then
      while IFS= read -r target; do
        [[ -z "$target" ]] && continue
        if is_project_path "$target"; then
          matched=1
          break
        fi
      done < <(grep -oE '(^|[[:space:];|&])dd[[:space:]]+[^;|&]*of=[^[:space:];|&]+' <<<"$command_str" \
                | sed -E 's/^.*of=//')
    fi

    if [[ $matched -eq 1 ]]; then
      block
    fi
  fi
fi

exit 0
