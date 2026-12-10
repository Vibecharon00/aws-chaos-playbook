# Running a game day

A game day is a planned session where the team runs chaos experiments together and practises the response.

## Before (1 week out)
- Pick 2-3 experiments from this repo. Start with the ones you are *most* confident about; confidence is the thing being tested.
- Write each hypothesis in one sentence.
- Confirm dashboards, alarms and the stop-condition alarm exist.
- Agree roles: **Commander** (runs it, calls abort), **Observer** (watches metrics), **Scribe** (timeline), **On-call** (responds as if it were real).
- Tell stakeholders the window.

## During (60-90 minutes)
1. Check steady state. If the system is already unhealthy, don't start.
2. Read the hypothesis out loud.
3. Start the experiment; scribe notes timestamps.
4. Watch: did the alarm fire? did on-call get paged? did auto-recovery work?
5. Abort if user impact goes past the agreed limit.

## After (same day)
- Fill in the [experiment log](experiment-log-template.md).
- For each surprise, create a ticket with an owner and a date.
- Re-run the experiment after the fix. Once it passes twice, schedule it (EventBridge Scheduler + `fis:StartExperiment`).
