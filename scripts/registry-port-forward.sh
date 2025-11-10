#!/usr/bin/env bash
set -euo pipefail

# Port-forward Minikube in-cluster registry to localhost:5000
# Requires: minikube addons enable registry
NAMESPACE="kube-system"
SERVICE="registry"
LOCAL_PORT=5000
REMOTE_PORT=80

# kill previous pf on 5000
lsof -i :${LOCAL_PORT} -sTCP:LISTEN -t 2>/dev/null | xargs -r kill -9 || true

echo "Port-forwarding ${SERVICE}.${NAMESPACE} ${LOCAL_PORT}->${REMOTE_PORT} ..."
kubectl -n "${NAMESPACE}" port-forward service/${SERVICE} ${LOCAL_PORT}:${REMOTE_PORT}
