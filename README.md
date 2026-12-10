# AWS Chaos Playbook

Break your AWS app on purpose, safely, before production does it for you.

This repo holds ready-to-run **AWS Fault Injection Service (FIS)** experiment templates, one runbook per experiment, and a simple game-day guide. Every experiment starts from a written hypothesis, targets only tagged resources, and stops itself when a CloudWatch alarm fires.

> Companion to the article **["Your AWS App Is Not Resilient Until You've Broken It On Purpose"](https://medium.com/@vibe.charan/your-aws-app-is-not-resilient-until-youve-broken-it-on-purpose-48995ac82476)** by Vibe Charon ([Break It With Vibe](https://breakitwithvibe.vercel.app)).

## Experiments

| # | Scenario | Layer | FIS action |
|---|---|---|---|
| [01](experiments/01-ec2-instance-stop) | Stop an EC2 instance behind an Auto Scaling group | Compute | `aws:ec2:stop-instances` |
| [02](experiments/02-az-network-blackout) | Black out one Availability Zone's subnets | Network | `aws:network:disrupt-connectivity` |
| [03](experiments/03-aurora-failover) | Fail over an Aurora cluster | Data | `aws:rds:failover-db-cluster` |
| [04](experiments/04-ecs-task-stop) | Kill ECS tasks of a service | Compute | `aws:ecs:stop-task` |
| [05](experiments/05-lambda-latency) | Add latency to a Lambda function | Serverless | `aws:lambda:invocation-add-delay` |
| [06](experiments/06-lambda-errors) | Make a Lambda function return errors | Serverless | `aws:lambda:invocation-error` |
| [07](experiments/07-ec2-cpu-stress) | Burn CPU on EC2 instances | Compute | `aws:ssm:send-command` |
| [08](experiments/08-api-throttling) | Throttle AWS API calls made by your app | Dependencies | `aws:fis:inject-api-throttle-error` |
| [09](experiments/09-dynamodb-endpoint-outage) | Cut a subnet off from DynamoDB | Dependencies | `aws:network:disrupt-connectivity` |

## Quick start

1. **Pick a non-production account** and a region.
2. **Create the FIS role and a log group**
   ```bash
   aws cloudformation deploy --stack-name chaos-playbook-setup \
     --template-file setup/fis-setup.yaml --capabilities CAPABILITY_NAMED_IAM
   ```
3. **Create a stop-condition alarm** on something users feel (5xx rate, p99 latency). Example in [`setup/stop-alarm.md`](setup/stop-alarm.md).
4. **Tag what may be broken:** `ChaosReady=true` on the instances, subnets, clusters, tasks or functions you're willing to hurt.
5. **Set variables and run**
   ```bash
   export AWS_REGION=us-east-1
   export ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
   export FIS_ROLE_ARN=$(aws cloudformation describe-stacks --stack-name chaos-playbook-setup \
     --query "Stacks[0].Outputs[?OutputKey=='FisRoleArn'].OutputValue" --output text)
   export STOP_ALARM_ARN=arn:aws:cloudwatch:$AWS_REGION:$ACCOUNT_ID:alarm:chaos-stop-5xx
   export TARGET_AZ=us-east-1a              # only for 02-az-network-blackout
   export APP_ROLE_ARN=arn:aws:iam::...     # only for 08-api-throttling

   ./scripts/run-experiment.sh experiments/01-ec2-instance-stop
   ```

## The loop

```
 steady state ──► hypothesis ──► inject fault ──► observe ──► learn & fix ──► automate
      ▲                                                                         │
      └─────────────────────────────────────────────────────────────────────────┘
```

1. **Define steady state** with metrics users feel.
2. **Write a hypothesis**: "If X fails, then Y happens, and users see Z."
3. **Limit the blast radius**: tags, percentages, one AZ, short durations.
4. **Inject** with FIS, with a stop condition armed.
5. **Observe** dashboards, alarms and on-call flow.
6. **Fix** the weakness, then **re-run** until it passes, then schedule it.

## Docs
- [Game-day guide](docs/game-day.md)
- [Experiment log template](docs/experiment-log-template.md)
- [Well-Architected mapping](docs/well-architected-mapping.md)

## Safety
- Never run these first in production. Start in dev, then staging, then a small slice of production with approval.
- `aws:ec2:terminate-instances` is not used here because it's irreversible; stop is enough to prove self-healing.
- FIS charges per action-minute. Short experiments in a sandbox cost a few cents; check the [FIS pricing page](https://aws.amazon.com/fis/pricing/).

## License
MIT
