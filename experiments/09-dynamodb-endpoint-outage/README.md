# Cut a subnet off from DynamoDB

**Layer:** Dependencies  
**FIS action:** `aws:network:disrupt-connectivity`  
**Template:** [`template.json`](template.json)

## Hypothesis
If DynamoDB is unreachable, reads are served from cache, writes are queued, and the app degrades instead of failing hard.

## Steady state (measure before you start)
DynamoDB SuccessfulRequestLatency at baseline; app errors near 0.

## Blast radius and safety
- Targets only resources tagged `ChaosReady=true` (see the template's `targets`).
- Stop condition: CloudWatch alarm `${STOP_ALARM_ARN}`. If it goes to ALARM, FIS stops the experiment.
- Run in a non-production account first. Tell your team before you start.
- Manual abort at any time: `aws fis stop-experiment --id <experiment-id>`

## Run it
```bash
./scripts/run-experiment.sh experiments/09-dynamodb-endpoint-outage
```

## What to watch
- App errors by dependency
- Cache hit ratio
- Queue depth for deferred writes

## Expected result
Degraded mode switches on, users see stale-but-valid data, writes drain after recovery.

## Common weaknesses this finds
| What breaks | How to fix it |
|---|---|
| Requests hang until default SDK timeout (long) | Set short connect/read timeouts |
| No fallback path, so the whole page 500s | Add a cache-aside fallback and a write queue |
| Health check depends on DynamoDB, so all hosts are pulled | Keep liveness checks shallow |

## After the run
Record the result in [`docs/experiment-log-template.md`](../../docs/experiment-log-template.md): was the hypothesis right, what surprised you, and which fix you'll ship.
