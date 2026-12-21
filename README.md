# blablador-searxng

SearXNG instance behind `https://search.blablador.fz-juelich.de`, the web search
used by the Blablador clients and agents.

This repository holds the container build and the Helm chart. The deployment state
(cluster values, ConfigMap, SealedSecret, Argo CD Application) lives in
[`HelmholtzAI-FZJ/blablador-k8s`](https://github.com/HelmholtzAI-FZJ/blablador-k8s).

## Layout

```text
Dockerfile                 upstream SearXNG + Blablador branding assets
searxng.svg / searxng.png  branding copied over the upstream logo/favicon
helm/blablador-searxng/    Helm chart (Deployment, Service, Ingress)
```

The Dockerfile pins `searxng/searxng:2026.12.12-24d2ed53d`, the upstream version
verified in production. Update the base tag deliberately and retest before moving it.

## Build and publish the image

```sh
docker buildx build --platform linux/amd64 \
  -t registry.jsc.fz-juelich.de/kaas/rke2-clusters/blablador/bla-searxng:0.2.0 . --push
```

The deployment pins the image by digest in `blablador-k8s/apps/searxng/values.yaml`.

## Chart

```sh
helm lint helm/blablador-searxng -f helm/blablador-searxng/ci/test-values.yaml
helm template searxng helm/blablador-searxng -f helm/blablador-searxng/ci/test-values.yaml
```

Release tags (`vX.Y.Z`) match `version` in `helm/blablador-searxng/Chart.yaml` and are
referenced by the Argo CD Application in `blablador-k8s`.
