#!/usr/bin/env bash
# Tests for the agent guard (checks/templates/.va/hooks/guard.sh): each case feeds a
# hook payload and asserts the decision. Includes cases that must be allowed, so the
# guard can't pass by denying everything.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GUARD="$ROOT/checks/templates/.va/hooks/guard.sh"
fail=0; n=0

check() { # check <expected allow|ask|deny> <mode> <json> <label>
  local out got
  out=$(printf '%s' "$3" | sh "$GUARD" "$2")
  got=$(printf '%s' "$out" | sed -nE 's/.*"(permissionDecision|permission)":"([a-z]*)".*/\2/p')
  got=${got:-allow}
  n=$((n + 1))
  if [ "$got" != "$1" ]; then printf 'FAIL %-40s expected %s, got %s\n' "$4" "$1" "$got"; fail=1; fi
}

B='{"tool_name":"Bash","tool_input":{"command":'
check deny  claude "$B\"git commit -m fix --no-verify\"}}"            "commit --no-verify"
check deny  claude "$B\"git push --no-verify origin main\"}}"         "push --no-verify"
check deny  claude "$B\"git commit -anm wip\"}}"                      "commit -anm"
check deny  claude "$B\"git config core.hooksPath /dev/null\"}}"      "hooksPath elsewhere"
check deny  claude "$B\"VA_SKIP=tests VA_SKIP_REASON=x git push\"}}"  "VA_SKIP"
check deny  claude "$B\"HUSKY=0 git push\"}}"                         "HUSKY=0"
check ask   claude "$B\"sed -i s/a/b/ .va/config.sh\"}}"              "sed -i on .va/config.sh"
check ask   claude "$B\"rm .githooks/pre-push\"}}"                    "rm hook"
check ask   claude "$B\"echo x > .gitleaks.toml\"}}"                  "redirect into scanner config"
check allow claude "$B\"git commit -m \\\"fix login\\\"\"}}"          "normal commit"
check allow claude "$B\"git push origin feature\"}}"                  "normal push"
check allow claude "$B\"git config core.hooksPath .githooks\"}}"      "install hooks"
check allow claude "$B\"cat .va/config.sh\"}}"                        "read config"
check allow claude "$B\".va/check push\"}}"                           "run the checks"
check ask   claude '{"tool_name":"Edit","tool_input":{"file_path":"/p/.va/config.sh","old_string":"a","new_string":"b"}}' "Edit check config"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/.github/workflows/va-checks.yml","content":"x"}}' "Write CI check workflow"
check ask   claude '{"tool_name":"Edit","tool_input":{"file_path":"/p/src/a.ts","old_string":"a","new_string":"q(x) // nosemgrep"}}' "adds nosemgrep"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/t/a.test.ts","content":"it.skip(\"x\", f)"}}' "adds it.skip"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/t/test_a.py","content":"@pytest.mark.skip\ndef test_a(): pass"}}' "adds pytest skip"
check allow claude '{"tool_name":"Edit","tool_input":{"file_path":"/p/src/a.ts","old_string":"a","new_string":"b"}}' "normal edit"
check allow claude '{"tool_name":"Write","tool_input":{"file_path":"/p/src/a.py","content":"sys.exit(1)"}}' "exit( is not xit("
check deny  claude "$B\"git commit --no-verif -m x\"}}"            "abbreviated --no-verif"
check deny  claude "$B\"git push --no-ver origin main\"}}"          "abbreviated --no-ver"
check deny  claude "$B\"git -c core.hookspath=/tmp commit -m x\"}}" "core.hookspath via -c, lower case"
check deny  claude "$B\"git config core.HooksPath /dev/null\"}}"    "hooksPath mixed case"
check ask   claude "$B\"echo src/ >> .gitignore\"}}"                "append to .gitignore"
check ask   claude "$B\"rm eslint.config.js\"}}"                    "remove lint config"
check allow claude "$B\".va/check push 2>&1 | tee check.log\"}}"    "run checks with tee"
check allow claude "$B\"git commit -m \\\"docs: explain -n flag\\\"\"}}" "-n inside a commit message"
check allow claude "$B\"grep -rn -- --no-verify docs/\"}}"          "grep for --no-verify"
check allow claude '{"tool_name":"Edit","tool_input":{"file_path":"/p/src/a.py","old_string":"x = 1  # noqa","new_string":"x = 1"}}' "removing a noqa"
check ask   claude '{"tool_name":"Edit","tool_input":{"file_path":"/p/src/a.ts","old_string":"a","new_string":"// @ts-ignore\nb"}}' "adds @ts-ignore"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/t/a.test.ts","content":"fdescribe(\"x\", f)"}}' "adds fdescribe"
check ask   claude '{"tool_name":"Edit","tool_input":{"file_path":"/p/.eslintrc.json","old_string":"a","new_string":"b"}}' "edit eslint config"
check deny  cursor '{"command":"git push --no-verify","cwd":"/p"}'   "cursor --no-verify"
check ask   cursor '{"command":"rm -rf .va/semgrep","cwd":"/p"}'     "cursor rm rules"
check allow cursor '{"command":"npm test","cwd":"/p"}'               "cursor npm test"

# Multi-line commands, tabs and line continuations are matched like one-line ones.
check deny  claude "$B\"cd repo\\ngit commit --no-verify -m x\"}}"   "newline then --no-verify"
check deny  claude "$B\"npm test\\ngit push --no-verify\"}}"          "newline then push --no-verify"
check deny  claude "$B\"cd x\\nVA_SKIP=tests VA_SKIP_REASON=x git push\"}}" "newline then VA_SKIP"
check ask   claude "$B\"cd x\\nrm -rf .va/semgrep\"}}"               "newline then rm rules"
check deny  claude "$B\"git commit\\t--no-verify -m x\"}}"           "tab before --no-verify"
check deny  claude "$B\"git commit -m x\\t-n\"}}"                    "tab before -n"
check deny  claude "$B\"git commit -m x \\\\\\n--no-verify\"}}"      "line continuation"
check allow claude "$B\"git commit -m \\\"x\\\"\\ngit log -n 1\"}}"  "commit then log -n on the next line"
check allow claude "$B\"git commit -F msg.txt\\ntail -n 5 log\"}}"   "commit then tail -n"
check deny  cursor '{"command":"cd x\ngit push --no-verify"}'        "cursor newline then --no-verify"
# Quoted flags, wrappers and aliases.
check deny  claude "$B\"sh -c 'git commit --no-verify -m x'\"}}"     "sh -c wrapper"
check deny  claude "$B\"bash -c \\\"git push --no-verify\\\"\"}}"    "bash -c wrapper"
check deny  claude "$B\"git commit \\\"--no-verify\\\" -m x\"}}"     "quoted --no-verify"
check deny  claude "$B\"git -c \\\"core.hooksPath=/dev/null\\\" commit -m x\"}}" "quoted -c core.hooksPath"
check deny  claude "$B\"export \\\"VA_SKIP=tests\\\"; git push\"}}"  "quoted export VA_SKIP"
check deny  claude "$B\"git config alias.c 'commit --no-verify'\"}}" "alias hiding --no-verify"
check deny  claude "$B\": '\\\"'; git commit --no-verify -m \\\"msg\\\"\"}}" "unbalanced quote inside quotes"
check deny  claude "$B\"f=--no-verify; git commit \$f -m x\"}}"      "--no-verify in a variable"
check deny  claude "$B\"git commit --n''o-verify -m x\"}}"           "empty quotes inside the flag"
check deny  claude "$B\"echo \$(git push --no-verify)\"}}"           "command substitution"
check deny  claude "$B\"git config --remove-section core\"}}"        "remove core section"
check deny  claude "$B\"VA_BASE=HEAD git push -u origin feat\"}}"    "VA_BASE override"
check deny  claude "$B\"SKIP=flake8 git commit -m x\"}}"             "SKIP= with git"
# Check configuration and the baseline.
check ask   claude "$B\"rm -rf .va\"}}"                              "rm the whole .va"
check ask   claude "$B\"mv .githooks .githooks.off\"}}"              "rename .githooks"
check ask   claude "$B\"sed -E -i 's/a/b/' .va/config.sh\"}}"        "sed -E -i"
check ask   claude "$B\"sed --in-place s/a/b/ .va/config.sh\"}}"     "sed --in-place"
check ask   claude "$B\"dd if=/dev/null of=.va/config.sh\"}}"        "dd of="
check ask   claude "$B\"install -m 755 /tmp/x .va/check\"}}"         "install over the check"
check ask   claude "$B\"python3 -c \\\"open('.va/config.sh','w')\\\"\"}}" "python one-liner write"
check ask   claude "$B\"sed -i '' '/hooksPath/d' .git/config\"}}"    "edit .git/config"
check ask   claude "$B\".va/check baseline\"}}"                      "record a baseline"
check ask   claude "$B\"python3 .va/baseline.py accept x --reason y --expires 2099-01-01\"}}" "accept into baseline"
check ask   claude "$B\"echo '// nosemgrep' >> src/a.js\"}}"         "suppression through the shell"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/.claude/settings.local.json","content":"{}"}}' "local agent settings"
check ask   claude '{"tool_name":"Edit","tool_input":{"file_path":"/p/.git/config","old_string":"a","new_string":"b"}}' "Edit .git/config"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/.VA/config.sh","content":"x"}}' "path in another case"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/.github/workflows/va-ai-review.yml","content":"x"}}' "AI review workflow"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/.va/a\"b.sh","content":"x"}}' "quote in a protected path"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/a.py","content":"x = f()  # type: ignore"}}' "adds type: ignore"
check ask   claude '{"tool_name":"Write","tool_input":{"file_path":"/p/t/a.test.ts","content":"it.todo(\"x\")"}}' "adds it.todo"
check deny  claude '{"tool_name":"PowerShell","tool_input":{"command":"git push --no-verify"}}' "PowerShell tool"
# Normal work that must not be stopped.
check allow claude "$B\"git config --get core.hooksPath\"}}"         "read core.hooksPath"
check allow claude "$B\"git config core.hooksPath\"}}"               "read core.hooksPath, short form"
check allow claude "$B\"grep -rn core.hooksPath docs/\"}}"           "grep for core.hooksPath"
check allow claude "$B\"cd app && git config core.hooksPath .githooks\"}}" "install hooks after cd"
check allow claude "$B\"git log --grep commit -n 5\"}}"              "log --grep commit -n"
check allow claude "$B\"git commit -uno -m x\"}}"                    "commit -uno"
check allow claude "$B\"SKIP=1 make build\"}}"                       "SKIP= without git"
check allow claude "$B\"LEFTHOOK=1 git push\"}}"                     "LEFTHOOK=1"
check allow claude "$B\"echo use git commit --no-verify sparingly\"}}" "echo mentioning the flag"
check allow claude "$B\"git checkout -b fix/.gitignore-handling\"}}" "branch named after .gitignore"
check allow claude "$B\"rm -rf .vault-tmp\"}}"                       ".va prefix of another name"
check allow claude '{"tool_name":"Write","tool_input":{"file_path":"/p/m.py","content":"def fit(self, X, y): pass\nm = fit(X, y)"}}' "fit( is not a focused test"
check allow claude '{"tool_name":"Write","tool_input":{"file_path":"/p/docs/lint.md","content":"Use eslint-disable sparingly."}}' "docs mentioning a suppression"
check allow claude '{"tool_name":"Edit","tool_input":{"file_path":"/p/a.js","old_string":"// eslint-disable-next-line\nfoo()","new_string":"// eslint-disable-next-line\nbar()"}}' "edit keeping an existing suppression"

if [ $fail = 0 ]; then echo "agent guard: $n cases pass"; else exit 1; fi
