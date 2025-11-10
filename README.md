# DevOps Home Challenge – Local (Docker Desktop + Minikube)

This repository implements the local path of the exercise:
- **Terraform** to configure namespaces and install **NGINX Ingress** via Helm
- **Jenkins** (Docker) with a **declarative pipeline**
- **Container image** build & push to a **local/in-cluster registry**
- **Kubernetes deployment** via **Helm** (also provides raw YAML manifests)

## Quick Start

> Prereqs (Windows/macOS/Linux):
- Docker Desktop (enable Kubernetes if you prefer Docker Desktop K8s)
- Or **Minikube** (recommended): `minikube start --driver=docker`
- kubectl, helm, terraform
- tfsec, trivy
- git

### 0) Start/prepare your cluster

Option A – **Minikube**:
```bash
minikube start --driver=docker --cpus=2 --memory=4g
minikube addons enable ingress
minikube addons enable registry
# optional aliases for in-cluster registry
minikube addons enable registry-aliases
```

Option B – **Docker Desktop K8s** (no minikube):
- Enable Kubernetes in Docker Desktop settings.
- Keep the rest of steps the same. (Ingress uses nginx ingress controller via Terraform Helm release.)

### 1) Terraform (install namespaces + nginx-ingress)

```bash
cd terraform/environments/local
terraform init
terraform apply -auto-approve
```

This will:
- Create `staging` and `production` namespaces
- Install **ingress-nginx** via Helm
- Create a ServiceAccount + RBAC for Jenkins (optional, used by `kubeconfig` in Jenkins)

### 2) Jenkins (Docker) – local run

```bash
docker network create jenkins_net || true

docker run -d --name jenkins   --restart unless-stopped   -p 8080:8080 -p 50000:50000   -v jenkins_home:/var/jenkins_home   -v /var/run/docker.sock:/var/run/docker.sock   --network jenkins_net   jenkins/jenkins:lts
```

- Open http://localhost:8080, follow the wizard.
- Install suggested plugins, then **Manage Jenkins → Plugins → Advanced → Upload** the `jenkins/plugins.txt` if you want bulk installs (or install them individually).

Add credentials in Jenkins:
- **Kind: Username with password** or **Secret text** for registry (if needed).
- **Kubeconfig** secret file (optional). For local dev you can volume mount the kubeconfig or use the host `$HOME/.kube/config` path via Docker bind mount.

### 3) Registry wiring (local/in-cluster)

We’ll push to a **local port-forward** for Minikube’s in-cluster registry at `localhost:5000`.

Run (in a separate terminal):
```bash
./scripts/registry-port-forward.sh
```

Now pushes to `localhost:5000/...` go to the cluster registry.

> If you prefer **build inside Minikube Docker** (no push), run:
> ```bash
> eval $(minikube docker-env)
> docker build -t app:dev .
> ```

### 4) Run the Pipeline

- In Jenkins, create a Pipeline from SCM pointing to this repo path.
- The **Jenkinsfile** expects you have **tfsec**, **trivy**, **helm** and **kubectl** available in the Jenkins container (or use tools container). The pipeline uses Docker on the host via `/var/run/docker.sock`.
- Trigger a build. It will:
  - Scan Terraform (`tfsec`)
  - Build & tag image
  - Push to local registry (localhost:5000)
  - Scan image (`trivy`)
  - Deploy to **staging** via **Helm**
  - Wait for **manual approval** then deploy to **production**
  - You can run a **rollback** build with parameter `ROLLBACK_REVISION`

### 5) Access the app

Helm values expose Ingress host: **app.localtest.me** (resolves to 127.0.0.1)
```bash
# On Docker Desktop K8s: Ingress is available automatically once controller installed
# On Minikube, ensure: minikube addons enable ingress
curl -I http://app.localtest.me/
```

If you prefer a NodePort instead of Ingress, switch `values.yaml` and redeploy.

---

## Project Structure

```
devops-challenge-local/
├─ README.md
├─ terraform/
│  ├─ modules/
│  │  └─ k8s-base/
│  │      ├─ main.tf
│  │      ├─ variables.tf
│  │      └─ outputs.tf
│  └─ environments/
│     └─ local/
│        ├─ main.tf
│        ├─ variables.tf
│        ├─ outputs.tf
│        └─ versions.tf
├─ jenkins/
│  ├─ Jenkinsfile
│  └─ plugins.txt
├─ kubernetes/
│  ├─ manifests/
│  │  ├─ staging/
│  │  │  ├─ deployment.yaml
│  │  │  └─ service.yaml
│  │  └─ production/
│  │     ├─ deployment.yaml
│  │     └─ service.yaml
│  └─ helm-chart/
│     ├─ Chart.yaml
│     ├─ values.yaml
│     └─ templates/
│        ├─ deployment.yaml
│        ├─ service.yaml
│        └─ ingress.yaml
├─ application/
│  ├─ src/index.js
│  ├─ package.json
│  └─ Dockerfile
└─ scripts/
   ├─ registry-port-forward.sh
   ├─ deploy.sh
   └─ cleanup.sh
```

## Evidence to collect
- Jenkins build screenshots
- `tfsec` and `trivy` reports (pipeline archives them)
- `kubectl get pods -A`, `helm list -A`, and app URL screenshots

## Rollback
- `helm rollback myapp <revision> -n production` (or via Jenkins parameter)
