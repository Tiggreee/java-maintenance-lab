#!/usr/bin/env sh
# Exercises the incident API of a running instance and prints each request with its response.
set -eu
API="${API:-http://localhost:8080/maintlab}"

# call STATUS METHOD PATH [BODY]: fails when the response status is not the expected one.
call() {
  expected="$1"; method="$2"; path="$3"; body="${4:-}"
  printf '\n$ %s %s %s\n' "$method" "$path" "$body"
  if [ -n "$body" ]; then
    out=$(curl -sS -X "$method" "$API$path" -H 'Content-Type: application/json' -d "$body" -w '\nHTTP %{http_code}')
  else
    out=$(curl -sS -X "$method" "$API$path" -w '\nHTTP %{http_code}')
  fi
  printf '%s\n' "$out"
  case "$out" in
    *"HTTP $expected") ;;
    *) echo "Expected HTTP $expected" >&2; exit 1 ;;
  esac
}

call 201 POST /api/incidents '{"title":"Payment API timeout","serviceName":"payments","severity":"HIGH","slaMinutes":30}'
call 200 PATCH /api/incidents/1/status '{"status":"ACKNOWLEDGED"}'
call 200 PATCH /api/incidents/1/status '{"status":"RESOLVED"}'
call 200 GET /api/incidents/1
call 400 POST /api/incidents '{"title":"Invalid SLA","serviceName":"payments","severity":"LOW","slaMinutes":1}'
call 200 GET /actuator/health
