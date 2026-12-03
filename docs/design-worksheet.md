# FormFlow — Phase 0 Design Worksheet

## 2.1 Tier Boundaries

FormFlow will use a three-tier architecture consisting of a frontend,
backend API, and database. Each tier will run in its own Docker container.

### 1. Frontend — Nginx

The frontend container will use Nginx to serve the built React application
to users through HTTP on port 80.

It will also act as a reverse proxy, forwarding API requests to the backend.
This keeps the backend from needing to be directly exposed to the public
internet.

### 2. Backend — Node.js API

The backend container will run the FormFlow API built with Node.js and
Express.

It will handle application logic, form management, submissions, validation,
and communication with the database.

The backend will communicate with PostgreSQL over the internal Docker
network. It will not need a publicly exposed port.

### 3. Database — PostgreSQL

The database container will run PostgreSQL and store FormFlow application
data, including forms, fields, submissions, and submission answers.

Persistent Docker storage will be used so that database data survives
container replacement or restart.

The database will not be exposed directly to the public internet.

### Why Each Tier Has Its Own Container

- **Independent lifecycle:** Each service can be updated or restarted without
  rebuilding the other services.
- **Separation of responsibilities:** The frontend handles presentation,
  the backend handles application logic, and the database handles storage.
- **Security:** Only the frontend is publicly accessible. The backend and
  database communicate over the internal Docker network.
- **Maintainability:** Each service can be configured, monitored, and
  troubleshot independently.

### Architecture Flow

User's Browser
    |
    | HTTP — Port 80
    v
Frontend Container (Nginx + React)
    |
    | Internal Docker Network
    v
Backend Container (Node.js + Express API)
    |
    | Internal Docker Network
    v
Database Container (PostgreSQL)

## 2.2 Versioning and Tagging Strategy

### Versioning Approach

FormFlow will use Semantic Versioning (MAJOR.MINOR.PATCH).

Example: 1.0.0

- MAJOR: Breaking changes.
- MINOR: New features that remain backward compatible.
- PATCH: Bug fixes and small improvements.

### Docker Image Tagging

The frontend and backend will have separate Docker Hub images.

Each release will use two tags:

1. A release version tag, for example 1.0.0.
2. A Git commit tag, using the full 40-character Git commit SHA,
for example sha-<full-40-character-commit-SHA>.
Production deployments will use the exact commit SHA tag to identify
the precise image being deployed.

The `latest` tag will not be used for production deployments or image pushes.

### Identifying the Live Production Version

The running application will expose its version and Git commit SHA through
the backend health endpoint:

/api/health

The endpoint will return:

- Application version
- Git commit SHA
- Application health status
- Database connection status

The deployment log will also record the image tags used for every release.

### Rollback Procedure

If a new deployment fails:

1. Identify the last known-good deployment from the deployment log.
2. Retrieve the exact frontend and backend image tags used in that deployment.
3. Update the Docker Compose configuration to use those previous image tags.
4. Pull the previous images from Docker Hub.
5. Restart the services using the previous image versions.
6. Check the application health endpoint and confirm database connectivity.
7. Record the rollback in the deployment log.
8. Preserve the PostgreSQL Docker volume during rollback. Never use `docker compose down -v` because it can delete persistent database data.
9. Capture screenshots showing that the previous version is running successfully.
This approach allows FormFlow to release frequently while retaining
a reliable way to identify and restore a known-good production version.


## 2.3 Secrets Handling Plan

### Secrets Required by FormFlow

FormFlow requires the following secrets for local operation and automated deployment:

| Secret | Purpose | Where It Will Be Stored |
|---|---|---|
| PostgreSQL password | Authenticates the backend to the PostgreSQL database | Local `.env` file during development and a protected `.env` file on the deployment VM |
| Docker Hub access token | Authenticates GitHub Actions when pushing images to Docker Hub | GitHub repository Actions secret |
| SSH private key | Allows GitHub Actions to connect securely to the deployment VM | GitHub repository Actions secret |

### Non-Secret Configuration

The following values are configuration information and are not treated as secrets:

- Docker Hub username
- Deployment VM public IP address
- Deployment VM SSH username
- Application version
- Git commit SHA

These values may be stored as GitHub Actions variables or normal application configuration.

### Storage and Protection

1. The local `.env` file will contain development credentials and will be excluded from Git using `.gitignore`.
2. The deployment VM will store its production `.env` file outside the Git repository, with restricted file permissions.
3. GitHub Actions will retrieve deployment credentials from repository secrets during the CI/CD workflow.
4. The `.env.example` file will contain placeholder values only, never real credentials.
5. Dockerfiles will not contain passwords, access tokens, SSH keys, or other credentials.
6. Secrets will never be committed to the GitHub repository.
7. Secrets will not be printed in CI/CD logs.

### API Keys

FormFlow does not currently require third-party API keys. If an external service is introduced later, its API key will be stored as a protected secret and injected at runtime.

### Security Commitment

All sensitive credentials will be stored separately from application source code. No secret will be hardcoded in a Dockerfile, included in a Docker image, or committed to the Git repository.
