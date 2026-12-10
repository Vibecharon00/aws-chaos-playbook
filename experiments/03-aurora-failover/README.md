# Fail over an Aurora cluster

**Layer:** Data  
**FIS action:** `aws:rds:failover-db-cluster`  
**Template:** [`template.json`](template.json)

## Hypothesis
If the Aurora writer fails over, the app reconnects to the new writer within 60 s, without manual action and without losing committed writes.

## Steady state (measure before you start)
Write latency and DB connection errors at baseline; app error rate near 0.

## Blast radius and safety
- Targets only resources tagged `ChaosReady=true` (see the template's `targets`).
- Stop condition: CloudWatch alarm `${STOP_ALARM_ARN}`. If it goes to ALARM, FIS stops the experiment.
- Run in a non-production account first. Tell your team before you start.
- Manual abort at any time: `aws fis stop-experiment --id <experiment-id>`

## Run it
```bash
./scripts/run-experiment.sh experiments/03-aurora-failover
```

## What to watch
- App DB connection errors and retry counts
- Aurora DatabaseConnections, writer/reader role switch in events
- End-to-end write success rate

## Expected result
Brief spike in write errors (under 30-60 s), then full recovery via the cluster endpoint.

## Common weaknesses this finds
| What breaks | How to fix it |
|---|---|
| App caches the old writer IP (JVM DNS TTL) | Use the cluster endpoint and low DNS TTL, or RDS Proxy |
| Connection pool never evicts dead connections | Enable pool validation / max lifetime |
| No retries with backoff on transient errors | Add retry with jittered exponential backoff |

## After the run
Record the result in [`docs/experiment-log-template.md`](../../docs/experiment-log-template.md): was the hypothesis right, what surprised you, and which fix you'll ship.
