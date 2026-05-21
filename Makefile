SHELL := /bin/bash

RELEASE ?= demo-service
NAMESPACE ?= default
CHART ?= /Users/jcook/scratch/dev-container-demo/helm/demo-service
VALUES_LOCAL ?= /Users/jcook/scratch/dev-container-demo/helm/demo-service/values-local.yaml
VALUES_PROD ?= /Users/jcook/scratch/dev-container-demo/helm/demo-service/values-prod.yaml
SMOKE_HOST ?= demo-service.local
SMOKE_PATH ?= /demo-application/actuator/health/readiness
SMOKE_HELLO_HOST ?= $(SMOKE_HOST)
SMOKE_HELLO_PATH ?= /demo-application/hello

.PHONY: help deploy-local deploy-prod undeploy lint template status smoke smoke-hello smoke-all

help:
	@echo "Targets:"
	@echo "  make deploy-local  - Deploy/upgrade with local values"
	@echo "  make deploy-prod   - Deploy/upgrade with production values"
	@echo "  make undeploy      - Uninstall Helm release"
	@echo "  make lint          - Run helm lint"
	@echo "  make template      - Render chart manifests"
	@echo "  make status        - Show Helm and Kubernetes status"
	@echo "  make smoke         - Curl readiness endpoint via ingress"
	@echo "  make smoke-hello   - Curl app hello endpoint via ingress"
	@echo "  make smoke-all     - Run readiness and hello smoke checks"

deploy-local:
	helm upgrade --install $(RELEASE) $(CHART) -n $(NAMESPACE) -f $(VALUES_LOCAL)

deploy-prod:
	helm upgrade --install $(RELEASE) $(CHART) -n $(NAMESPACE) -f $(VALUES_PROD)

undeploy:
	helm uninstall $(RELEASE) -n $(NAMESPACE)

lint:
	helm lint $(CHART)

template:
	helm template $(RELEASE) $(CHART) -n $(NAMESPACE)

status:
	helm status $(RELEASE) -n $(NAMESPACE) || true
	kubectl get deploy,svc,ingress -n $(NAMESPACE) | grep -E "$(RELEASE)|NAME" | cat

smoke:
	curl --noproxy '*' -fsS -D - -H "Host: $(SMOKE_HOST)" "http://localhost$(SMOKE_PATH)"

smoke-hello:
	curl --noproxy '*' -fsS -D - -H "Host: $(SMOKE_HELLO_HOST)" "http://localhost$(SMOKE_HELLO_PATH)"

smoke-all: smoke smoke-hello
	@echo "[OK] smoke-all passed: readiness and hello endpoints are reachable"

