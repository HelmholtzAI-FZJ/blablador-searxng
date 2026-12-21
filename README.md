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

## Brave Search API

After promoting an image and chart with the freshness fix, create a Secret
named `searxng-brave-search` in the `searxng` namespace with the key
`api-key`. Use a SealedSecret for GitOps. Its decrypted Secret must have the
same name, namespace and key. Keep the token out of Helm values and ConfigMaps.

Set `braveSearchSecretName: searxng-brave-search` in the deployment repository's
`apps/searxng/values.yaml`. Add the following entry to the existing engine list
in the SearXNG settings ConfigMap.

```yaml
- name: braveapi
  inactive: false
  disabled: true
```

This keeps Brave opt-in during testing. After sync, test the explicit engine
and verify the response has usable links and no Brave errors.

```sh
curl -fsSG https://search.blablador.fz-juelich.de/search \
  --data-urlencode 'q=Rust retain_mut' \
  -d 'format=json&engines=braveapi&time_range=year'
```

The adapter sends `freshness=py` for `time_range=year`. Brave measures
freshness by page age, which can reflect either publication or modification.
Restart the SearXNG pods after rotating the environment-backed Secret.
