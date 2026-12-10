# Add latency to a Lambda function

**Layer:** Serverless  
**FIS action:** `aws:lambda:invocation-add-delay`  
**Template:** [`template.json`](template.json)

## Hypothesis
If a downstream Lambda gets 3 s slower, callers time out fast, fall back gracefully, and the user-facing API keeps p99 under its SLO.

## Steady state (measure before you start)
Lambda Duration p99 at baseline; API Gateway 5xx near 0.

## Blast radius and safety
- Targets only resources tagged `ChaosReady=true` (see the template's `targets`).
- Stop condition: CloudWatch alarm `${STOP_ALARM_ARN}`. If it goes to ALARM, FIS stops the experiment.
- Run in a non-production account first. Tell your team before you start.
- Manual abort at any time: `aws fis stop-experiment --id <experiment-id>`

## Prerequisite
Lambda fault actions need the **AWS FIS Lambda extension** layer on the function and an S3 bucket for fault configuration (set `AWS_FIS_CONFIGURATION_LOCATION` on the function). See the FIS docs: "Use the AWS FIS aws:lambda actions".

## Run it
```bash
./scripts/run-experiment.sh experiments/05-lambda-latency
```

## What to watch
- Lambda Duration, Throttles, ConcurrentExecutions
- API Gateway Latency and 5XXError
- Downstream queue age (if async)

## Expected result
Callers hit their own timeout, return a degraded response, concurrency rises but stays under limits.

## Common weaknesses this finds
| What breaks | How to fix it |
|---|---|
| Caller timeout longer than API Gateway's 29 s limit | Set client timeouts below upstream timeouts |
| Concurrency spikes and throttles other functions | Reserved concurrency per function |
| Retries amplify load (retry storm) | Retry budgets and circuit breakers |

## After the run
Record the result in [`docs/experiment-log-template.md`](../../docs/experiment-log-template.md): was the hypothesis right, what surprised you, and which fix you'll ship.
