# Rollout and rollback

A deploy is a risk decision. Choose a staged rollout and write the threshold
that turns it back before the first user sees it.

## Staged rollout

1. Deploy to staging and exercise the full flow.
2. Deploy to production behind a flag, default off.
3. Enable for the team for 24 hours; fix what they find.
4. Canary at 5% against a 24-48 hour baseline.
5. Raise to 25%, 50%, then 100%, watching the same signals at each step.
6. Monitor for one week, then remove the flag and dead code.

## Rollback thresholds

Roll back or pause the rollout when any holds:
- error rate above 2x baseline;
- p95 latency above +50%;
- new JavaScript error in more than 0.1% of sessions;
- business metric down more than 5%.

## Rollback plan template
- Change and flag name:
- Trigger thresholds (above):
- Rollback action and command:
- Time target: flag under 1 minute, redeploy under 5, database under 15.
- Data impact and repair:
- Who decides and who is notified:

## First hour after launch

1. Confirm the version and flag state in production.
2. Watch errors, latency and traffic for 10 minutes.
3. Run one real user flow end to end.
4. Check logs and alerts for a new signature.
5. Confirm rollback still works.
6. Post the status and next check time.

## Error budget gate

Check the error budget before starting:
- more than 20% remaining: ship normally;
- 0-20% remaining: slow rollout only, smaller steps;
- exhausted: freeze feature launches until the budget recovers.
