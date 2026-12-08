# FormFlow – Phase 0 Design Worksheet

## 1. Project Overview

**Project Name:** FormFlow – Cloud-Native Form Builder

**Objective:** Design, containerize, deploy, and automate the deployment of a three-tier web application using Docker, Docker Compose, AWS EC2, Docker Hub, and GitHub Actions.

**Cloud Platform:** Amazon Web Services (AWS)

**Deployment Environment:** Ubuntu 22.04 LTS on Amazon EC2

## 2. System Architecture

FormFlow uses a three-tier architecture.

| Tier | Component | Responsibility | Container |
|---|---|---|---|
| Presentation | Frontend | User interface and browser requests | formflow-frontend |
| Application | Backend | Application logic and API endpoints | formflow-backend |
| Data | PostgreSQL | Persistent application data | formflow-database |

### Architecture Flow

1. Users access FormFlow through the public EC2 IP address over HTTP.
2. The frontend serves the application interface.
3. The frontend communicates with the backend API.
4. The backend communicates with PostgreSQL over the internal Docker network.
5. PostgreSQL stores application data persistently.

### Network Boundaries

- Public access: HTTP port 80.
- Backend: Internal application port 3000.
- Database: Internal PostgreSQL port 5432.
- SSH: Port 22 for administrative access, restricted to trusted IP addresses after deployment testing.
- Docker Compose provides service-to-service communication.

The database and backend are not intended to be exposed directly to the public internet.

## 3. Containerization Strategy

Each application tier is containerized independently.

- Frontend: Built from the frontend Dockerfile.
- Backend: Built from the backend Dockerfile.
- Database: Uses the official PostgreSQL 16 Alpine image.

Docker Compose coordinates the containers, environment configuration, networking, and persistent database storage.

## 4. Image Versioning and Tagging Strategy

FormFlow uses versioned Docker image tags rather than relying on the `latest` tag.

The CI/CD pipeline generates an image tag using:

`VERSION-SHORT_SHA`

Example:

`0.1.2-c701800`

Images are published to Docker Hub:

- `uwaky/formflow-frontend`
- `uwaky/formflow-backend`

The Git commit SHA is also supplied as build metadata to help identify the source code associated with a deployment.

For rollback testing, the workflow can append `-fault-test` to the candidate image tag.

## 5. Environment Configuration and Secrets Management

Sensitive configuration is stored outside source control.

### Configuration variables

- `APP_VERSION`
- `GIT_SHA`
- `POSTGRES_USER`
- `POSTGRES_PASSWORD`
- `POSTGRES_DB`

### Secrets management

- The server `.env` file contains deployment configuration and database credentials.
- The `.env` file is excluded from Git using `.gitignore`.
- `.env.example` documents required variable names without containing real secrets.
- GitHub Actions repository secrets store the Docker Hub credentials and SSH deployment credentials.
- SSH private keys and access tokens must never be committed to the repository.
- The server `.env` file has restricted file permissions.

GitHub Actions secrets include:

- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`
- `VM_HOST`
- `VM_USER`
- `VM_SSH_KEY`

## 6. Deployment Strategy

The deployment process is automated using GitHub Actions.

1. A code change is pushed to the configured deployment branch.
2. GitHub Actions checks out the source code.
3. The workflow generates a versioned image tag.
4. Docker Buildx builds the frontend and backend images.
5. Images are pushed to Docker Hub.
6. The workflow connects to the AWS EC2 virtual machine over SSH.
7. Deployment files are copied to the server.
8. The deployment script pulls and starts the selected image versions.
9. Health checks verify the application and database connection.
10. The workflow verifies public application accessibility.

## 7. Rollback Strategy

The deployment script records the previous application version and commit SHA before attempting a new deployment.

If the candidate deployment fails its health gate:

1. The deployment script detects the failure.
2. It retrieves the previous version information.
3. It restores the previous frontend and backend images.
4. Docker Compose restarts the previous application version.
5. Health checks verify the restored deployment.
6. The deployment log records the rollback result.

A controlled rollback test was performed successfully. The candidate deployment `0.1.2-c701800-fault-test` failed deliberately, and the previous version `0.1.2-c701800` was restored.

## 8. Availability and Security Considerations

- Use Docker health checks to monitor service status.
- Use persistent Docker volumes for database data.
- Keep database and backend ports private.
- Use SSH key authentication.
- Restrict SSH access to trusted IP addresses.
- Keep credentials out of source control.
- Use immutable versioned image tags.
- Maintain deployment logs and rollback evidence.

## 9. Risks and Mitigation

| Risk | Mitigation |
|---|---|
| Failed deployment | Automated health checks and rollback |
| Credential exposure | Environment files and GitHub secrets |
| Database data loss | Persistent Docker volumes and backups |
| Incorrect image version | Commit-based image tags |
| Unauthorized server access | SSH keys and restricted security-group rules |
| Application downtime | Health verification and recovery procedures |

## 10. Phase 0 Completion Summary

The FormFlow design establishes a three-tier architecture, containerization boundaries, image versioning strategy, environment and secrets management, deployment process, and rollback approach.

The architecture was subsequently implemented and tested on AWS EC2 using Docker Compose and GitHub Actions.

**Status:** Design completed and implementation validated through deployment and controlled rollback testing.