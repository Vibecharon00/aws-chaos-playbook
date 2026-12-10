# Stop-condition alarm

Every experiment stops itself when this alarm goes to `ALARM`. Base it on what users feel.

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name chaos-stop-5xx \
  --namespace AWS/ApplicationELB \
  --metric-name HTTPCode_Target_5XX_Count \
  --dimensions Name=LoadBalancer,Value=app/my-alb/0123456789abcdef \
  --statistic Sum --period 60 --evaluation-periods 2 \
  --threshold 50 --comparison-operator GreaterThanThreshold \
  --treat-missing-data notBreaching
```

Pick a threshold that is worse than "a small, expected blip" but better than "real customer pain".
For Lambda experiments, use the `Errors` metric of the calling API or function instead.
