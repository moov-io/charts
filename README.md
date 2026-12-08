## moov-io/charts

[![Build Status](https://github.com/moov-io/charts/actions/workflows/docker-hub.yml/badge.svg?branch=master)](https://github.com/moov-io/charts/actions/workflows/docker-hub.yml)
[![Apache 2 licensed](https://img.shields.io/badge/license-Apache2-blue.svg)](LICENSE)

> **Deprecated:** These Helm charts are deprecated. They are no longer maintained beyond bug fixes. Run the official Docker images, or use your own manifests.

Kubernetes Helm Charts for the Moov ecosystem.

This repository does not publish a Helm chart repository yet. There is no `helm repo add` source and no packaged chart on GitHub Pages or an OCI registry. Install a chart from a clone of this repository.

### Prerequisites

You need these tools on your PATH:

- [Helm](https://helm.sh/docs/intro/install/) (version 3 or version 4)
- [wget](https://www.gnu.org/software/wget/)
- [Docker](https://docs.docker.com/get-docker/) (for integration tests)
- [Kind](https://kind.sigs.k8s.io/docs/user/quick-start/) (for integration tests)

`make setup` and `make integration-install` can install Helm, kubectl, and Kind into `./bin`.

### Install / Usage

Clone the repository and install a chart from the chart directory or from the repository root.

```
$ git clone https://github.com/moov-io/charts.git
$ cd charts/stable/ach/
$ helm install ach . --dry-run=client --debug
```

You can also render the manifests without a cluster:

```
$ helm template ach .
```

`helm template` does not need a Kubernetes cluster. On some Helm versions, `helm install --dry-run=client` still tries to connect to a cluster.

From the repository root, use the chart path:

```
$ helm install ach ./stable/ach --dry-run=client --debug
$ helm template ach ./stable/ach
```

Each chart sets `namespace: apps` on every resource. The chart does not use the Helm release namespace (`-n` / `--namespace`). Create the `apps` namespace before you install (`kubectl create namespace apps`, or run `make integration-setup`). The commands in NOTES.txt use `.Release.Namespace`, so those `kubectl` commands can use a different namespace than the resources.

#### OpenShift Images

We host images for OpenShift built from their Universal Base Image (UBI) on Quay.io for download.

| Service | Docker Hub | Quay.io |
|-----|------|-----|
| moov-io/ach | `moov/ach` | `quay.io/moov/ach` |
| moov-io/fed | `moov/fed` | `quay.io/moov/fed` |
| moov-io/imagecashletter | `moov/imagecashletter` | `quay.io/moov/imagecashletter` |
| moov-io/watchman | `moov/watchman` | `quay.io/moov/watchman` |
| moov-io/wire | `moov/wire` | `quay.io/moov/wire` |

To use a Quay image, set `image.repository`. Example: `--set image.repository=quay.io/moov/ach`.

The `quay.io/moov/ach` tags lag behind Docker Hub. The newest tag on Quay for ACH is `v1.46.0`. Docker Hub has later tags (for example `v1.70.1`). When you use the Quay override for ACH, set `image.tag` to a tag that exists on Quay. Example: `--set image.repository=quay.io/moov/ach --set image.tag=v1.46.0`. Other Moov images on Quay can track the current Docker Hub tags more closely.

### Testing

To lint the charts, render the templates, and validate the Kubernetes manifests with kubeconform, run:

```
# Lint all charts, render templates, and lint the Kubernetes manifests with kubeconform
$ make test
...
=== ach  ===
wrote /tmp/tmp.XXXX/ach/templates/deployment.yaml
...
Summary: X resources found in Y files - Valid: X, Invalid: 0, Errors: 0, Skipped: 0
```

`make test` renders each chart with the default values, with `ingress.enabled=true`, and with `tls.enabled=true`. The test uses kubeconform in strict mode against Kubernetes 1.37.3 and fails when a manifest is invalid.

#### Integration testing

We use [Kind](https://github.com/kubernetes-sigs/kind) (Kubernetes IN Docker) to launch a cluster where the helm charts are installed into.

```
# Integration testing
$ make integration-setup

# Test either Docker Hub or Quay.io images
$ make integration-docker-hub
$ make integration-openshift

# Cleanup test cluster
$ make integration-destroy
```

Note: To rapidly test changes to a chart use `make integration-cleanup` between test runs.

### Getting Help

 channel | info
 ------- | -------
[X @moov](https://x.com/moov)	| You can follow Moov.io's X account to get updates on our project(s). You can also post questions or share blogs or stories.
[GitHub Issue](https://github.com/moov-io/charts/issues) | If you are able to reproduce a problem please open a GitHub Issue under the specific project that caused the error.
[moov-io slack](https://slack.moov.io/) | Join our slack channel to have an interactive discussion about the development of the project.

### Contributing

Yes please! Please review our [Contributing guide](CONTRIBUTING.md) and [Code of Conduct](CODE_OF_CONDUCT.md) to get started!

### License

Apache License 2.0 See [LICENSE](LICENSE) for details.
