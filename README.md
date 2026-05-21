# dev-container-demo

Spring Boot demo application deployed to Kubernetes with Traefik ingress and a Helm chart.

## Quickstart (3 commands)

From repo root:

```bash
kubectl apply -f k8s/traefik/00-namespace.yaml && kubectl apply -f k8s/traefik/01-rbac.yaml && kubectl apply -f k8s/traefik/02-deployment.yaml && kubectl apply -f k8s/traefik/03-service.yaml && kubectl apply -f k8s/traefik/04-ingressclass.yaml
make build-image
make deploy-local && make smoke-all
```

Also add this host entry locally:

```text
127.0.0.1 demo-service.local
```

## What this repo includes

- `Makefile`: common local build/deploy/smoke-test commands
- `k8s/traefik`: raw manifests to initialize Traefik in the cluster
- `helm/demo-service`: Helm chart for deploying the demo Spring Boot service

## Prerequisites

- Docker Desktop with Kubernetes enabled
- `kubectl`
- `helm`
- `docker`

Add local host mappings in `/etc/hosts`:

```text
127.0.0.1 whoami.local
127.0.0.1 demo-service.local
```

## 1) Traefik cluster initialization

Install Traefik ingress controller and ingress class:

```bash
kubectl apply -f k8s/traefik/00-namespace.yaml
kubectl apply -f k8s/traefik/01-rbac.yaml
kubectl apply -f k8s/traefik/02-deployment.yaml
kubectl apply -f k8s/traefik/03-service.yaml
kubectl apply -f k8s/traefik/04-ingressclass.yaml
```

Verify:

```bash
kubectl get pods -n traefik
kubectl get svc -n traefik
kubectl get ingressclass traefik
```

## 2) Build the demo-service Docker image

From repo root:

```bash
make build-image
```

Optional override:

```bash
make build-image IMAGE_REPOSITORY=dev-container-demo IMAGE_TAG=latest
```

## 3) Install demo-service with Helm

### Local preset (recommended for Docker Desktop)

```bash
make deploy-local
```

This uses `helm/demo-service/values-local.yaml`.

### Production-style preset

```bash
make deploy-prod
```

This uses `helm/demo-service/values-prod.yaml`.

## 4) Install demo-service with raw Kubernetes YAML

If you prefer not to use Helm, you can deploy the same workload directly from `k8s/traefik/06-demo-service.yaml`.

From repo root:

```bash
make build-image
kubectl apply -f k8s/traefik/06-demo-service.yaml
kubectl rollout status deployment/demo-service -n default --timeout=180s
```

Verify resources:

```bash
kubectl get deploy,svc,ingress -n default | grep demo-service | cat
```

Test through ingress:

```bash
curl --noproxy '*' -H 'Host: demo-service.local' http://localhost/demo-application/hello
curl --noproxy '*' -H 'Host: demo-service.local' http://localhost/demo-application/actuator/health/readiness
```

Remove raw-manifest deployment:

```bash
kubectl delete -f k8s/traefik/06-demo-service.yaml --ignore-not-found
```

## Makefile reference

Show all targets:

```bash
make help
```

Useful targets:

- `make build-image` - build the app container image
- `make deploy-local` - install/upgrade Helm release with local values
- `make deploy-prod` - install/upgrade Helm release with production values
- `make status` - show Helm release status and related k8s resources
- `make smoke` - readiness endpoint check through ingress
- `make smoke-hello` - `/hello` endpoint check through ingress
- `make smoke-all` - run readiness + hello checks
- `make undeploy` - uninstall Helm release

## Local host mapping and smoke tests

Add host mapping:

```text
127.0.0.1 demo-service.local
```

Then run:

```bash
make smoke-all
```

If both checks pass, `make smoke-all` prints:

```text
[OK] smoke-all passed: readiness and hello endpoints are reachable
```

## Cleanup

Remove the demo-service Helm release:

```bash
make undeploy
```

Remove Traefik stack:

```bash
kubectl delete -f k8s/traefik/04-ingressclass.yaml
kubectl delete -f k8s/traefik/03-service.yaml
kubectl delete -f k8s/traefik/02-deployment.yaml
kubectl delete -f k8s/traefik/01-rbac.yaml
kubectl delete -f k8s/traefik/00-namespace.yaml
```

