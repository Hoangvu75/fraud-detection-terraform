#!/usr/bin/env bash
# Opens Airflow in the browser, signed in as admin. The token of the sign-in is good for one minute, as on AWS.
set -euo pipefail
source "$(dirname "$0")/env.sh"
token=$(aws mwaa create-web-login-token --name fraud --query WebToken --output text)
windows_temp=$(cd /mnt/c && cmd.exe /c 'echo %TEMP%' 2>/dev/null | tr -d '\r')
page="$windows_temp\\fraud-airflow.html"
cat > "$(wslpath "$page")" <<HTML
<form method="post" action="http://localhost:8700/pluginsv2/aws_mwaa/login"><input type="hidden" name="token" value="$token"></form>
<script>document.forms[0].submit()</script>
HTML
if [ "${1:-}" = --print ]; then echo "$page"; else
  explorer.exe "$page" || true # signs in, and leaves an empty tab
  sleep 3
  explorer.exe http://localhost:8700/ || true
fi
