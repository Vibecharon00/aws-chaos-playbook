#!/usr/bin/env bash
# Usage: ./scripts/run-experiment.sh experiments/<scenario>
# Fills ${VARS} in template.json, creates the FIS template, starts it, and follows its state.
set -euo pipefail
dir="${1:?usage: $0 experiments/<scenario>}"
: "${AWS_REGION:?set AWS_REGION}" "${ACCOUNT_ID:?set ACCOUNT_ID}" "${FIS_ROLE_ARN:?set FIS_ROLE_ARN}" "${STOP_ALARM_ARN:?set STOP_ALARM_ARN}"
command -v envsubst >/dev/null || { echo "envsubst not found (install gettext)"; exit 1; }

rendered=$(mktemp)
envsubst < "$dir/template.json" > "$rendered"
if grep -q '\${' "$rendered"; then echo "Unset variables left in template:"; grep -o '\${[A-Z_]*}' "$rendered" | sort -u; exit 1; fi

echo "Creating experiment template from $dir ..."
tid=$(aws fis create-experiment-template --region "$AWS_REGION" --cli-input-json "file://$rendered" --query experimentTemplate.id --output text)
echo "Template: $tid"
read -r -p "Start the experiment now? Type 'break it' to continue: " ok
[[ "$ok" == "break it" ]] || { echo "Cancelled."; exit 0; }

eid=$(aws fis start-experiment --region "$AWS_REGION" --experiment-template-id "$tid" --query experiment.id --output text)
echo "Experiment: $eid  (abort: aws fis stop-experiment --id $eid)"
while true; do
  state=$(aws fis get-experiment --region "$AWS_REGION" --id "$eid" --query experiment.state.status --output text)
  echo "$(date +%T)  $state"
  case "$state" in completed|stopped|failed) break;; esac
  sleep 15
done
aws fis get-experiment --region "$AWS_REGION" --id "$eid" --query experiment.state
