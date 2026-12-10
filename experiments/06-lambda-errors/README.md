# Make a Lambda function return errors

**Layer:** Serverless  
**FIS action:** `aws:lambda:invocation-error`  
**Template:** [`template.json`](template.json)

## Hypothesis
If 30% of invocations fail, async events are retried and land in the DLQ, nothing is silently lost, and an alarm pages within 5 minutes.

## Steady state (measure before you start)
Lambda Errors near 0; DLQ empty.

## Blast radius and safety
- Targets only resources tagged `ChaosReady=true` (see the template's `targets`).
- Stop condition: CloudWatch alarm `${STOP_ALARM_ARN}`. If it goes to ALARM, FIS stops the experiment.
- Run in a non-production account first. Tell your team before you start.
- Manual abort at any time: `aws fis stop-experiment --id <experiment-id>`

## Prerequisite
Lambda fault actions need the **AWS FIS Lambda extension** layer on the function and an S3 bucket for fault configuration (set `AWS_FIS_CONFIGURATION_LOCATION` on the function). See the FIS docs: "Use the AWS FIS aws:lambda actions".

## Run it
```bash
./scripts/run-experiment.sh experiments/06-lambda-errors
```

## What to watch
- Lambda Errors and DestinationDeliveryFailures
- DLQ / on-failure destination depth
- Alarm and on-call notification timing

## Expected result
Errors rise, retries recover most events, the rest reach the DLQ, the alarm fires.

## Common weaknesses this finds
| What breaks | How to fix it |
|---|---|
| No DLQ or on-failure destination, so events vanish | Add an SQS DLQ or on-failure destination |
| No alarm on error rate | Alarm on Errors / Invocations ratio |
| Non-idempotent handler double-processes on retry | Make handlers idempotent (Powertools idempotency) |

## After the run
Record the result in [`docs/experiment-log-template.md`](../../docs/experiment-log-template.md): was the hypothesis right, what surprised you, and which fix you'll ship.
