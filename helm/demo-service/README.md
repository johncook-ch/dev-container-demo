# demo-service Helm chart

This chart packages the Spring Boot deployment currently defined in `k8s/traefik/06-demo-service.yaml`.

## Defaults

- App image: `dev-container-demo:latest`
- Context path: `/demo-application`
- Service: `ClusterIP` on port `80` -> container `8080`
- Ingress class: `traefik`
- Host/path: `demo-service.local` + `/demo-application`
- Probes: Spring Boot Actuator health endpoints

## Install

```bash
helm upgrade --install demo-service /Users/jcook/scratch/dev-container-demo/helm/demo-service -n default
```

## Makefile shortcuts

From the repo root (`/Users/jcook/scratch/dev-container-demo`):

```bash
make deploy-local
make deploy-prod
make undeploy
make lint
make template
make status
make smoke
make smoke-hello
make smoke-all
```

Override defaults when needed:

```bash
make deploy-local RELEASE=my-demo NAMESPACE=dev
```

Override smoke-check host/path when needed:

```bash
make smoke SMOKE_HOST=demo-service.local SMOKE_PATH=/demo-application/actuator/health/readiness
```

Check application endpoint via ingress:

```bash
make smoke-hello
```

Override hello host/path when needed:

```bash
make smoke-hello SMOKE_HELLO_HOST=demo-service.local SMOKE_HELLO_PATH=/demo-application/hello
```

Run both readiness and hello checks:

```bash
make smoke-all
```

`make smoke-all` prints a final `[OK]` line when both checks pass.

## Environment presets

- Local preset: `helm/demo-service/values-local.yaml`
- Production baseline preset: `helm/demo-service/values-prod.yaml`

Use local preset:

```bash
helm upgrade --install demo-service /Users/jcook/scratch/dev-container-demo/helm/demo-service \
  -n default \
  -f /Users/jcook/scratch/dev-container-demo/helm/demo-service/values-local.yaml
```

Use prod preset:

```bash
helm upgrade --install demo-service /Users/jcook/scratch/dev-container-demo/helm/demo-service \
  -n default \
  -f /Users/jcook/scratch/dev-container-demo/helm/demo-service/values-prod.yaml
```

## Uninstall

```bash
helm uninstall demo-service -n default
```

## Override key values

```bash
helm upgrade --install demo-service /Users/jcook/scratch/dev-container-demo/helm/demo-service \
  -n default \
  --set image.repository=dev-container-demo \
  --set image.tag=latest \
  --set app.contextPath=/demo-application \
  --set ingress.host=demo-service.local \
  --set ingress.path=/demo-application
```

## Enable ingress TLS (optional)

```bash
helm upgrade --install demo-service /Users/jcook/scratch/dev-container-demo/helm/demo-service \
  -n default \
  --set ingress.tls.enabled=true \
  --set ingress.tls.secretName=demo-service-tls
```

## Configure multiple ingress hosts (optional)

Create an override file:

```yaml
# values-multi-host.yaml
ingress:
  hosts:
    - host: demo-service.local
      paths:
        - path: /demo-application
          pathType: Prefix
    - host: demo-service.internal
      paths:
        - path: /demo-application
          pathType: Prefix
```

Then install/upgrade with it:

```bash
helm upgrade --install demo-service /Users/jcook/scratch/dev-container-demo/helm/demo-service \
  -n default \
  -f values-multi-host.yaml
```

If `ingress.hosts` is empty, the chart falls back to `ingress.host`, `ingress.path`, and `ingress.pathType`.

## Add extra container environment variables (optional)

```bash
helm upgrade --install demo-service /Users/jcook/scratch/dev-container-demo/helm/demo-service \
  -n default \
  --set extraEnv[0].name=SPRING_PROFILES_ACTIVE \
  --set extraEnv[0].value=prod
```

