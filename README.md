# DevOps Labs

Practice projects I built while learning DevOps. They are lab exercises, not production systems: each one takes a common real-world task (CI, infrastructure as code, monitoring) and shows a small, working version of it.

## The problem and the solution

**Problem:** reading about DevOps tools does not show how they fit together.

**Solution:** three small projects that cover the main steps from code to a running, monitored service. Each folder has its own README with the architecture, setup, full commands and troubleshooting.

## Projects

| Project | What it covers | Tools |
| --- | --- | --- |
| [01-flask-cicd-docker](01-flask-cicd-docker) | A tested Flask API, a Docker image and a CI pipeline that runs tests and builds the image on every change | Docker, GitHub Actions, pytest |
| [02-terraform-aws-web](02-terraform-aws-web) | A web server on AWS created and destroyed with code | Terraform, AWS EC2 |
| [03-k8s-monitoring](03-k8s-monitoring) | The app on Kubernetes with health probes, plus Prometheus and Grafana | Kubernetes, Helm, Prometheus, Grafana |

## How the projects fit together

```mermaid
flowchart LR
    A[01 Flask app + CI] -->|image flask-lab| C[03 Kubernetes + monitoring]
    B[02 Terraform AWS server] -.separate lab.- C
```

## Prerequisites

Git, Docker, and per project: Python 3 (01), Terraform and an AWS account (02), `kubectl`, Helm and Minikube (03). Each project README lists exactly what it needs.

## Quick start

```bash
git clone https://github.com/Nashat-Ahmed/devops-labs.git
cd devops-labs/01-flask-cicd-docker
docker compose up --build -d
curl http://localhost:5000/health
```

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `docker: command not found` or permission errors | Install Docker, then add your user to the `docker` group and log in again |
| A project does not start | Open that project's README and follow its Troubleshooting table |
| Cloud resources keep costing money | Run `terraform destroy` in `02-terraform-aws-web` when you finish |

## Status and honesty notes

- These are learning projects. They are not claims of production experience.
- The Terraform and Kubernetes files follow the official documentation and should be checked with `terraform validate` / `terraform plan` and `kubectl apply --dry-run=client` in your own environment before you rely on them.
- Screenshots are added only from real runs.

## Screenshots

> Add real screenshots from your own runs in each project folder.
