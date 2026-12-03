# 03 - Kubernetes app with Prometheus and Grafana monitoring

Run the Flask app from project 01 on Kubernetes with two replicas and health probes, then install Prometheus and Grafana with Helm to watch the cluster.

## The problem and the solution

**Problem:** an app running on Kubernetes can fail silently. Without health probes, bad pods keep receiving traffic, and without monitoring nobody sees CPU, memory or restarts.

**Solution:** readiness and liveness probes keep traffic away from unhealthy pods and restart stuck ones, and the `kube-prometheus-stack` Helm chart adds Prometheus and Grafana dashboards for the cluster.

## Tech stack

Kubernetes (Minikube or kind), `kubectl`, Helm, Prometheus, Grafana, Docker.

## Architecture

```mermaid
flowchart LR
    U[User] -->|port-forward| SVC[Service flask-lab, port 80]
    SVC --> P1[Pod flask-lab 1]
    SVC --> P2[Pod flask-lab 2]
    subgraph monitoring namespace
      PR[Prometheus] -->|scrapes node and pod metrics| K[Kubernetes]
      G[Grafana] -->|queries| PR
    end
    A[Admin browser] -->|port-forward 3000| G
```

## Files

| File | Purpose |
| --- | --- |
| `deployment.yaml` | Deployment with 2 replicas, readiness and liveness probes on `/health`, resource requests and limits |
| `service.yaml` | ClusterIP Service on port 80 to container port 5000 |

The image `flask-lab:local` is built from project `01-flask-cicd-docker`.

## Installation

Prerequisites: Docker, `kubectl`, Helm 3, and a local cluster such as Minikube.

```bash
git clone https://github.com/Nashat-Ahmed/devops-labs.git
cd devops-labs
minikube start
```

## Commands

Build the image into the cluster and deploy the app:

```bash
docker build -t flask-lab:local 01-flask-cicd-docker
minikube image load flask-lab:local        # for kind: kind load docker-image flask-lab:local
cd 03-k8s-monitoring
kubectl apply -f deployment.yaml -f service.yaml
kubectl get pods,svc
kubectl port-forward svc/flask-lab 8080:80 # then: curl http://localhost:8080/health
```

Install monitoring:

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace
kubectl get pods -n monitoring
```

Open Grafana:

```bash
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
# open http://localhost:3000, user: admin
kubectl get secret -n monitoring monitoring-grafana \
  -o jsonpath="{.data.admin-password}" | base64 -d; echo
```

Clean up:

```bash
helm uninstall monitoring -n monitoring
kubectl delete -f deployment.yaml -f service.yaml
```

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| Pods in `ErrImageNeverPull` or `ImagePullBackOff` | The local image is not inside the cluster | Run `minikube image load flask-lab:local` (or `kind load docker-image`) |
| Pods `Running` but `0/1 Ready` | The readiness probe fails | `kubectl describe pod <pod>` and `kubectl logs <pod>`, check that `/health` answers on port 5000 |
| Pods restart again and again | The liveness probe fails or the container is crashing | `kubectl logs <pod> --previous` |
| Pods stay `Pending` | Not enough CPU or memory in the cluster | Start Minikube with more resources: `minikube start --cpus 4 --memory 6g` |
| `helm install` times out | Slow image pulls on first install | Wait and run `kubectl get pods -n monitoring`, or rerun with `--timeout 10m` |
| Grafana login fails | Wrong password | Read it again from the secret with the command above |
| `port-forward` drops | The pod restarted | Run the command again |

## Screenshots

> Add real screenshots here. Suggested: `kubectl get pods,svc`, the Grafana cluster dashboard, and the `/health` response.
>
> **Placeholder:** `kubectl get pods` output
>
> **Placeholder:** Grafana dashboard
