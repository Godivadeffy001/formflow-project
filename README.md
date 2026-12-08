# FormFlow – Cloud-Native Form Builder

FormFlow is a web-based form builder and submission-management application. It allows users to create forms, define field types, collect responses, and retrieve submitted data.

This repository also demonstrates a Cloud DevOps deployment workflow for a containerized three-tier application using Docker, Docker Compose, Docker Hub, AWS EC2, and GitHub Actions.

The project covers:

- Application containerization.
- Versioned Docker image builds and publishing.
- Cloud virtual-machine deployment.
- Automated CI/CD.
- Application and database health checks.
- Deployment failure handling and rollback.
- Incident investigation and technical documentation.

> **Deployment note:** The documented cloud deployment is on AWS EC2 (Ubuntu 22.04 LTS). It is not an Azure deployment. The current implementation is a single-VM Docker Compose deployment; it should not be described as a blue/green or guaranteed zero-downtime deployment.

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Application Architecture](#2-application-architecture)
3. [Technology Stack](#3-technology-stack)
4. [Application Features](#4-application-features)
5. [Project Structure](#5-project-structure)
6. [Local Development](#6-local-development)
7. [REST API Documentation](#7-rest-api-documentation)
8. [Environment Configuration and Secrets](#8-environment-configuration-and-secrets)
9. [Docker Containerization](#9-docker-containerization)
10. [AWS Cloud Infrastructure](#10-aws-cloud-infrastructure)
11. [Continuous Integration and Continuous Deployment](#11-continuous-integration-and-continuous-deployment)
12. [Deployment and Health Verification](#12-deployment-and-health-verification)
13. [Deployment Rollback and Recovery](#13-deployment-rollback-and-recovery)
14. [Incident Management and Troubleshooting](#14-incident-management-and-troubleshooting)
15. [Security Considerations](#15-security-considerations)
16. [Capstone Deliverables Checklist](#16-capstone-deliverables-checklist)
17. [Project Evidence](#17-project-evidence)
18. [Project Outcome](#18-project-outcome)
19. [Future Improvements](#19-future-improvements)

---

## 1. Project Overview

FormFlow provides a browser-based interface for creating forms and collecting submissions. Its application architecture separates the user interface, API/business logic, and persistent database into independent services.

The DevOps implementation packages the frontend and backend as Docker images, uses Docker Compose to run the services together, publishes versioned images to Docker Hub, and deploys them to an AWS EC2 virtual machine through GitHub Actions.

A release is identifiable by its application version and Git commit. The deployment script records the previously running release and attempts to restore it if a candidate deployment fails its health gate.

## 2. Application Architecture

FormFlow uses a three-tier architecture.

### Frontend

- Built with React, TypeScript, and Vite.
- Styled with Tailwind CSS.
- Packaged in a separate Docker image.
- Served by Nginx in the deployed container.
- Exposed publicly through HTTP port `80`.
- Nginx routes API requests to the backend service over the Docker network.

### Backend API

- Built with Node.js, TypeScript, and Express.
- Provides REST endpoints for forms and submissions.
- Connects to PostgreSQL using the internal Docker network.
- Listens on port `4000` in the container.
- Exposes `GET /api/health` for application and database health verification.

### Database

- Uses PostgreSQL 16 Alpine.
- Stores forms, fields, submissions, and responses.
- Uses a named Docker volume for persistent database storage.
- Is not published as a public internet-facing service; the application accesses it over the Docker network.

### Request flow

```text
User's browser
     |
     | HTTP :80
     v
Frontend container (Nginx + React)
     |
     | /api requests over Docker network
     v
Backend container (Node.js + Express :4000)
     |
     | PostgreSQL connection :5432
     v
PostgreSQL database
```

The frontend, backend, and database are separate services so that each tier has a clear responsibility and can be built, configured, and restarted independently.

## 3. Technology Stack

| Area | Technology |
|---|---|
| Frontend | React, TypeScript, Vite, Tailwind CSS |
| Backend | Node.js, TypeScript, Express |
| Database | PostgreSQL 16 Alpine |
| Web server | Nginx |
| Containerization | Docker |
| Container orchestration | Docker Compose |
| Image registry | Docker Hub |
| Cloud platform | Amazon Web Services (AWS) |
| Compute | Amazon EC2 |
| Server operating system | Ubuntu 22.04 LTS |
| CI/CD | GitHub Actions |
| Version control | Git and GitHub |
| Deployment | SSH and Bash |
| Health verification | Docker health checks, HTTP health endpoint, deployment logs |

## 4. Application Features

The application supports the following form-management capabilities:

- Create forms with titles and descriptions.
- Add ordered form fields.
- Mark fields as required.
- Configure options for selection-based fields.
- Retrieve a form using its slug.
- Submit responses to a form.
- Validate submitted responses.
- Retrieve submissions associated with a form.
- Delete forms and their associated records.

Supported field types documented by the application include:

- `short_text`
- `long_text`
- `number`
- `select`
- `radio`
- `checkbox`

## 5. Project Structure

The main project files and folders are organized as follows:

```text
formflow-project/
├── .github/
│   └── workflows/
│       └── ci-cd.yml
├── backend/
│   ├── Dockerfile
│   ├── package.json
│   └── src/
├── database/
│   └── init.sql
├── deploy/
│   └── deploy.sh
├── docs/
│   ├── design-worksheet.md
│   └── incident-report.md
├── evidence/
│   └── deployment and testing screenshots/logs
├── frontend/
│   ├── Dockerfile
│   ├── nginx.conf
│   ├── package.json
│   └── src/
├── infra/
│   └── provision-vm.sh
├── .env.example
├── .gitignore
├── docker-compose.yml
├── package.json
├── README.md
└── VERSION
```

Generated folders such as `node_modules/` and build output such as `dist/` may exist locally but are not source files to commit. The production `.env` file and private key files must remain outside version control.

## 6. Local Development

### Prerequisites

Install the following tools:

- Git.
- Node.js and npm.
- Docker Engine or Docker Desktop.
- Docker Compose.

A local PostgreSQL installation is only needed if you choose to run the backend directly against a separately managed database. For the containerized setup, Docker Compose can run the database service.

### Clone the repository

```bash
git clone https://github.com/Godivadeffy001/formflow-project.git
cd formflow-project
```

### Install dependencies

From the repository root:

```bash
npm install
```

If the repository's package scripts require installation in individual workspaces, follow the scripts declared in the root and application `package.json` files.

### Configure environment variables

Create a local environment file from the example:

```bash
cp .env.example .env
```

On Windows PowerShell, use:

```powershell
Copy-Item .env.example .env
```

Set appropriate local development values in `.env`. Do not copy production credentials into a shared environment, commit `.env`, or paste its contents into issue reports.

### Run the application

Use the development scripts defined in the root and application `package.json` files. The documented development ports are:

| Service | Development port |
|---|---:|
| Frontend (Vite) | `5173` |
| Backend API | `4000` |

The backend API base URL for local development is:

```text
http://localhost:4000/api
```

To run the containerized stack instead, configure the required variables and start the services with:

```bash
docker compose up -d --build
```

Check service status:

```bash
docker compose ps
```

View service logs:

```bash
docker compose logs --tail=100
```

To stop the stack:

```bash
docker compose down
```

Do not add `-v` to the `docker compose down` command unless you intentionally want to remove the named database volume and its stored data.

### Project scripts

The repository documents these root-level scripts. Confirm the current `package.json` if scripts are changed:

| Command | Purpose |
|---|---|
| `npm run dev` | Start the development environment |
| `npm run install:all` | Install dependencies across the project |
| `npm run build` | Build the application |
| `npm run typecheck` | Run TypeScript type checking |

## 7. REST API Documentation

The backend exposes REST endpoints for managing forms and submissions.

**Local development base URL:**

```text
http://localhost:4000/api
```

**Deployed application:** API requests are routed through the frontend's public HTTP endpoint using the `/api` path.

### API endpoints

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/health` | Check application and database health |
| `GET` | `/api/forms` | Retrieve forms |
| `POST` | `/api/forms` | Create a form |
| `GET` | `/api/forms/:slug` | Retrieve a form by slug |
| `DELETE` | `/api/forms/:id` | Delete a form |
| `POST` | `/api/forms/:slug/submissions` | Submit responses to a form |
| `GET` | `/api/forms/:id/submissions` | Retrieve submissions for a form |

### Create a form

**Request**

```http
POST /api/forms
Content-Type: application/json
```

**Example body**

```json
{
  "title": "Event RSVP",
  "description": "Event registration form",
  "fields": [
    {
      "label": "Name",
      "field_type": "short_text",
      "is_required": true
    },
    {
      "label": "Meal Preference",
      "field_type": "radio",
      "options": ["Vegetarian", "Chicken"]
    }
  ]
}
```

Form creation and its ordered fields are stored in a database transaction.

### Submit a form

**Request**

```http
POST /api/forms/:slug/submissions
Content-Type: application/json
```

**Example body**

```json
{
  "answers": {
    "field_id": "John Doe"
  }
}
```

The `answers` object contains field IDs and their submitted values. Depending on the field type, a value may be text, a number, or an array.

### Retrieve submissions

**Request**

```http
GET /api/forms/:id/submissions
```

The response contains form information, fields, and submissions. Answers are associated with their respective field IDs.

### Validation

The backend validates submitted responses before storing them. Invalid submissions are documented to return HTTP `422` with a `details` object identifying validation errors by field ID.

## 8. Environment Configuration and Secrets

The `.env.example` file documents the environment-variable template used by the project. Create a private `.env` file for local or server configuration using that template.

Environment variables documented for the deployment include:

| Variable | Purpose |
|---|---|
| `DOCKERHUB_USER` | Docker Hub username used by deployment configuration |
| `DB_PASSWORD` | Database password used by application/deployment configuration |
| `APP_VERSION` | Application release version |
| `GIT_SHA` | Git commit identifier |
| `POSTGRES_USER` | PostgreSQL username |
| `POSTGRES_PASSWORD` | PostgreSQL password |
| `POSTGRES_DB` | PostgreSQL database name |

The deployment Compose configuration and deployment script may also use image-tag variables to select the exact frontend and backend image versions. Keep those names consistent with the checked-in `.env.example`, `docker-compose.yml`, and `deploy/deploy.sh`.

### GitHub Actions secrets

The CI/CD workflow uses GitHub repository secrets for credentials:

| GitHub secret | Purpose |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub account username |
| `DOCKERHUB_TOKEN` | Docker Hub access token |
| `VM_HOST` | EC2 public IP address or hostname |
| `VM_USER` | SSH login user on the EC2 instance |
| `VM_SSH_KEY` | Private SSH key used by the workflow |

These secrets must be configured in the repository's **Settings → Secrets and variables → Actions** area. Never put secret values in this README, source code, screenshots, or workflow files.

### Secret-handling rules

- Keep `.env` and backup environment files out of Git.
- Keep private SSH keys out of Git.
- Commit `.env.example` only when it contains placeholders and non-secret configuration.
- Use GitHub Actions secrets for CI/CD credentials.
- Rotate any credential that is accidentally exposed.

## 9. Docker Containerization

FormFlow uses Docker to package the frontend and backend into separate application images. PostgreSQL is run from the official PostgreSQL image.

### Application images

The Docker Hub image repositories are:

- `uwaky/formflow-frontend`
- `uwaky/formflow-backend`

The CI/CD workflow builds and pushes versioned images. The tag format combines the application version and a short Git commit SHA:

```text
<VERSION>-<SHORT_COMMIT_SHA>
```

For example, a deployment built from version `0.1.2` and commit `c701800` used:

```text
uwaky/formflow-frontend:0.1.2-c701800
uwaky/formflow-backend:0.1.2-c701800
```

Do not rely on the mutable `latest` tag as the only release identifier. A version-plus-commit tag makes it possible to identify the exact application build.

### Docker Compose

Docker Compose runs the three application tiers together:

| Service | Responsibility |
|---|---|
| Frontend | Serves the React application through Nginx on host port `80` |
| Backend | Handles API requests and application logic on container port `4000` |
| Database | Stores application data using PostgreSQL 16 |

The backend and database communicate over the internal Compose network. The database is not intended to be exposed directly to the public internet.

### Persistent storage

The PostgreSQL service uses a named Docker volume configured in `docker-compose.yml`. This allows database files to survive ordinary container recreation and restarts.

A normal `docker compose down` does not remove named volumes. Avoid `docker compose down -v` unless deleting the database volume is intentional.

Application rollback restores application images; it does not automatically reverse database schema migrations. Database backups and schema migration strategy must be managed separately.

### Container health checks

The Compose configuration includes service health checks. The database check uses PostgreSQL readiness, and the backend check calls the backend health endpoint. The deployment health gate uses application health to decide whether the candidate release is acceptable.

## 10. AWS Cloud Infrastructure

FormFlow is deployed on an AWS EC2 virtual machine running Ubuntu 22.04 LTS.

### Infrastructure configuration

| Component | Configuration |
|---|---|
| Cloud provider | Amazon Web Services |
| Compute service | Amazon EC2 |
| AWS region | `eu-north-1` (Europe/Stockholm) |
| Operating system | Ubuntu 22.04 LTS |
| Instance type | `t3.micro` |
| Container runtime | Docker Engine |
| Orchestration | Docker Compose |
| Public application port | TCP `80` |
| Backend container port | `4000` |
| PostgreSQL port | `5432` on the internal Docker network |

The EC2 instance hosts the frontend, backend, and PostgreSQL containers. The frontend is the public entry point. The backend and database are intended to communicate over the private Docker network.

### Infrastructure provisioning

The repository contains the AWS provisioning script:

```text
infra/provision-vm.sh
```

The script is intended to automate EC2 provisioning using the AWS CLI. Its configuration covers the EC2 instance, Ubuntu image, SSH access, security group, and HTTP access.

The AWS environment used for the deployment was created in `eu-north-1`. Do not rerun provisioning against an existing environment unless you intend to create or replace infrastructure and have reviewed the script's effects.

### Network access

The application is accessed through HTTP port `80`. SSH port `22` is used for administration and automated deployment. Restrict SSH ingress to trusted source IP ranges wherever possible. Do not expose PostgreSQL port `5432` publicly.

## 11. Continuous Integration and Continuous Deployment

GitHub Actions automates the build, publish, deployment, and verification process.

Workflow file:

```text
.github/workflows/ci-cd.yml
```

### Workflow triggers

The workflow supports:

- Automatic execution when changes are pushed to `main`.
- Manual execution through `workflow_dispatch`.
- A manual `simulate_failure` input used to test the deployment rollback path.

### Pipeline stages

#### 1. Build and publish

The build job:

1. Checks out the repository.
2. Reads the application version from `VERSION`.
3. Generates an image tag from the version and short Git commit SHA.
4. Configures Docker Buildx.
5. Authenticates with Docker Hub using GitHub repository secrets.
6. Builds the frontend and backend images.
7. Pushes both versioned images to Docker Hub.

#### 2. Deploy

The deployment job:

1. Connects to the EC2 instance over SSH.
2. Transfers the Compose configuration, deployment script, and database initialization file.
3. Passes the image tag and Git commit identifier to the remote deployment process.
4. Runs `deploy/deploy.sh` on the EC2 instance.
5. Uses the failure-simulation input when a controlled rollback test is requested.

#### 3. Verify

The verification job sends an HTTP request to the public application endpoint and retries while the application initializes. The workflow fails if the public endpoint does not become available within the configured verification period.

A successful workflow run demonstrates that the pipeline completed its configured stages. The deliberate rollback test is expected to make the candidate deployment workflow fail at the health gate while the remote deployment script restores the previous release.

## 12. Deployment and Health Verification

The remote deployment script is:

```text
deploy/deploy.sh
```

It is executed on the AWS EC2 instance by the GitHub Actions deployment job.

### Deployment sequence

The deployment process performs the following high-level operations:

1. Loads the deployment configuration.
2. Identifies and records the currently running application version.
3. Pulls the requested frontend and backend images.
4. Starts or recreates the application services with the candidate image tag.
5. Waits for the service health checks.
6. Checks the backend health gate, including database connectivity.
7. Records the deployment result in the deployment log.

### Backend health endpoint

The backend exposes:

```http
GET /api/health
```

The endpoint is used by the backend health check and deployment health gate to verify that the API is responding and the database connection is available.

To check it locally on the EC2 instance:

```bash
curl -i http://localhost:4000/api/health
```

The deployed frontend is exposed on host port `80`. The GitHub Actions workflow also performs an external HTTP check against the public application endpoint.

### Useful server commands

Run these commands on the **EC2 Ubuntu server**, from the project deployment directory:

```bash
docker compose ps
docker compose logs --tail=100
docker compose logs --tail=100 backend
docker compose logs --tail=100 frontend
```

The Compose service names in log commands must match the service names in the checked-in `docker-compose.yml`.

## 13. Deployment Rollback and Recovery

FormFlow includes automatic rollback handling in:

```text
deploy/deploy.sh
```

Before deploying a candidate release, the script records the previously running application image tag and Git commit. It then deploys the candidate images and evaluates the health gate.

If the candidate deployment fails the health gate, the script attempts to restore the previously running application version.

### Rollback test mechanism

The GitHub Actions workflow includes a manual `simulate_failure` input. When enabled, the workflow builds a candidate tag with a `-fault-test` suffix and passes the `force-fail` argument to the deployment script. The deployment script deliberately fails the health gate so that the rollback logic can be exercised.

### Rollback test performed

The controlled rollback test was performed against the AWS EC2 deployment.

The deployment log recorded the following sequence:

```text
Previous deployment: 0.1.2-c701800
Starting deployment: 0.1.2-c701800-fault-test
FAILED: Deliberate health-gate failure requested for testing.
Starting rollback to 0.1.2-c701800
REVERTED: Successfully restored 0.1.2-c701800
```

After rollback, the frontend, backend, and database containers were reported as healthy, with the frontend and backend restored to image tag `0.1.2-c701800`.

This is a controlled failure test: the candidate release is intentionally rejected by the health gate. It verifies the rollback path; it is not evidence that a naturally occurring application defect was introduced.

### Manual verification after rollback

On the EC2 server, inspect the running containers:

```bash
docker compose ps
```

Inspect the deployment history:

```bash
tail -n 100 /opt/formflow/deploy.log
```

A successful rollback should show a `REVERTED` log entry and the previously deployed image tag should be running again. Confirm the services are healthy after recovery.

### Rollback limitations

- The previous frontend and backend images must remain available in Docker Hub.
- The rollback restores application images and configuration; it does not automatically undo database schema changes.
- Database backup and restore must be handled separately.
- The current deployment is an in-place update on one EC2 instance. It does not provide a separate blue/green environment or a zero-downtime guarantee.

## 14. Incident Management and Troubleshooting

Incident management is part of the FormFlow DevOps work. The project includes an incident report and evidence of investigation and recovery.

The written incident report is stored at:

```text
docs/incident-report.md
```

### Database authentication incident

A database authentication failure was investigated during the project. The investigation included checking service status and application/database logs, reviewing the database authentication configuration, correcting the configuration, restarting affected services, and verifying recovery.

Supporting screenshots and logs are stored in `evidence/`. Refer to the incident report for the symptom, investigation trail, root cause, fix, and design reflection.

### Deployment failure test

The controlled deployment failure test demonstrated:

- Detection of a failed candidate deployment.
- A failing deployment health gate.
- Invocation of the automatic rollback procedure.
- Restoration of the previous application image tag.
- Healthy frontend, backend, and database containers after recovery.

### Troubleshooting commands

Run on the EC2 Ubuntu server:

```bash
docker compose ps
docker compose logs --tail=100
docker compose logs --tail=100 backend
docker compose logs --tail=100 database
curl -i http://localhost:4000/api/health
```

If a service name differs in the Compose file, use the service name defined there. Do not share `.env` values or unredacted credentials when sharing diagnostic output.

## 15. Security Considerations

The project uses the following security practices:

- SSH key-based access to the EC2 instance.
- GitHub Actions secrets for CI/CD credentials.
- Environment variables for deployment configuration.
- `.gitignore` rules for local environment files and private keys.
- Internal Docker networking for backend-to-database communication.
- No public database port is required for normal application access.
- Separate frontend, backend, and database services.

### Current security limitations

- The public frontend is served over HTTP on port `80`; HTTPS/TLS has not been configured.
- SSH access must be restricted to trusted source IP ranges. Avoid leaving SSH open to the entire internet.
- A single EC2 instance is a simple capstone deployment, not a highly available production architecture.
- Automated database backup and restore testing should be added before production use.

For a production deployment, configure HTTPS, tighten network access, rotate credentials, apply least-privilege access, and implement tested database backups.

## 16. Capstone Deliverables Checklist

The following checklist maps the implementation to the project deliverables. Check the repository and evidence folder before final submission to ensure every item is present.

- [x] Frontend Dockerfile.
- [x] Backend Dockerfile.
- [x] Docker Compose configuration for the three application tiers.
- [x] GitHub Actions workflow for image build, publish, deployment, and verification.
- [x] Versioned Docker image tags using application version and commit identity.
- [x] Phase 0 design worksheet at `docs/design-worksheet.md`.
- [x] Incident report at `docs/incident-report.md`.
- [x] AWS EC2 deployment on Ubuntu 22.04 LTS.
- [x] Successful CI/CD deployment.
- [x] Controlled failed-deployment and rollback test.
- [x] Evidence of rollback log and restored healthy containers.
- [ ] Final clean-clone test of all scripts and deployment instructions, if not yet recorded as a separate evidence item.
- [ ] Final submission review to confirm every screenshot and log is committed and readable.

The checklist distinguishes implemented and demonstrated items from final packaging/review tasks. Do not mark a deliverable complete unless its file or evidence is actually present in the repository.

## 17. Project Evidence

The `evidence/` directory contains screenshots and logs from application development, containerization, deployment, incident investigation, and rollback testing.

Evidence includes items such as:

- CI/CD success screenshot.
- Failed GitHub Actions run from the controlled failure test.
- Deployment health-gate failure and rollback log.
- Previous image tag restored after rollback.
- Healthy containers after rollback.
- Database authentication incident investigation and recovery evidence.

Use the actual filenames in `evidence/` when preparing the final submission. Screenshots should show relevant command output or workflow status while hiding credentials, private keys, and sensitive environment values.

## 18. Project Outcome

FormFlow demonstrates an end-to-end Cloud DevOps workflow for a containerized three-tier application.

The completed work includes:

- A frontend, backend API, and PostgreSQL database.
- Dockerfiles and Docker Compose orchestration.
- Versioned frontend and backend images published to Docker Hub.
- AWS EC2 deployment on Ubuntu 22.04 LTS.
- GitHub Actions automation for build, publish, deploy, and verification.
- Application and database health checks.
- A controlled failed-deployment test and successful rollback to the previous image version.
- Incident investigation and supporting documentation.

The project `VERSION` file records the application release version as `0.1.2`. The successful CI/CD deployment used the version-and-commit image tag `0.1.2-c701800`.

## 19. Future Improvements

Potential improvements include:

- HTTPS/TLS with a domain name.
- Automated PostgreSQL backups and tested restoration.
- Centralized application logging.
- Infrastructure as Code, such as Terraform.
- More comprehensive automated unit and integration tests.
- Monitoring and alerting.
- Stronger production access controls.
- A deployment architecture with separate staging/production environments and an explicit availability strategy.

---

**Project:** FormFlow
**Project type:** Individual Cloud DevOps Capstone
**Cloud platform:** AWS
**Application version:** `0.1.2`
**Docker Hub:** `uwaky`
**Repository:** https://github.com/Godivadeffy001/formflow-project


## SSH Access Security and Future Automated Deployments

### Current SSH Security Configuration

The FormFlow EC2 instance uses SSH (TCP port 22) for remote administration and deployment operations.

For security, inbound SSH access has been restricted to the administrator's current public IP address using a `/32` CIDR rule instead of allowing connections from the entire internet (`0.0.0.0/0`).

HTTP traffic on port 80 remains publicly accessible so users can access the deployed FormFlow application.

### Impact on Future GitHub Actions Deployments

The current GitHub Actions deployment workflow connects to the EC2 instance over SSH using the configured GitHub Actions secrets.

GitHub-hosted runners execute from external infrastructure with changing public IP addresses. Because the EC2 security group now permits SSH connections only from the administrator's IP address, future GitHub-hosted deployment jobs may be unable to establish an SSH connection.

This restriction does not stop the application from running. Existing Docker containers continue operating independently of the GitHub Actions workflow.

### Required Arrangement for Future Automation

Before resuming automated deployments, a secure deployment access method must be established. Possible approaches include:

- **AWS Systems Manager Session Manager:** Use AWS-managed access to the EC2 instance without exposing inbound SSH.
- **Self-hosted GitHub Actions runner:** Run a controlled runner within the AWS environment so deployment traffic does not require public SSH access.
- **Secure VPN or private network:** Allow authorized deployment traffic through a controlled private network.

Opening SSH to `0.0.0.0/0` is not recommended as a permanent solution.

### Security Decision

The SSH restriction was intentionally applied to reduce unauthorized remote-access exposure. The trade-off is that future GitHub-hosted automated deployments require an additional secure access arrangement.

The currently deployed application remains operational, and the successful CI/CD deployment and rollback tests were completed before this SSH restriction was applied.

**Status:** Application running; SSH restricted; future GitHub-hosted automated deployment access requires secure configuration.