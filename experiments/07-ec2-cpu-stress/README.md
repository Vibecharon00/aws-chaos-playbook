# Burn CPU on EC2 instances

**Layer:** Compute  
**FIS action:** `aws:ssm:send-command`  
**Template:** [`template.json`](template.json)

## Hypothesis
If one instance hits 90% CPU, target-tracking scaling adds capacity before latency breaches the SLO, and alarms tell us which host is hot.

## Steady state (measure before you start)
CPU under 50% fleet-wide, latency at baseline.

## Blast radius and safety
- Targets only resources tagged `ChaosReady=true` (see the template's `targets`).
- Stop condition: CloudWatch alarm `${STOP_ALARM_ARN}`. If it goes to ALARM, FIS stops the experiment.
- Run in a non-production account first. Tell your team before you start.
- Manual abort at any time: `aws fis stop-experiment --id <experiment-id>`

## Run it
```bash
./scripts/run-experiment.sh experiments/07-ec2-cpu-stress
```

## What to watch
- CPUUtilization per instance and ASG average
- ASG scaling activities
- p99 latency

## Expected result
Latency rises a little on one host; autoscaling reacts; no user-visible errors.

## Common weaknesses this finds
| What breaks | How to fix it |
|---|---|
| Scaling policy uses a long period so it never reacts | Target tracking at 50-60% with 1-min metrics |
| Load balancer keeps sending traffic to the hot host | Least outstanding requests routing on ALB |
| No per-host alarm | Per-instance CPU alarm |

## After the run
Record the result in [`docs/experiment-log-template.md`](../../docs/experiment-log-template.md): was the hypothesis right, what surprised you, and which fix you'll ship.
