# FormFlow Incident Report

## 1. Incident Symptom

The FormFlow application experienced a database authentication failure after the database password configuration on the Amazon ec2 was changed.

The backend could not authenticate successfully with PostgreSQL, resulting in API health-check failures and deployment health-gate problems. The incident was investigated using Docker Compose service status, backend logs, database logs, and API health checks.

## 2. Investigation Trail

The investigation followed these steps:

1. Checked the status of the frontend, backend, and database containers using `docker compose ps`.
2. Examined backend logs using `docker compose logs --tail=40 backend` to identify database connection errors.
3. Examined PostgreSQL logs using `docker compose logs --tail=40 database` to investigate authentication failures.
4. Tested the backend health endpoint internally from the backend container.
5. Tested the API through the Nginx reverse proxy using `curl -i http://localhost/api/health`.
6. Inspected the `.env` and backup configuration files. Both contained only `DOCKERHUB_USER`, `DB_PASSWORD`, and `IMAGE_TAG`.
7. Inspected `deploy/deploy.sh` and confirmed that it loads the environment file and exports the required PostgreSQL and deployment variables.
8. Identified the previous deployment image and commit from the running backend container.

The internal backend health check and Nginx API health check subsequently returned HTTP 200, with the database connected.

## 3. Root Cause

The database authentication failure was associated with a mismatch between the database password supplied by the application and the password retained by PostgreSQL in its persistent data volume.

The configuration restoration attempt also exposed a separate environment-loading issue: the `.env` file did not contain all the variables required for a direct `docker compose up -d` command. The deployment script handled these variables through its own exports.

## 4. Fix and Before/After Proof

The previous working deployment was identified as:

- Image tag: `0.1.2-4aaaece`
- Commit: `4aaaece6761d00c82439857d20a98a6cf5a4b11f`

The previous version was redeployed using:

`./deploy/deploy.sh 0.1.2-4aaaece 4aaaece6761d00c82439857d20a98a6cf5a4b11f`

The deployment completed successfully. The backend and database containers became healthy, and the frontend remained operational.

The final Nginx API health check returned:

- HTTP status: 200 OK
- Application status: `ok`
- Database status: `connected`
- Application version: `0.1.2-4aaaece`

The PostgreSQL persistent volume was preserved throughout the recovery.

### Evidence

- `evidence/T22-I1-database-authentication-failure.png`
- `evidence/T22-I1-database-recovery.png`
- `evidence/T23-investigation-evidence.txt`
- `evidence/T24-after-fix-evidence.txt`

## 5. Design Reflection and Lessons Learned

This incident demonstrated that application rollback and configuration rollback are two different concerns. Restoring a previous container image does not automatically restore environment variables or database credentials. The deployment script also proved important because it supplies required runtime variables before executing Docker Compose.

Future improvements should include centralized and version-controlled configuration templates, secure secret management, validation of required environment variables before deployment, and automated checks to detect configuration drift. Database credential changes should also be managed through a controlled migration or rotation procedure that accounts for PostgreSQL's persistent state.

This incident reinforced the importance of health checks, structured investigation, deployment rollback procedures, and preserving persistent application data during recovery.