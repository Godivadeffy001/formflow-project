# FormFlow – Cloud-Native Form Builder

## 1. Project Overview

FormFlow is a web-based form builder and submission management application. It allows users to create forms, define different field types, collect responses, and retrieve submitted data.

This project demonstrates the deployment and operation of a containerized, multi-service application using Docker, Docker Compose, Microsoft Azure, Docker Hub, and GitHub Actions.

The project focuses on practical Cloud DevOps implementation, including:

- Application containerization.
- Container image management.
- Cloud virtual machine provisioning.
- Automated CI/CD pipelines.
- Remote application deployment.
- Health checks and service verification.
- Deployment rollback and recovery.
- Incident investigation and documentation.

## 2. Application Architecture

FormFlow uses a three-tier architecture consisting of a frontend, backend API, and PostgreSQL database.

### Frontend
- Built with React, TypeScript, Vite, and Tailwind CSS.
- Served through Nginx.
- Accessible through HTTP on port 80.
- Nginx forwards API requests to the backend.

### Backend
- Built with Node.js, TypeScript, and Express.
- Uses PostgreSQL for persistent data storage.
- Provides REST API endpoints for form creation, retrieval, deletion, and submissions.
- Exposes an application health endpoint on port 3000.

### Database
- Uses PostgreSQL 16 Alpine.
- Stores forms, form fields, submissions, and responses.
- Uses a Docker volume to preserve database data across container restarts and application deployments.

### Architecture Flow

Browser → Nginx Frontend → Backend API → PostgreSQL Database

## 3. Technology Stack

| Area | Technology |
|---|---|
| Frontend | React, TypeScript, Vite, Tailwind CSS |
| Backend | Node.js, TypeScript, Express |
| Database | PostgreSQL 16 |
| Web Server | Nginx |
| Containerization | Docker |
| Container Orchestration | Docker Compose |
| Image Registry | Docker Hub |
| Cloud Platform | Microsoft Azure |
| Virtual Machine | Ubuntu 24.04 |
| CI/CD | GitHub Actions |
| Version Control | Git and GitHub |
| Deployment | SSH and Bash |
| Monitoring | Docker health checks, application health endpoint and deployment logs |

## 4. Application Features

- Create forms with titles and descriptions.
- Add ordered form fields.
- Support short text, long text, number, select, radio, and checkbox fields.
- Mark form fields as required.
- Configure options for selection-based fields.
- Retrieve forms using their unique slugs.
- Submit responses to published forms.
- Validate submitted responses.
- Retrieve submissions associated with a form.
- Delete forms and their associated records.

## 5. Project Structure

```text
FormFlow/
├── .github/
│   └── workflows/
│       └── ci-cd.yml
├── backend/
│   ├── Dockerfile
│   └── src/
├── database/
│   └── init.sql
├── deploy/
│   └── deploy.sh
├── evidence/
├── frontend/
│   ├── Dockerfile
│   └── nginx.conf
├── infra/
│   └── provision-vm.sh
├── docker-compose.yml
├── .env.example
├── .gitignore
├── README.md
└── VERSION
```

## 6. Local Development

### Prerequisites

Install the following tools before running the application locally:

- Node.js and npm.
- PostgreSQL 13 or later.
- Git.
- Docker and Docker Compose (for containerized execution).

### Clone the Repository

```bash
git clone https://github.com/Utypixels/FormFlow-Individual.git
cd FormFlow
```

### Install Dependencies

```bash
npm install
```

Install the application dependencies using the scripts and package configuration provided in the repository.

### Database Setup

Create a PostgreSQL database and configure the database connection using the `DATABASE_URL` environment variable.

Initialize the database schema:

```bash
psql "$DATABASE_URL" -f database/init.sql
```

### Run the Application

Start the backend development server:

```bash
npm run dev
```

Start the frontend development server using the frontend development configuration.

Default development ports:

| Service | Port |
|---|---:|
| Frontend | 5173 |
| Backend API | 4000 |

### Available Project Scripts

| Command | Purpose |
|---|---|
| `npm run dev` | Start the development environment |
| `npm run install:all` | Install dependencies across the project |
| `npm run build` | Build the application |
| `npm run typecheck` | Run TypeScript type checking |

## 7. REST API Documentation

The FormFlow backend exposes REST API endpoints for managing forms and submissions.

Base URL (local development):

```text
http://localhost:4000/api
```

### API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/health` | Check application and database health |
| GET | `/api/forms` | Retrieve all forms |
| POST | `/api/forms` | Create a new form |
| GET | `/api/forms/:slug` | Retrieve a form using its slug |
| DELETE | `/api/forms/:id` | Delete a form |
| POST | `/api/forms/:slug/submissions` | Submit responses to a form |
| GET | `/api/forms/:id/submissions` | Retrieve submissions for a form |

### Create a Form

**Request:**

```http
POST /api/forms
Content-Type: application/json
```

Example request body:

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

### Submit a Form

**Request:**

```http
POST /api/forms/:slug/submissions
Content-Type: application/json
```

Example request body:

```json
{
  "answers": {
    "field_id": "John Doe"
  }
}
```

The `answers` object contains field IDs and their corresponding submitted values. Values may be text, numbers, or arrays, depending on the field type.

### Retrieve Submissions

**Request:**

```http
GET /api/forms/:id/submissions
```

The response contains the form information, its fields, and its submissions. Answers are associated with their respective field IDs.

### Validation

The backend validates submitted responses before storing them.

Invalid submissions return HTTP `422` with a `details` object identifying validation errors by field ID.

### Supported Field Types

- `short_text`
- `long_text`
- `number`
- `select`
- `radio`
- `checkbox`

## 8. Environment Configuration

FormFlow uses environment variables to configure the application and its deployment.

The `.env.example` file provides a template for the required deployment variables.

| Variable | Description |
|---|---|
| `DOCKERHUB_USER` | Docker Hub username used for application images |
| `DB_PASSWORD` | PostgreSQL database password |
| `APP_VERSION` | Application release version |
| `GIT_SHA` | Git commit identifier associated with the deployment |

### Backend Configuration

The backend supports the following environment variables:

| Variable | Description |
|---|---|
| `PORT` | Backend listening port (default: 4000) |
| `DATABASE_URL` | PostgreSQL connection string |
| `APP_VERSION` | Application version |
| `GIT_SHA` | Git commit identifier |
| `CORS_ORIGIN` | Comma-separated list of permitted frontend origins |

### Frontend Configuration

| Variable | Description |
|---|---|
| `VITE_API_URL` | Backend API URL (default: `/api`) |
| `VITE_APP_VERSION` | Frontend application version |

**Security note:** Never commit the actual `.env` file, database passwords, access tokens, or private SSH keys to GitHub. Use GitHub repository secrets for CI/CD credentials.

## 9. Docker Containerization

FormFlow is containerized using Docker to provide consistent application environments.

The application uses separate Docker images for the frontend and backend.

### Docker Images

- Frontend image: `formflow-frontend`
- Backend image: `formflow-backend`

Both images are tagged using the application version and commit information during the CI/CD build process.

### Docker Compose

Docker Compose manages the three application services:

| Service | Responsibility |
|---|---|
| `frontend` | Serves the React application through Nginx |
| `backend` | Handles API requests and application logic |
| `database` | Stores application data using PostgreSQL |

### Persistent Storage

The PostgreSQL service uses a named Docker volume called `postgres_data`.

This allows database records to remain available when application containers are recreated or restarted.

### Container Health Checks

Docker Compose defines health checks for the database, backend, and frontend.

The backend health check verifies application availability and database connectivity. The frontend and database also have their own service health checks.

## 10. Azure Cloud Infrastructure

FormFlow is deployed on a Microsoft Azure Virtual Machine running Ubuntu 24.04.

The VM hosts the Docker Compose application and runs the frontend, backend, and PostgreSQL containers.

### Infrastructure Provisioning

The project includes an infrastructure provisioning script:

```text
infra/provision-vm.sh
```

The script uses the Azure CLI to automate the creation of the required virtual machine infrastructure.

The provisioning process includes:

- Azure resource group creation.
- Virtual machine deployment.
- Ubuntu 24.04 operating system.
- SSH key-based access.
- Network Security Group configuration.
- HTTP access through port 80.

### Application Deployment Environment

The production application runs on the Azure VM using Docker Compose.

| Component | Configuration |
|---|---|
| Cloud provider | Microsoft Azure |
| Operating system | Ubuntu 24.04 |
| Container runtime | Docker |
| Orchestration | Docker Compose |
| Public application port | 80 |
| Backend container port | 3000 |
| Database | PostgreSQL 16 |

## 11. Continuous Integration and Continuous Deployment

FormFlow uses GitHub Actions to automate application image building and deployment.

The workflow is located at:

```text
.github/workflows/ci-cd.yml
```

### Pipeline Trigger

The workflow runs when:

- Code is pushed to the `main` branch.
- A workflow is manually started using `workflow_dispatch`.

### CI/CD Pipeline Stages

**1. Build**

- Checks out the repository.
- Reads the application version.
- Generates a version and commit-based image tag.
- Configures Docker Buildx.
- Authenticates with Docker Hub.
- Builds and pushes the frontend and backend images.

**2. Deploy**

- Connects to the Azure VM through SSH.
- Transfers the Docker Compose configuration, deployment script, and database initialization file.
- Executes the deployment script.
- Pulls the required application images.
- Starts or updates the application containers.

**3. Verify**

- Waits for the deployment to initialize.
- Sends HTTP requests to the public application endpoint.
- Checks whether the application becomes accessible.

### GitHub Actions Secrets

The workflow uses repository secrets to protect deployment credentials.

| Secret | Purpose |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub authentication |
| `DOCKERHUB_TOKEN` | Docker Hub access token |
| `VM_SSH_KEY` | SSH private key for deployment |
| `VM_HOST` | Azure VM public IP or hostname |
| `VM_USER` | Azure VM username |

Credentials are supplied through GitHub Actions secrets rather than hardcoded in the workflow.

## 12. Deployment and Application Health Verification

FormFlow uses an automated deployment script located at:

```text
deploy/deploy.sh
```

The script manages application updates on the Azure virtual machine.

### Deployment Process

The deployment process includes:

1. Loading the deployment environment variables.
2. Identifying the previously running application version.
3. Pulling the required Docker images.
4. Starting or updating application services.
5. Waiting for the application health checks.
6. Confirming that the backend and database are operational.
7. Reporting the deployment result.

### Application Health Endpoint

The backend exposes:

```http
GET /api/health
```

The health endpoint provides information about:

- Application status.
- Database connectivity.
- Application version.
- Git commit identifier.

A successful health response confirms that the backend is operational and connected to PostgreSQL.

### Public Application Verification

The frontend is accessible through the Azure VM's public IP address over HTTP port 80.

The GitHub Actions workflow also performs an external HTTP verification after deployment.

## 13. Deployment Rollback and Recovery

FormFlow includes an automated rollback mechanism to recover from unsuccessful deployments.

The rollback logic is implemented in:

```text
deploy/deploy.sh
```

### Rollback Process

If a deployment fails during image retrieval, service startup, or health verification, the script attempts to restore the previously running application version.

The recovery process includes:

1. Identifying the previous application image tag and commit.
2. Restoring the previous application version.
3. Restarting the application services.
4. Running the health verification process again.
5. Reporting whether recovery was successful.

### Database Persistence During Rollback

The PostgreSQL database uses the persistent Docker volume `postgres_data`.

Application container replacement does not automatically delete this volume.

This helps preserve application data during deployment updates and rollback operations.

**Important:** Application rollback does not automatically reverse database schema changes. Database migrations and backups must be managed separately.

## 14. Incident Management and Troubleshooting

Incident management was included as part of the FormFlow Cloud DevOps implementation.

The project involved investigating application failures, identifying their causes, restoring service, and documenting the recovery process.

### Database Authentication Incident

A database authentication failure was investigated during the project.

The incident involved:

- Identifying the database connection failure.
- Inspecting container status and application logs.
- Investigating the database authentication configuration.
- Correcting the configuration.
- Restarting the affected services.
- Verifying database connectivity and application health after recovery.

Evidence of the incident investigation and recovery is available in the `evidence/` directory.

### Deployment Failure Testing

The deployment workflow supports controlled failure simulation through its manual workflow input.

This was used to demonstrate:

- Failed deployment detection.
- Health-gate verification.
- Automatic rollback.
- Recovery of the previously running application version.

## 15. Security Considerations

The project applies several basic infrastructure and application security practices.

- SSH key-based authentication for VM access.
- GitHub Actions secrets for deployment credentials.
- Environment variables for sensitive configuration.
- `.gitignore` protection for local environment files.
- Database access through internal Docker networking.
- Restricted inbound network access through Azure Network Security Group rules.
- Parameterized SQL queries in backend database operations.
- Separate frontend, backend, and database services.

### Current Deployment Security Limitation

The public frontend is currently served over HTTP on port 80.

HTTPS/TLS configuration has not been implemented as part of the current deployment.

For a production deployment, HTTPS, stronger access controls, secure secret rotation, and regular database backups should be implemented.

## 16. Project Evidence

The `evidence/` directory contains screenshots documenting the implementation, testing, deployment, and recovery activities completed during the FormFlow project.

The evidence is organized around the major project milestones.

### Application Development and Containerization

- Application API endpoint verification.
- Frontend application accessibility.
- Backend and frontend Dockerfiles.
- Docker image builds and image inspection.
- Application version and commit verification.

### Cloud Infrastructure and Deployment

- Azure virtual machine provisioning.
- VM Docker and environment configuration.
- GitHub Actions secrets configuration.
- Successful CI/CD execution.
- Public application accessibility.
- External network security configuration.

### CI/CD, Rollback and Incident Recovery

- Automatic GitHub Actions execution.
- Failed deployment workflow.
- Health-gate rollback verification.
- Previous application version restoration.
- Database data preservation during rollback.
- Database authentication incident investigation.
- Database recovery verification.

The screenshots serve as supporting evidence of the practical implementation and testing activities.

## 17. Project Outcome

The FormFlow project demonstrates the implementation of an end-to-end Cloud DevOps workflow for a containerized web application.

The completed implementation covers:

- Application development and API functionality.
- Docker image creation and containerization.
- Multi-service orchestration with Docker Compose.
- PostgreSQL persistent storage.
- Azure virtual machine provisioning.
- Docker Hub image publishing.
- GitHub Actions CI/CD automation.
- SSH-based remote deployment.
- Application and database health verification.
- Automated deployment rollback.
- Incident investigation and recovery documentation.

The deployed application uses version **0.1.2** as recorded in the project `VERSION` file.

## 18. Future Improvements

Potential improvements to the project include:

- HTTPS/TLS configuration with a domain name.
- Automated database backups and restoration testing.
- Centralized application logging.
- Infrastructure provisioning through Terraform.
- More comprehensive automated application tests.
- Monitoring and alerting integration.
- Improved production access controls.

---

**Project:** FormFlow
**Project Type:** Individual Cloud DevOps Project
**Application Version:** 0.1.2
**Repository:** https://github.com/Utypixels/FormFlow-Individual