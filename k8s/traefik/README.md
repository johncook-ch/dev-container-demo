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
- Optional `demo-service` demo Spring Boot app and ingress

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

## Traefik Dashboard
Traefik Dashboard is enabled by default and exposed on port `8080` of the `traefik` service. 

You can access it via:

- http://127.0.0.1:8080/dashboard/


## Optional whoami workload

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
## Optional demo Spring Boot workload
```bash
kubectl apply -f k8s/traefik/06-demo-service.yaml
```

Add this hosts entry:

```text
127.0.0.1 demo-service.local
```

Then test from the command line:
```bash
curl --noproxy '*' -I http://demo-service.local/demo-application/actuator/health

```

Or from a browser
```bash
open http://demo-service.local/demo-application/actuator/health
```

## Remove

```bash
kubectl delete -f k8s/traefik/06-demo-service.yaml --ignore-not-found
kubectl delete -f k8s/traefik/05-whoami-demo.yaml --ignore-not-found
kubectl delete -f k8s/traefik/04-ingressclass.yaml
kubectl delete -f k8s/traefik/03-service.yaml
kubectl delete -f k8s/traefik/02-deployment.yaml
kubectl delete -f k8s/traefik/01-rbac.yaml
kubectl delete -f k8s/traefik/00-namespace.yaml
```
