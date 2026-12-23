
# Automated Application Deployment Platform

A containerized Python application with automated testing, Docker image builds, GitHub Container Registry (GHCR) publishing, health-verified deployment, and Bash-based rollback automation.

## Prerequisites

- Linux environment or WSL2 with Docker and Docker Compose installed.
- Git installed.
- Access to the GitHub repository.
- The GHCR package must be public for unauthenticated image pulls. If it is private, authenticate with `docker login ghcr.io` before deployment.

## Project Overview

This project demonstrates a basic DevOps delivery workflow, from application testing to container image creation and local deployment.

The objective is to automate repeatable application delivery while incorporating testing, containerization, deployment verification, and failure handling.

## Architecture

```mermaid
flowchart TD
    A[Developer] --> B[Push to GitHub]
    B --> C[GitHub Actions]
    C --> D[Install Dependencies]
    D --> E[Run Pytest]
    E --> F[Build Docker Image]
    F --> G[Verify Docker Image]
    G --> H{Push to main?}
    H -->|Yes| I[Publish Image to GHCR]
    H -->|No| J[CI Complete]
    I --> K[Tag Image with Commit SHA]
    K --> L[Select Image Tag in .env]
    L --> M[Run Bash Deployment Script]
    M --> N[Pull Image from GHCR]
    N --> O[Docker Compose]
    O --> P[Run Container]
    P --> Q[Health Check]
    Q -->|Success| R[Deployment Complete]
    Q -->|Failure| S[Attempt Rollback]
    S --> T[Verify Previous Version]
```

**Note:** CI validation runs on GitHub-hosted runners. Local deployment is performed separately using Docker Compose on the development machine.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Application development |
| Flask | Web application framework |
| Pytest | Automated testing |
| Git | Version control |
| GitHub | Source code hosting |
| GitHub Actions | Continuous Integration |
| GitHub Container Registry | Docker image storage and distribution |
| Docker | Application containerization |
| Docker Compose | Container lifecycle management |
| Bash | Deployment automation |
| Gunicorn | Production WSGI server |

## Project Structure

```text
devops-deployment-platform/
├── .github/
│   └── workflows/
│       └── ci.yml
├── app/
│   ├── __init__.py
│   ├── config.py
│   └── main.py
├── scripts/
│   └── deploy.sh
├── tests/
│   ├── test_app.py
│   └── test_config.py
├── .dockerignore
├── .gitignore
├── Dockerfile
├── compose.yaml
├── requirements.txt
├── requirements-dev.txt
└── README.md
```

## Application Endpoints

| Endpoint | Method | Description |
|---|---|---|
| `/` | GET | Returns application information |
| `/health` | GET | Returns application health status |

## Getting Started

### Prerequisites

- Linux or WSL2 with Ubuntu
- Python 3.14
- Git
- Docker Engine
- Docker Compose

### 1. Clone the repository

```bash
git clone https://github.com/VelixoatShopify/devops-deployment-platform.git

cd devops-deployment-platform
```

### 2. Create a Python virtual environment

```bash
python3 -m venv .venv

source .venv/bin/activate
```

### 3. Install development dependencies

```bash
python -m pip install -r requirements-dev.txt
```

### 4. Run automated tests

```bash
python -m pytest -v
```

### 5. Configure the image version

Create a `.env` file in the project root and set `IMAGE_TAG` to a published commit SHA tag from the GitHub Container Registry package.

```bash
nano .env
```

Add the following line, replacing the placeholder with the actual published image tag:

```text
IMAGE_TAG=<published-commit-sha>
```

Deploy the selected image:

```bash
bash scripts/deploy.sh
```

### 6. Verify deployment

```bash
sudo docker compose ps

curl http://localhost:5000/

curl http://localhost:5000/health
```

The script pulls the selected image from GHCR, starts the application using Docker Compose, waits for the container health check, and verifies the HTTP health endpoint. If deployment fails, it collects diagnostic logs and attempts to restore the previously deployed image. The rollback is also health-checked.

## Continuous Integration Pipeline

The GitHub Actions workflow is triggered by:

- Pushes to the `main` branch.
- Pull requests targeting the `main` branch.

The workflow contains two jobs:

**Job 1: Test and Build Docker Image**

1. Checks out the repository.
2. Sets up Python 3.14.
3. Installs development dependencies.
4. Executes automated tests.
5. Builds the Docker image using Docker Buildx.
6. Verifies the built image.

**Job 2: Publish Docker Image to GHCR**

This job runs only after the first job succeeds and only for pushes to `main`.

1. Checks out the repository.
2. Authenticates to GitHub Container Registry using the GitHub Actions `GITHUB_TOKEN`.
3. Builds and publishes the Docker image to GHCR.
4. Tags the image with the full Git commit SHA.
5. Pulls the published image and verifies it.

The workflow automates testing, image building, and registry publishing. Deployment to the local WSL environment is initiated manually using the deployment script; no remote server deployment is configured.

## Container Security and Reliability

The Docker configuration includes:

- A dedicated non-root application user.
- Gunicorn as the application server.
- A Docker health check using the application's `/health` endpoint.
- A slim Python base image.
- `.dockerignore` to exclude unnecessary files and development artefacts.

## Testing

The test suite currently covers:

- Application configuration validation.
- Home endpoint response.
- Health endpoint response.
- Invalid endpoint handling.

**Latest local test result:** 6 tests passed.

## Current Limitations

- Deployment to a remote server is not configured; the deployment script currently targets the local Docker environment.
- Deployment is initiated separately on the local machine.

## Future Improvements

- Automated deployment to a controlled environment.
- Infrastructure automation.
- Monitoring and centralized logging.
- Security and vulnerability scanning.

## Author

Built as a hands-on DevOps engineering portfolio project.
