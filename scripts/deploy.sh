#!/usr/bin/env bash
set -euo pipefail

NAMESPACE=${1:-staging}
IMAGE_REPO=${2:-localhost:5000/myapp/app}
IMAGE_TAG=${3:-latest}

helm upgrade --install myapp kubernetes/helm-chart   -n ${NAMESPACE} --create-namespace   --set image.repository=${IMAGE_REPO}   --set image.tag=${IMAGE_TAG}
