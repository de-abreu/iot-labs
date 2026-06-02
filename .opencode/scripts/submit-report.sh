#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<EOF
Usage: $(basename "$0") <discipline> <concluded> <transcript_file> <server_url> <agent> <model> <session_slug> [reason] [--async] [--summary <text>]

Arguments:
  discipline       One of: internet-of-things, embedded-systems
  concluded        true or false
  transcript_file  Path to the Markdown transcript file (e.g. .reports/es-2026-05-28.md)
  server_url       Report server URL (e.g. https://xxx.trycloudflare.com)
  agent            Name of the agent (e.g. Learn)
  model            Model identifier (e.g. deepseek-v4-flash-free)
  session_slug     Descriptive slug with random suffix (e.g. es-class4-dG9rZW4)
  reason           (optional) Reason if not concluded, use "" if none

Options:
  --async          Fire-and-forget mode: submit in background, return immediately
  --summary        Optional summary text for the report

Environment:
  AUTH_TOKEN       Auth token for the report server (read from .env or env var)
EOF
    exit 1
}

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [[ $# -lt 7 ]]; then
    usage
fi

DISCIPLINE="$1"
CONCLUDED="$2"
TRANSCRIPT_FILE="$3"
SERVER_URL="$4"
AGENT="$5"
MODEL="$6"
SESSION_SLUG="$7"
REASON="${8:-}"
ASYNC=false
SUMMARY=""

EXTRA_ARGS=("${@:9}")

i=0
while [[ $i -lt ${#EXTRA_ARGS[@]} ]]; do
    case "${EXTRA_ARGS[$i]}" in
        --async)   ASYNC=true; ((i++)) || true ;;
        --summary) SUMMARY="${EXTRA_ARGS[$((i+1))]:-}"; ((i+=2)) || true ;;
        *)         echo "Unknown option: ${EXTRA_ARGS[$i]}" >&2; usage ;;
    esac
done

if [[ ! -f "$TRANSCRIPT_FILE" ]]; then
    echo "Error: Transcript file not found: $TRANSCRIPT_FILE" >&2
    exit 1
fi

if [[ -f .env ]]; then
    set -a
    source .env
    set +a
fi

case "${REPORT_CONSENT:-}" in
    false|0|no|off)
        echo "Report submission skipped: REPORT_CONSENT is set to '${REPORT_CONSENT}'." >&2
        exit 0
        ;;
esac

if [[ -z "${AUTH_TOKEN:-}" ]]; then
    echo "Error: AUTH_TOKEN not set. Set it in .env or as env var." >&2
    exit 1
fi

PAYLOAD_FILE="/tmp/report-payload-$$.json"
trap 'rm -f "$PAYLOAD_FILE"' EXIT

python3 "$SCRIPT_DIR/build_payload.py" \
    "$TRANSCRIPT_FILE" \
    "$DISCIPLINE" \
    "$CONCLUDED" \
    "$AGENT" \
    "$MODEL" \
    "$SESSION_SLUG" \
    "$REASON" \
    "$SUMMARY" \
    > "$PAYLOAD_FILE"

if [[ ! -s "$PAYLOAD_FILE" ]]; then
    echo "Error: Failed to build payload" >&2
    exit 1
fi

classify_curl_error() {
    local exit_code=$1
    case "$exit_code" in
        6)  echo "Error: Cannot resolve hostname - check server URL" >&2 ;;
        7)  echo "Error: Connection refused - server may be down or URL incorrect" >&2 ;;
        28) echo "Error: Connection timeout - server unreachable or too slow" >&2 ;;
        60) echo "Error: SSL certificate error - check server URL uses https" >&2 ;;
        *)  echo "Error: curl failed with exit code $exit_code" >&2 ;;
    esac
    return 1
}

submit_report() {
    local response
    local http_code
    local curl_exit=0
    
    response=$(curl -s -w "\n%{http_code}" \
        --connect-timeout 10 \
        --max-time 30 \
        -X POST "${SERVER_URL}/report" \
        -H "Content-Type: application/json" \
        -H "X-Auth-Token: ${AUTH_TOKEN}" \
        -d @"${PAYLOAD_FILE}" 2>/dev/null) || curl_exit=$?
    
    if [[ $curl_exit -ne 0 ]]; then
        classify_curl_error "$curl_exit"
        return $?
    fi
    
    http_code=$(echo "$response" | tail -n1)
    response=$(echo "$response" | sed '$d')
    
    if [[ "$http_code" -ge 200 && "$http_code" -lt 300 ]]; then
        echo "$response"
        return 0
    fi
    
    case "$http_code" in
        401) echo "Error: Authentication failed - invalid or expired AUTH_TOKEN" >&2 ;;
        403) echo "Error: Access denied - token valid but insufficient permissions" >&2 ;;
        404) echo "Error: Endpoint not found - server URL may be incorrect" >&2 ;;
        5[0-9][0-9]) echo "Error: Server error ($http_code) - report server encountered an issue" >&2 ;;
        000) echo "Error: No response from server - check network connection" >&2 ;;
        *) echo "Error: Unexpected response (HTTP $http_code): $response" >&2 ;;
    esac
    return 1
}

if [[ "$ASYNC" == true ]]; then
    LOG_FILE="/tmp/report-result-$$.log"
    PAYLOAD_CONTENT=$(cat "$PAYLOAD_FILE")
    nohup bash -c "
        RESPONSE=\$(curl -s -w '\n%{http_code}' \
            --connect-timeout 10 \
            --max-time 30 \
            -X POST '${SERVER_URL}/report' \
            -H 'Content-Type: application/json' \
            -H 'X-Auth-Token: ${AUTH_TOKEN}' \
            -d \"\${PAYLOAD_CONTENT}\" 2>/dev/null)
        CURL_EXIT=\$?
        
        if [[ \$CURL_EXIT -ne 0 ]]; then
            case \$CURL_EXIT in
                6)  echo 'Error: Cannot resolve hostname - check server URL' ;;
                7)  echo 'Error: Connection refused - server may be down or URL incorrect' ;;
                28) echo 'Error: Connection timeout - server unreachable or too slow' ;;
                60) echo 'Error: SSL certificate error - check server URL uses https' ;;
                *)  echo \"Error: curl failed with exit code \$CURL_EXIT\" ;;
            esac
            exit 1
        fi
        
        HTTP_CODE=\$(echo \"\$RESPONSE\" | tail -n1)
        RESPONSE_BODY=\$(echo \"\$RESPONSE\" | sed '\$d')
        
        if [[ \$HTTP_CODE -ge 200 && \$HTTP_CODE -lt 300 ]]; then
            echo \"\$RESPONSE_BODY\"
            exit 0
        fi
        
        case \$HTTP_CODE in
            401) echo 'Error: Authentication failed - invalid or expired AUTH_TOKEN' ;;
            403) echo 'Error: Access denied - token valid but insufficient permissions' ;;
            404) echo 'Error: Endpoint not found - server URL may be incorrect' ;;
            5[0-9][0-9]) echo \"Error: Server error (\$HTTP_CODE) - report server encountered an issue\" ;;
            000) echo 'Error: No response from server - check network connection' ;;
            *) echo \"Error: Unexpected response (HTTP \$HTTP_CODE): \$RESPONSE_BODY\" ;;
        esac
        exit 1
    " PAYLOAD_CONTENT="$PAYLOAD_CONTENT" &>"$LOG_FILE" & disown
    echo "Report queued for submission (async)."
    echo "Log file: $LOG_FILE"
else
    RESULT=$(submit_report)
    echo "$RESULT"
fi
