
# Automated Application Deployment Platform

A containerized Python application with an automated CI pipeline, Docker-based deployment, health checks, and Bash deployment automation.

## Project Overview

This project demonstrates a basic DevOps delivery workflow, from application testing to container image creation and local deployment.

The objective is to automate repeatable application delivery while incorporating testing, containerization, deployment verification, and failure handling.

## Architecture

```mermaid
flowchart TD
    A[Developer] --> B[Git Push]
    B --> C[GitHub Repository]
    C --> D[GitHub Actions]
    D --> E[Install Dependencies]
    E --> F[Run Pytest]
    F --> G[Build Docker Image]
    G --> H[Verify Docker Image]
    
    I[Local Deployment] --> J[Bash Deployment Script]
    J --> K[Docker Compose]
    K --> L[Docker Container]
    L --> M[Application Health Check]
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

### 5. Deploy using Docker Compose

```bash
sudo docker compose up -d --build
```

### 6. Verify deployment

```bash
sudo docker compose ps

curl http://localhost:5000/

curl http://localhost:5000/health
```

### 7. Run the deployment automation script

```bash
bash scripts/deploy.sh
```

The script builds the image, starts the application, waits for the Docker health check, and reports deployment status. If deployment fails, it displays recent logs and container status.

## Continuous Integration Pipeline

The GitHub Actions workflow is triggered by:

- Pushes to the `main` branch.
- Pull requests targeting the `main` branch.

The pipeline performs the following operations:

1. Checks out the repository.
2. Sets up Python 3.14.
3. Installs development dependencies.
4. Executes automated tests.
5. Sets up Docker Buildx.
6. Builds the Docker image.
7. Verifies that the image exists in the runner's local Docker image store.

The pipeline validates the application and Docker image. It does not automatically deploy to a remote server.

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

- Deployment is local, not to a public cloud or remote server.
- GitHub Actions builds and verifies the Docker image but does not publish it to a container registry.
- Deployment is initiated separately on the local machine.

## Future Improvements

- Container image publishing to a registry.
- Automated deployment to a controlled environment.
- Deployment rollback.
- Infrastructure automation.
- Monitoring and centralized logging.
- Security and vulnerability scanning.

## Author

Built as a hands-on DevOps engineering portfolio project.
