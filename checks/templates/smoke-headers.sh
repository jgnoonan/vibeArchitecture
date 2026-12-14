#!/usr/bin/env bash
# vibeArchitecture post-deploy smoke test for transport and security headers.
#   smoke-headers.sh https://app.example.com [/path/that/requires/login]
# Run it from your deploy pipeline after each deploy (and on a schedule). Exits 1 on any miss.
# Covers rules SEC-063..SEC-065, API-035/API-037, PERF-018.
set -u
url="${1:?usage: smoke-headers.sh https://host [authenticated-path]}"
auth_path="${2:-}"
host="${url#https://}"; host="${host%%/*}"
fail=0
ok()  { printf '  ok    %s\n' "$1"; }
bad() { printf '  FAIL  %s\n' "$1"; fail=1; }

headers=$(curl -sS -o /dev/null -D - --max-time 15 "$url") || { echo "could not reach $url"; exit 1; }
has() { printf '%s' "$headers" | grep -iq "^$1:"; }
val() { printf '%s' "$headers" | grep -i "^$1:" | head -1 | cut -d: -f2- | tr -d '\r' | sed 's/^ *//'; }

echo "== $url"
redir=$(curl -sS -o /dev/null -w '%{http_code} %{redirect_url}' --max-time 15 "http://$host/") || redir="000 "
code=${redir%% *}; to=${redir#* }
case "$code" in
  301|302|307|308)
    case "$to" in https://*) ok "http:// redirects to https ($code)";; *) bad "http:// redirects ($code) but not to https: ${to:-no Location}";; esac ;;
  *) bad "http:// does not redirect to https (got $code)";;
esac
has strict-transport-security && ok "Strict-Transport-Security" || bad "Strict-Transport-Security missing"
if has content-security-policy; then
  csp=$(val content-security-policy)
  printf '%s' "$csp" | grep -q "frame-ancestors" && ok "CSP with frame-ancestors" || bad "CSP lacks frame-ancestors"
  printf '%s' "$csp" | grep -q "unsafe-inline" && ! printf '%s' "$csp" | grep -Eq "nonce-|strict-dynamic" && bad "CSP allows unsafe-inline without nonces"
else
  bad "Content-Security-Policy missing"
fi
[ "$(val x-content-type-options | tr 'A-Z' 'a-z')" = "nosniff" ] && ok "X-Content-Type-Options: nosniff" || bad "X-Content-Type-Options: nosniff missing"
has referrer-policy && ok "Referrer-Policy" || bad "Referrer-Policy missing"
has permissions-policy && ok "Permissions-Policy" || bad "Permissions-Policy missing"
has cross-origin-opener-policy && ok "Cross-Origin-Opener-Policy" || bad "Cross-Origin-Opener-Policy missing"
# Attributes are matched after a ";" so a __Secure- name prefix does not count as the Secure flag.
while IFS= read -r c; do
  [ -z "$c" ] && continue
  printf '%s' "$c" | grep -Eiq ';[[:space:]]*secure([[:space:]]*;|[[:space:]]*$)' \
    && printf '%s' "$c" | grep -Eiq ';[[:space:]]*httponly([[:space:]]*;|[[:space:]]*$)' \
    && printf '%s' "$c" | grep -Eiq ';[[:space:]]*samesite=' \
    || bad "cookie without Secure/HttpOnly/SameSite: $(printf '%s' "$c" | cut -d= -f1 | cut -d: -f2 | sed 's/^ *//')"
done <<COOKIES
$(printf '%s' "$headers" | grep -i '^set-cookie:' | tr -d '\r')
COOKIES

if [ -n "$auth_path" ]; then
  # Without credentials this only sees the login redirect or the 401. Set
  # SMOKE_AUTH_HEADER (for example "Cookie: session=...") to test the real response.
  if [ -n "${SMOKE_AUTH_HEADER:-}" ]; then
    echo "== $url$auth_path (authenticated route, with SMOKE_AUTH_HEADER)"
    h2=$(curl -sS -o /dev/null -D - --max-time 15 -H "$SMOKE_AUTH_HEADER" "${url%/}$auth_path")
  else
    echo "== $url$auth_path (authenticated route, requested WITHOUT credentials: set SMOKE_AUTH_HEADER)"
    h2=$(curl -sS -o /dev/null -D - --max-time 15 "${url%/}$auth_path")
  fi
  printf '%s' "$h2" | grep -i '^cache-control:' | grep -Eiq 'no-store|private' && ok "Cache-Control private/no-store" \
    || bad "authenticated route is cacheable (send Cache-Control: private, no-store)"
fi
exit $fail
