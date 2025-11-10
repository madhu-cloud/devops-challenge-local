#!/usr/bin/env bash
set -euo pipefail
helm uninstall myapp -n staging || true
helm uninstall myapp -n production || true
kubectl delete ns staging production --ignore-not-found
