# Throttle AWS API calls made by your app

**Layer:** Dependencies  
**FIS action:** `aws:fis:inject-api-throttle-error`  
**Template:** [`template.json`](template.json)

## Hypothesis
If AWS throttles our API calls, the SDK retries with backoff and the job finishes late but correct, without crashing.

## Steady state (measure before you start)
Job success rate 100%, normal duration.

## Blast radius and safety
- Targets only resources tagged `ChaosReady=true` (see the template's `targets`).
- Stop condition: CloudWatch alarm `${STOP_ALARM_ARN}`. If it goes to ALARM, FIS stops the experiment.
- Run in a non-production account first. Tell your team before you start.
- Manual abort at any time: `aws fis stop-experiment --id <experiment-id>`

## Run it
```bash
./scripts/run-experiment.sh experiments/08-api-throttling
```

## What to watch
- App logs for ThrottlingException and retry counts
- Job duration and success rate

## Expected result
More retries and a longer runtime, no failures.

## Common weaknesses this finds
| What breaks | How to fix it |
|---|---|
| Custom code disables SDK retries | Use SDK standard/adaptive retry mode |
| Tight loops hammer the API and make it worse | Cache Describe* results |
| Unhandled exception kills the worker | Catch and back off on throttling |

## After the run
Record the result in [`docs/experiment-log-template.md`](../../docs/experiment-log-template.md): was the hypothesis right, what surprised you, and which fix you'll ship.
