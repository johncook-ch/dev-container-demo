# Traefik (no Helm)

This directory installs a basic Traefik ingress controller on Docker Desktop Kubernetes using raw manifests.

## What gets installed

- `traefik` namespace
- Service account + RBAC
- Single-replica Traefik deployment
- LoadBalancer service (Docker Desktop exposes these on localhost):
  - HTTP ingress traffic: `80`
  - Traefik dashboard/API: `8080`
- `IngressClass` named `traefik`
- Optional `whoami` demo app and ingress

## Install

```bash
kubectl apply -f k8s/traefik/00-namespace.yaml
kubectl apply -f k8s/traefik/01-rbac.yaml
kubectl apply -f k8s/traefik/02-deployment.yaml
kubectl apply -f k8s/traefik/03-service.yaml
kubectl apply -f k8s/traefik/04-ingressclass.yaml
```

## Verify

```bash
kubectl get pods -n traefik
kubectl get svc -n traefik
kubectl get ingressclass traefik
```

You should see Traefik running and the `traefik` service with `TYPE` = `LoadBalancer`.

## Optional demo workload

```bash
kubectl apply -f k8s/traefik/05-whoami-demo.yaml
```

Add this hosts entry:

```text
127.0.0.1 whoami.local
```

Then test from the command line:
```bash
curl --noproxy '*' -I http://whoami.local/
```

Or from a browser
```bash
open http://whoami.local/
```

Open dashboard (if reachable from your local cluster networking):

- http://127.0.0.1:8080/dashboard/

## Remove

```bash
kubectl delete -f k8s/traefik/05-whoami-demo.yaml --ignore-not-found
kubectl delete -f k8s/traefik/04-ingressclass.yaml
kubectl delete -f k8s/traefik/03-service.yaml
kubectl delete -f k8s/traefik/02-deployment.yaml
kubectl delete -f k8s/traefik/01-rbac.yaml
kubectl delete -f k8s/traefik/00-namespace.yaml
```

