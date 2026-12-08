# Contributing

Thank you for your interest in this project.

The easiest way to contribute is to give feedback on the documentation. You can send a message on our [Slack channel](https://slack.moov.io) or open a pull request that updates the markdown.

If you find a defect, open a GitHub issue with the steps to reproduce it. Pull requests are also welcome.

Please review our [Code of Conduct](CODE_OF_CONDUCT.md) before you contribute.

## Development

Clone this repository and install the prerequisites in the [README](README.md).

```
$ git clone https://github.com/moov-io/charts.git
$ cd charts
```

To lint the charts and validate the rendered manifests, run:

```
$ make test
```

To test a single chart without a cluster, run:

```
$ helm lint ./stable/ach
$ helm template ach ./stable/ach --dry-run=client
```

## Pull requests

- Keep the change focused on one topic.
- Use a title and a summary that describe the work.
- Increase the chart `version` in `Chart.yaml` when you change a chart or its templates.
- Increase `appVersion` when you change the application image that the chart deploys.
- Do not publish a Helm repository, a release tag, or container images as part of a documentation or template fix.

This project uses [GitHub Actions](https://github.com/moov-io/charts/actions) to lint and test the charts.
