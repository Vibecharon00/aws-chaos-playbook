# Well-Architected Reliability mapping

How the experiments in this repo map to best practices in the AWS Well-Architected Reliability pillar.

| Experiment | Reliability best practice it tests |
|---|---|
| 01 EC2 instance stop | REL 11: detect failure and automatically heal (health checks + Auto Scaling) |
| 02 AZ network blackout | REL 10: use fault isolation (multi-AZ, static stability) |
| 03 Aurora failover | REL 9/11: data tier failover and client reconnect behaviour |
| 04 ECS task stop | REL 11: self-healing workloads; REL 7: adapt to demand |
| 05 Lambda latency | REL 5: set client timeouts; avoid retry storms |
| 06 Lambda errors | REL 5: graceful degradation; REL 6: monitor and alarm |
| 07 EC2 CPU stress | REL 7: scaling responds to demand |
| 08 API throttling | REL 5: retries with backoff and jitter |
| 09 DynamoDB endpoint outage | REL 5: degrade gracefully when a dependency fails |
| All | REL 12: test reliability using chaos engineering |
