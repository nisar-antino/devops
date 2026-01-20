# Secure-CRUD Project

A Multi-Container CRUD System with Python Flask, PostgreSQL, and Nginx.

## Structure
- `src/`: Application source code (Flask)
- `nginx/`: Nginx configuration
- `docker-compose.yml`: Service orchestration
- `Dockerfile`: App container definition
- `deploy.sh`: Automation script

## Requirements
- Docker
- Docker Compose

## Setup & Deployment

1. **Clone the repository**
2. **Run the deployment script**:
   ```bash
   ./deploy.sh
   ```
   This script will:
   - Clean up existing containers/volumes.
   - Build the Docker image.
   - Start the services (Proxy, App, DB).
   - Wait for the application to be ready.

3. **Access the Application**:
   - Web: http://localhost
   - API: http://localhost/tasks

## API Endpoints

- `GET /tasks`: List all tasks
- `POST /tasks`: Create a new task (JSON: `{"title": "..."}`)
- `PUT /tasks/<id>`: Update a task
- `DELETE /tasks/<id>`: Delete a task

## Environment Variables
Defined in `.env`:
- `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`
- `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASS`

## Docker Hub
[Link to Docker Hub Repository](https://hub.docker.com/) (To be updated after CI/CD push)
