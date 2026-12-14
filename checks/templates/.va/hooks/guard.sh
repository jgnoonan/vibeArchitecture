#!/bin/sh
# vibeArchitecture agent guard. Framework-owned.
# Called by Claude Code (PreToolUse) and Cursor (beforeShellExecution) with the
# tool call as JSON on stdin:  guard.sh claude | guard.sh cursor
#
#   deny  commands that bypass the checks: git --no-verify (or any abbreviation
#         git accepts), `git commit -n`, changing core.hooksPath (any case),
#         VA_SKIP / VA_BASE / SKIP / LEFTHOOK=0 / HUSKY=0
#   ask   writes to check configuration (.va/, .githooks/, .git/config, scanner
#         and linter configs, .gitignore, the CI check workflows, agent hook
#         settings), growing the baseline, and edits or commands whose new text
#         adds a suppression or a skipped/focused test
#
# "ask" hands the decision to the user. Hooks are guardrails for an honest
# agent; the required status check on the server is what actually enforces.
# POSIX sh + grep/sed -E only (no jq, no python), so it behaves the same on
# macOS and Linux.

mode="${1:-claude}"
input=$(cat)
flat=$(printf '%s' "$input" | tr '\n' ' ')
SOH=$(printf '\001')

json_str() { # json_str <key> [text]: first JSON string value for "key", unescaped.
  # A JSON \n becomes " ; " (a command separator), backslash-newline (a shell
  # line continuation) and \t become a space, so multi-line commands are matched
  # the same way as one-line ones.
  printf '%s' "${2:-$flat}" \
    | sed -nE "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\".*/\\1/p" \
    | sed -e "s/\\\\\\\\/$SOH/g" -e "s/$SOH\\\\[nr]/ /g" -e 's/\\[nr]/ ; /g' -e 's/\\t/ /g' \
          -e 's/\\"/"/g' -e 's#\\/#/#g' -e "s/$SOH/\\\\/g" | head -n 1
}

decide() { # decide <deny|ask> <reason>
  reason=$(printf '%s' "$2" | tr -d '\000-\037' | sed -e 's/[\\"]/\\&/g')
  case "$mode" in
    cursor)
      printf '{"permission":"%s","user_message":"vibeArchitecture: %s","agent_message":"vibeArchitecture: %s"}\n' "$1" "$reason" "$reason" ;;
    *)
      printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":"vibeArchitecture: %s"}}\n' "$1" "$reason" ;;
  esac
  exit 0
}

# Paths whose edits change how the project is checked (matched case-insensitively:
# macOS file systems are).
PROTECTED='(^|[^[:alnum:]_.-])((\.va|\.githooks|\.husky|\.git/hooks|\.cursor/hooks|\.grok/hooks)(/|[^[:alnum:]_.-]|$)|(\.git/config|\.gitleaks\.toml|\.gitleaksignore|osv-scanner\.toml|\.semgrepignore|\.gitignore|zizmor\.ya?ml|mise\.toml|\.github/workflows/va-[a-z-]+\.ya?ml|\.claude/settings(\.local)?\.json|\.cursor/hooks\.json|\.eslintrc(\.[a-z]+)?|eslint\.config\.[cm]?[jt]s|\.?ruff\.toml|\.golangci\.ya?ml|clippy\.toml|analysis_options\.yaml|\.pre-commit-config\.yaml|lefthook\.ya?ml)([^[:alnum:]_.-]|$))'
# Text that switches a check off for a line, a file, or a test.
SUPPRESS='nosemgrep|gitleaks:allow|eslint-disable|biome-ignore|@ts-ignore|@ts-nocheck|//[[:space:]]*nolint|#[[:space:]]*noqa|#[[:space:]]*nosec|#[[:space:]]*type:[[:space:]]*ignore|#[[:space:]]*pragma:[[:space:]]*no cover|#[[:space:]]*shellcheck[[:space:]]+disable|NOSONAR|pylint:[[:space:]]*disable|@pytest\.mark\.(skip|xfail)|pytest\.skip\(|@unittest\.skip|(^|[^[:alnum:]_.])(it|test|describe)\.(skip|only|todo)[.(]|(^|[^[:alnum:]_.])[xf](it|describe|test)\([[:space:]]*\\?["'"'"'`]|t\.Skip\(|#\[ignore\]|@Disabled'
BYPASS_MSG="this would bypass the project checks. Fix what the check reports; if you believe the check is wrong, stop and explain it to the user instead."
# Commands that write, delete or replace the files named in their arguments.
WRITERS='sed[[:space:]]([^;&|]*[[:space:]])?(-[a-zA-Z]*i|--in-place)|perl[[:space:]]+-[a-zA-Z]*[ie]|python[0-9.]*[[:space:]]+-c|node[[:space:]]+-e|ruby[[:space:]]+-e|rm|rmdir|unlink|mv|cp|tee|truncate|chmod|chown|ln|dd|install|git[[:space:]]+(checkout|restore|rm|mv|clean)'
# Commands that run their quoted argument as another command.
WRAPPERS='(^|[^[:alnum:]_.-])(((ba|z|da|k)?sh[[:space:]]+(-[a-zA-Z]+[[:space:]]+)*-[a-zA-Z]*c|eval|python[0-9.]*[[:space:]]+-c|node[[:space:]]+-e|ruby[[:space:]]+-e|perl[[:space:]]+-[a-zA-Z]*e)([[:space:]]|$)|git[[:space:]]+config[[:space:]]([^;&|]*[[:space:]])?alias\.)'
GIT='(^|[^[:alnum:]_-])git'

deny_scan() { # deny_scan <command text>: one decision per shell command in the text
  segs=$(printf '%s' "$1" | tr ';&|()`' '\n\n\n\n\n\n')
  while IFS= read -r seg; do
    seg=$(printf '%s' "$seg" | sed -E 's/^[[:space:]]*((then|do|else|elif|if|while|until|!|\{|time|exec|command|sudo|nohup|xargs)[[:space:]]+)*//')
    [ -z "$seg" ] && continue
    # Commands that only print or search text can mention the flags freely.
    case "$seg" in
      echo\ *|printf\ *|grep\ *|egrep\ *|fgrep\ *|rg\ *|ag\ *|cat\ *|less\ *|head\ *|tail\ *|man\ *|\#*) continue ;;
    esac
    if printf '%s' "$seg" | grep -Eq "${GIT}([[:space:]].*)?[[:space:]]--no-ver(i|[^[:alnum:]b-]|\$)" \
       || printf '%s' "$seg" | grep -Eq '=[[:space:]]*--no-ver'; then
      decide deny "$BYPASS_MSG"
    fi
    if printf '%s' "$seg" | grep -Eq "${GIT}([[:space:]]+(-[cC][[:space:]]+[^[:space:]]+|-[^[:space:]]+))*[[:space:]]+commit([[:space:]]|\$)" \
       && printf '%s' "$seg" | grep -Eq '[[:space:]]-[aeiopqsvzh]*n[a-zA-Z]*([[:space:]]|$)'; then
      decide deny "git commit -n skips the pre-commit checks. $BYPASS_MSG"
    fi
    if printf '%s' "$seg" | grep -Eiq 'core\.hookspath' \
       && ! printf '%s' "$seg" | grep -Eiq '^git[[:space:]]+config([[:space:]]+--local)?[[:space:]]+core\.hookspath[[:space:]]+\.githooks[[:space:]]*$' \
       && ! printf '%s' "$seg" | grep -Eiq '^git[[:space:]]+config([[:space:]]+--(local|global|system|worktree|show-origin|show-scope))*([[:space:]]+(--get|--get-all|get))?[[:space:]]+core\.hookspath[[:space:]]*$'; then
      decide deny "changing core.hooksPath disables the project hooks. $BYPASS_MSG"
    fi
    if printf '%s' "$seg" | grep -Eiq "${GIT}[[:space:]]+config[[:space:]].*--remove-section[[:space:]]+core([[:space:]]|\$)"; then
      decide deny "removing the core section drops core.hooksPath and disables the project hooks. $BYPASS_MSG"
    fi
    if printf '%s' "$seg" | grep -Eq '(^|[[:space:]])(VA_SKIP|VA_BASE|LEFTHOOK_EXCLUDE|HUSKY_SKIP_HOOKS)=' \
       || printf '%s' "$seg" | grep -Eq '(^|[[:space:]])(HUSKY|LEFTHOOK)=(0|false)([[:space:]]|$)' \
       || printf '%s' "$seg" | grep -Eq '(^|[[:space:]])export[[:space:]]+([^[:space:]]+[[:space:]]+)*SKIP=' \
       || printf '%s' "$seg" | grep -Eq "(^|[[:space:]])SKIP=[^[:space:]]*.*${GIT}([[:space:]]|\$)"; then
      decide deny "skip variables turn checks off. $BYPASS_MSG"
    fi
  done <<EOF
$segs
EOF
}

ask_scan() { # ask_scan <command text>: writes whose target is check configuration
  if printf '%s' "$1" | grep -Eiq "(^|[[:space:];&|(])($WRITERS)([[:space:]][^;&|]*)?$PROTECTED" \
     || printf '%s' "$1" | grep -Eiq ">>?[[:space:]]*[^[:space:];&|]*$PROTECTED" \
     || printf '%s' "$1" | grep -Eiq "(^|[[:space:];&|(])dd[[:space:]][^;&|]*of=[^[:space:];&|]*$PROTECTED"; then
    decide ask "this command modifies check configuration. The user should approve changes to how the project is checked."
  fi
  if printf '%s' "$1" | grep -Eq '(baseline\.py[[:space:]]+(accept|record)|\.va/check[[:space:]]+baseline)([[:space:]]|$)'; then
    decide ask "this adds findings to the baseline, which stops them from blocking. The user should approve each addition, with a reason and an expiry."
  fi
}

tool=$(json_str tool_name)
cmd=$(json_str command)

if [ -n "$cmd" ] && { [ "$mode" = cursor ] || [ -z "$tool" ] \
     || [ "$tool" = Bash ] || [ "$tool" = Shell ] || [ "$tool" = PowerShell ]; }; then
  # Quoted words that are a flag or an assignment ("--no-verify", "VA_SKIP=x")
  # count as written; every other quoted string (commit messages, grep
  # patterns) is emptied before looking at flags. One left-to-right pass, so an
  # unbalanced quote inside the other kind of quote cannot hide what follows.
  words=$(printf '%s' "$cmd" | sed -E \
    -e 's/"(-[^" ]*)"/\1/g' -e "s/'(-[^' ]*)'/\\1/g" \
    -e 's/"([A-Za-z_][A-Za-z0-9_.]*=[^" ]*)"/\1/g' -e "s/'([A-Za-z_][A-Za-z0-9_.]*=[^' ]*)'/\\1/g")
  bare=$(printf '%s' "$words" | sed -E -e "s/\"([^\"\\\\]|\\\\.)*\"|'[^']*'//g")
  deny_scan "$bare"
  wrapped=""
  if printf '%s' "$bare" | grep -Eq "$WRAPPERS"; then
    # sh -c '...', eval, an interpreter one-liner or a git alias: what is inside
    # the quotes is the command.
    wrapped=$(printf '%s' "$cmd" | tr -d "\"'")
    deny_scan "$wrapped"
  fi
  ask_scan "$bare"
  [ -n "$wrapped" ] && ask_scan "$wrapped"
  # A suppression written into a file through the shell.
  if printf '%s' "$cmd" | grep -Eq "$SUPPRESS" \
     && printf '%s' "$bare" | grep -Eq "(>|(^|[[:space:];&|(])(tee|sed[[:space:]]([^;&|]*[[:space:]])?(-[a-zA-Z]*i|--in-place)|perl[[:space:]]+-[a-zA-Z]*i)([[:space:]]|\$))"; then
    decide ask "this command adds a check suppression or a skipped/focused test. Say why it is a false positive or why the test must not run, and let the user decide."
  fi
  exit 0
fi

count() { # count <text>: how many suppression markers the text holds
  printf '%s' "$1" | grep -Eo "$SUPPRESS" | wc -l | tr -d ' '
}

case "$tool" in
  Edit|Write|MultiEdit|NotebookEdit|Delete)
    file=$(json_str file_path)
    [ -z "$file" ] && file=$(json_str notebook_path)
    [ -z "$file" ] && file=$(json_str path)
    rel=${file#"${CLAUDE_PROJECT_DIR:-$PWD}"/}
    if printf '/%s' "$rel" | grep -Eiq "$PROTECTED"; then
      decide ask "$rel is check configuration. The user should approve changes to how the project is checked."
    fi
    case "$rel" in *.md|*.mdx|*.txt|*.rst) exit 0 ;; esac
    # Only added markers count: compare the text being written with old_string,
    # so an edit that keeps or removes an existing suppression is not asked about.
    new_text=$(printf '%s' "$flat" | sed -E 's/"old_string"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"//g')
    all=$(count "$flat"); new=$(count "$new_text")
    if [ "$new" -gt $((all - new)) ]; then
      decide ask "this edit adds a check suppression or a skipped/focused test. Say why it is a false positive or why the test must not run, and let the user decide."
    fi
    ;;
esac
exit 0
