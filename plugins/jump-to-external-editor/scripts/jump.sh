#!/usr/bin/env sh
set -u

die() {
  printf '%s\n' "$1" >&2
  exit 1
}

trim() {
  printf '%s' "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

replace_literal() {
  s=$1
  needle=$2
  repl=$3
  out=
  if [ -z "$needle" ]; then
    printf '%s' "$s"
    return 0
  fi
  while :; do
    case "$s" in
      *"$needle"*)
        prefix=${s%%"$needle"*}
        out="${out}${prefix}${repl}"
        s=${s#*"$needle"}
        ;;
      *)
        printf '%s%s' "$out" "$s"
        break
        ;;
    esac
  done
}

replace_placeholder() {
  rp_placeholder=$1
  rp_value=$2
  if [ -z "$rp_value" ]; then
    arg=$(replace_literal "$arg" ":${rp_placeholder}" '')
    arg=$(replace_literal "$arg" "${rp_placeholder}" '')
  else
    arg=$(replace_literal "$arg" "${rp_placeholder}" "$rp_value")
  fi
}

editor=${PLUGIN_EDITOR:-}
editor=$(trim "$editor")
if [ -z "$editor" ]; then
  die 'No editor location configured.'
fi

action=${PLUGIN_ACTION:-}
target=${PLUGIN_TARGET:-}
project=${PLUGIN_PROJECT:-}
dir=${PLUGIN_DIR:-}
name=${PLUGIN_NAME:-}
line=
column=
start_line=
start_column=
end_line=
end_column=
if [ "$action" = "line" ]; then
  line=${PLUGIN_LINE:-}
  column=${PLUGIN_COLUMN:-}
  start_line=${PLUGIN_SELECTION_START_LINE:-}
  start_column=${PLUGIN_SELECTION_START_COLUMN:-}
  end_line=${PLUGIN_SELECTION_END_LINE:-}
  end_column=${PLUGIN_SELECTION_END_COLUMN:-}
fi

args_text=${PLUGIN_ARGS:-}

set --
if [ -n "$args_text" ]; then
  old_ifs=$IFS
  IFS=';'
  set -f
  for tpl in $args_text; do
    arg=$(trim "$tpl")
    if [ -z "$arg" ]; then
      continue
    fi
    replace_placeholder '${file:line}' "$line"
    replace_placeholder '${file:column}' "$column"
    replace_placeholder '${selection:startLine}' "$start_line"
    replace_placeholder '${selection:startColumn}' "$start_column"
    replace_placeholder '${selection:endLine}' "$end_line"
    replace_placeholder '${selection:endColumn}' "$end_column"
    arg=$(replace_literal "$arg" '${file:path}' "$target")
    arg=$(replace_literal "$arg" '${project:root}' "$project")
    arg=$(replace_literal "$arg" '${file:dir}' "$dir")
    arg=$(replace_literal "$arg" '${file:name}' "$name")
    if [ -z "$arg" ]; then
      continue
    fi
    set -- "$@" "$arg"
  done
  set +f
  IFS=$old_ifs
fi

if [ -x "$editor" ] || command -v "$editor" >/dev/null 2>&1; then
  nohup "$editor" "$@" >/dev/null 2>&1 &
  exit 0
fi

die "Editor executable not found: $editor"
