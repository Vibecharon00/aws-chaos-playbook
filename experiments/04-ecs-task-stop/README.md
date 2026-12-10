# Kill ECS tasks of a service

**Layer:** Compute  
**FIS action:** `aws:ecs:stop-task`  
**Template:** [`template.json`](template.json)

## Hypothesis
If half the tasks die at once, ECS restores desired count within 2 minutes and the remaining tasks absorb traffic without breaching the latency SLO.

## Steady state (measure before you start)
RunningTaskCount = desiredCount; p99 latency inside SLO.

## Blast radius and safety
- Targets only resources tagged `ChaosReady=true` (see the template's `targets`).
- Stop condition: CloudWatch alarm `${STOP_ALARM_ARN}`. If it goes to ALARM, FIS stops the experiment.
- Run in a non-production account first. Tell your team before you start.
- Manual abort at any time: `aws fis stop-experiment --id <experiment-id>`

## Run it
```bash
./scripts/run-experiment.sh experiments/04-ecs-task-stop
```

## What to watch
- ECS RunningTaskCount vs DesiredCount
- Target group 5xx and latency
- CPU/memory utilisation of surviving tasks

## Expected result
Survivors take the load, new tasks start and pass health checks, users barely notice.

## Common weaknesses this finds
| What breaks | How to fix it |
|---|---|
| Slow container start (big image, long warm-up) | Slim images, pre-warm, lower startup time |
| Survivors hit CPU limits and cascade | Target-tracking autoscaling with headroom |
| Health check grace period too short, so new tasks get killed | Tune healthCheckGracePeriodSeconds |

## After the run
Record the result in [`docs/experiment-log-template.md`](../../docs/experiment-log-template.md): was the hypothesis right, what surprised you, and which fix you'll ship.
ECS tasks: tag the service with `ChaosReady=true` and set `propagateTags: SERVICE` so tasks inherit it.
