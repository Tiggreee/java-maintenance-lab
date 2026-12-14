#!/usr/bin/env sh
# Exercises the incident API of a running instance and prints each request with its response.
set -eu
API="${API:-http://localhost:8080/maintlab}"

call() {
  method="$1"; path="$2"; body="${3:-}"
  printf '\n$ %s %s %s\n' "$method" "$path" "$body"
  if [ -n "$body" ]; then
    curl -sS -X "$method" "$API$path" -H 'Content-Type: application/json' -d "$body" -w '\nHTTP %{http_code}\n'
  else
    curl -sS -X "$method" "$API$path" -w '\nHTTP %{http_code}\n'
  fi
}

call POST /api/incidents '{"title":"Payment API timeout","serviceName":"payments","severity":"HIGH","slaMinutes":30}'
call PATCH /api/incidents/1/status '{"status":"ACKNOWLEDGED"}'
call PATCH /api/incidents/1/status '{"status":"RESOLVED"}'
call GET /api/incidents/1
call POST /api/incidents '{"title":"Invalid SLA","serviceName":"payments","severity":"LOW","slaMinutes":1}'
call GET /actuator/health
