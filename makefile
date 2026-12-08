CHART_DIRS=$(shell find ./stable -maxdepth 1 -mindepth 1 -type d)
PLATFORM=$(shell uname -s | tr '[:upper:]' '[:lower:]')
KUBECONFORM_VERSION=v0.8.0
KUBERNETES_VERSION=1.37.3
KIND_VERSION=v0.33.0

all: test

.PHONY: setup lint render kubeconform-setup test clean integration-install integration-setup integration-docker-hub integration-openshift integration-cleanup integration-destroy

setup:
	@mkdir -p ./bin/
	curl -L https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

lint:
	@echo $(CHART_DIRS) | xargs -n1 helm lint

# Render each chart with the default values, with ingress enabled, and with TLS enabled.
# Use a new temp directory for each chart and each render. Fail if kubeconform reports an error.
render: kubeconform-setup
	set -eu; set -o pipefail; \
	for dir in $(CHART_DIRS); do \
		name=$$(basename "$$dir"); \
		for extra in \
			"" \
			"--set ingress.enabled=true --set ingress.hosts[0].host=chart-example.local --set ingress.hosts[0].paths[0]=/" \
			"--set tls.enabled=true" \
			"--set tls.enabled=true --set tls.existingSecret=test-tls" \
			"--set data.useChartFiles=true --set data.directory=/watchman-data"; do \
			tmp=$$(mktemp -d); \
			echo "=== $$name $$extra ==="; \
			helm template "$$name" stable/"$$name"/ $$extra --output-dir "$$tmp"; \
			./bin/kubeconform -strict -kubernetes-version $(KUBERNETES_VERSION) -summary "$$tmp"; \
			rm -rf "$$tmp"; \
		done; \
	done

kubeconform-setup:
	@mkdir -p ./bin/
	wget -O kubeconform.tar.gz https://github.com/yannh/kubeconform/releases/download/$(KUBECONFORM_VERSION)/kubeconform-$(PLATFORM)-amd64.tar.gz
	tar -xf kubeconform.tar.gz kubeconform
	mv kubeconform ./bin/kubeconform
	chmod +x ./bin/kubeconform
	rm kubeconform.tar.gz

test: lint render

clean: integration-cleanup

integration-install:
	@mkdir -p ./bin/
	wget -O ./bin/kubectl https://dl.k8s.io/release/$$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/$(PLATFORM)/amd64/kubectl
	wget -O ./bin/kind https://github.com/kubernetes-sigs/kind/releases/download/$(KIND_VERSION)/kind-$(PLATFORM)-amd64
	chmod +x ./bin/kubectl ./bin/kind

integration-setup: setup integration-install
	./bin/kind create cluster --wait 2m
	./bin/kubectl create namespace apps

# watchman v0.23.1 panics if the live OFAC download fails, so the test
# mounts the sample list files from the chart.
integration-docker-hub:
	./bin/kubectl cluster-info
	for dir in $(CHART_DIRS); do \
		name=$$(basename "$$dir"); \
		extra=""; \
		if [ "$$name" = "watchman" ]; then extra="--set data.useChartFiles=true --set data.directory=/watchman-data"; fi; \
		helm install $$extra "$$name" ./stable/"$$name" --wait --debug; \
		helm test "$$name" --timeout=30s; \
	done

# quay.io/moov/ach lags behind Docker Hub. The newest tag on Quay is v1.46.0.
integration-openshift:
	./bin/kubectl cluster-info
	for dir in $(CHART_DIRS); do \
		name=$$(basename "$$dir"); \
		extra=""; \
		if [ "$$name" = "ach" ]; then extra="$$extra --set image.tag=v1.46.0"; fi; \
		if [ "$$name" = "watchman" ]; then extra="$$extra --set data.useChartFiles=true --set data.directory=/watchman-data"; fi; \
		helm install --set image.repository=quay.io/moov/"$$name" $$extra "$$name" ./stable/"$$name" --wait --debug; \
		helm test "$$name" --timeout=30s; \
	done

integration-cleanup:
	./bin/kubectl get pods -n apps
	for dir in $(CHART_DIRS); do \
		name=$$(basename "$$dir"); \
		helm uninstall "$$name"; \
	done

integration-destroy: integration-cleanup
	./bin/kind delete cluster
