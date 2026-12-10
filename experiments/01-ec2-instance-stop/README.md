# Stop an EC2 instance behind an Auto Scaling group

**Layer:** Compute  
**FIS action:** `aws:ec2:stop-instances`  
**Template:** [`template.json`](template.json)

## Hypothesis
If one instance behind the load balancer stops, the ALB marks it unhealthy within 30 s, the ASG launches a replacement, and users see no more than a 1% rise in 5xx.

## Steady state (measure before you start)
ALB HTTPCode_Target_5XX_Count near 0, p99 TargetResponseTime under your SLO, HealthyHostCount = desired capacity.

## Blast radius and safety
- Targets only resources tagged `ChaosReady=true` (see the template's `targets`).
- Stop condition: CloudWatch alarm `${STOP_ALARM_ARN}`. If it goes to ALARM, FIS stops the experiment.
- Run in a non-production account first. Tell your team before you start.
- Manual abort at any time: `aws fis stop-experiment --id <experiment-id>`

## Run it
```bash
./scripts/run-experiment.sh experiments/01-ec2-instance-stop
```

## What to watch
- ALB HealthyHostCount and UnHealthyHostCount
- HTTPCode_Target_5XX_Count / RequestCount
- ASG GroupInServiceInstances and activity history

## Expected result
Health check fails, target is drained, ASG replaces the instance, error rate stays inside SLO.

## Common weaknesses this finds
| What breaks | How to fix it |
|---|---|
| Health check interval x threshold is too slow (minutes of errors) | Tune health check to 10 s x 2 |
| ASG min = 1, so capacity drops to zero | Run at least 2 instances across 2+ AZs |
| Sessions stored on the instance are lost | Move session state to ElastiCache or DynamoDB |

## After the run
Record the result in [`docs/experiment-log-template.md`](../../docs/experiment-log-template.md): was the hypothesis right, what surprised you, and which fix you'll ship.
