# 01 - Flask app with Docker and a GitHub Actions CI pipeline

A small Flask API with tests, a production-style Dockerfile and a GitHub Actions workflow that runs the tests and builds the image on every push and pull request.

## The problem and the solution

**Problem:** code that works on one laptop breaks on another, and nobody notices a broken change until after it is merged.

**Solution:** the app runs the same everywhere inside a container, and the CI pipeline runs the tests and a Docker build on every change, so a failing change is visible before merge.

## Tech stack

Python 3.12, Flask, Gunicorn, pytest, Docker, Docker Compose, GitHub Actions.

## Architecture

```mermaid
flowchart LR
    Dev[Developer] -->|git push or pull request| GH[GitHub]
    GH --> CI[GitHub Actions: Flask CI]
    CI --> T[1. pytest]
    T --> B[2. docker build]
    B --> R{Pass?}
    R -->|yes| M[Safe to merge]
    R -->|no| F[Fix and push again]
    subgraph Runtime
      C[Container: gunicorn on port 5000] --> H[/health and / endpoints/]
    end
```

## Files

| File | Purpose |
| --- | --- |
| `app.py` | Flask app with `/` and `/health` |
| `test_app.py` | pytest tests for both endpoints |
| `requirements.txt` | Pinned dependencies |
| `Dockerfile` | Slim Python image, non-root user, healthcheck, Gunicorn |
| `docker-compose.yml` | Runs the container on port 5000 |
| `../.github/workflows/flask-ci.yml` | CI workflow (lives at the repo root, as GitHub requires) |

## Installation

Prerequisites: Git, Python 3.10 or later, Docker with Docker Compose.

```bash
git clone https://github.com/Nashat-Ahmed/devops-labs.git
cd devops-labs/01-flask-cicd-docker
```

## Commands

Run locally without Docker:

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python app.py                  # http://localhost:5000
pytest -q                      # run the tests
```

Run with Docker:

```bash
docker build -t flask-lab .
docker run -d --name flask-lab -p 5000:5000 flask-lab
curl http://localhost:5000/health      # {"status":"ok"}
docker logs flask-lab
docker stop flask-lab && docker rm flask-lab
```

Run with Docker Compose:

```bash
docker compose up --build -d
docker compose ps
docker compose down
```

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `port is already allocated` on 5000 | Another process uses the port | Stop it, or change the host port: `-p 5001:5000` |
| `ModuleNotFoundError: No module named 'flask'` | Dependencies not installed in the active environment | Activate the venv and run `pip install -r requirements.txt` |
| Container exits immediately | App error at startup | `docker logs flask-lab` and read the traceback |
| Container shows `unhealthy` | The app is not answering on `/health` | `docker inspect --format '{{json .State.Health}}' flask-lab`, then check the logs |
| CI fails on `pytest` | A test or an import is broken | Run `pytest -q` locally and fix the failure |
| CI does not start | The workflow only runs for changes in this folder or the workflow file | Check the `paths:` filter in `flask-ci.yml` |
| `permission denied` running `docker` | Your user is not in the `docker` group | `sudo usermod -aG docker $USER`, then log out and in |

## Screenshots

> Add real screenshots here. Suggested: `curl` output from `/health`, the green workflow run in the Actions tab, and `docker compose ps`.
>
> **Placeholder:** GitHub Actions run
>
> **Placeholder:** `curl` and `docker compose ps` output
