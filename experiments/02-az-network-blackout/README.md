# Black out one Availability Zone's subnets

**Layer:** Network  
**FIS action:** `aws:network:disrupt-connectivity`  
**Template:** [`template.json`](template.json)

## Hypothesis
If one AZ becomes unreachable, traffic shifts to the healthy AZs within 2 minutes and the app stays within its availability SLO.

## Steady state (measure before you start)
Requests are served from all AZs; per-AZ error rates are flat.

## Blast radius and safety
- Targets only resources tagged `ChaosReady=true` (see the template's `targets`).
- Stop condition: CloudWatch alarm `${STOP_ALARM_ARN}`. If it goes to ALARM, FIS stops the experiment.
- Run in a non-production account first. Tell your team before you start.
- Manual abort at any time: `aws fis stop-experiment --id <experiment-id>`

## Run it
```bash
./scripts/run-experiment.sh experiments/02-az-network-blackout
```

## What to watch
- ALB per-AZ metrics (HealthyHostCount by AvailabilityZone)
- NAT gateway and cross-AZ dependency errors
- Database and cache connection errors

## Expected result
Targets in the blacked-out AZ go unhealthy, the ALB routes to other AZs, and capacity scales out to cover the lost AZ.

## Common weaknesses this finds
| What breaks | How to fix it |
|---|---|
| Only one NAT gateway, so all private subnets lose internet egress | One NAT gateway per AZ |
| Primary DB or cache lives in that AZ and failover is not automatic | Multi-AZ RDS / Aurora and Multi-AZ ElastiCache |
| Static stability missing: remaining AZs can't absorb load | Over-provision so N-1 AZs carry peak load; consider ARC zonal shift |

## After the run
Record the result in [`docs/experiment-log-template.md`](../../docs/experiment-log-template.md): was the hypothesis right, what surprised you, and which fix you'll ship.
