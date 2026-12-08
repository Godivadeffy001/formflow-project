# FormFlow – Incident Report

## 1. Incident Title
Controlled Deployment Failure and Automatic Rollback Test

## 2. Incident Classification
- **Type:** Controlled deployment failure test
- **Environment:** AWS EC2 – Ubuntu 22.04
- **Application:** FormFlow Cloud-Native Form Builder
- **Severity:** Low – planned test, no sustained service outage
- **Outcome:** Successful automatic rollback

## 3. Incident Summary
A controlled deployment failure was triggered through the FormFlow GitHub Actions CI/CD workflow to verify that the deployment script could detect a failed health gate and restore the previous working application version.

The test deployment was deliberately configured with the `force-fail` argument. The deployment script detected the deliberate failure and automatically restored the previous working version.

## 4. Symptoms Observed
- The GitHub Actions workflow finished with a failed status.
- The deployment log recorded a deliberate health-gate failure.
- The deployment script initiated its rollback procedure.
- The previous application version was restored successfully.

## 5. Investigation and Timeline

| Time (UTC) | Event |
|---|---|
| 18:29:27 | Previous deployment recorded as version 0.1.2 |
| 18:29:48 | Deployment 0.1.2-c701800 passed its health gate |
| 18:39:04 | Controlled fault-test deployment started |
| 18:39:25 | Deliberate health-gate failure detected |
| 18:39:25 | Rollback to 0.1.2-c701800 started |
| 18:39:43 | Previous version successfully restored |

## 6. Root Cause
The failure was intentional. The GitHub Actions workflow was manually started with the `simulate_failure` input enabled.

This caused the deployment job to pass the `force-fail` argument to the deployment script. The script deliberately failed the health gate to test its rollback handling.

This was not caused by an application defect, database failure, or infrastructure outage.

## 7. Resolution
The deployment script automatically:
1. Detected the failed health gate.
2. Identified the previous working version.
3. Restored the previous backend and frontend image versions.
4. Restarted the application services.
5. Confirmed that the restored deployment passed its health check.

The log recorded:

`REVERTED: Successfully restored 0.1.2-c701800`

## 8. Post-Incident Verification
The following containers were confirmed healthy after rollback:

- Frontend: `uwaky/formflow-frontend:0.1.2-c701800`
- Backend: `uwaky/formflow-backend:0.1.2-c701800`
- Database: `postgres:16-alpine`

The Docker Compose status confirmed all three services were running and healthy.

## 9. Lessons Learned
- Health checks are essential for detecting unsuccessful deployments.
- Automatic rollback reduces the risk of leaving an application in a failed state.
- Versioned Docker images make restoration of previous releases possible.
- Deployment logs provide evidence for investigating failures.
- Controlled failure testing helps validate recovery procedures before a real incident occurs.

## 10. Preventive and Improvement Actions
- Continue using immutable, versioned Docker image tags.
- Retain deployment and rollback logs.
- Run controlled rollback tests before final capstone submission.
- Monitor frontend, backend, and database health after every deployment.
- Restrict SSH access to trusted IP addresses after deployment testing.

## 11. Evidence
The following evidence was captured for this test:

1. Successful GitHub Actions CI/CD deployment.
2. GitHub Actions controlled rollback test.
3. AWS deployment log showing the deliberate failure and successful restoration.
4. Docker Compose status showing all three containers healthy after rollback.

## 12. Final Outcome
The controlled deployment failure and automatic rollback test was successful. FormFlow restored the previous working application version, and all three application services were confirmed healthy after recovery.