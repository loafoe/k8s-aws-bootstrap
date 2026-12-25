#!/usr/bin/env bash
# Renders charts/bootstrap with each fixture in tests/render/values and compares the
# manifests to tests/render/golden. A change that leaves them identical changes nothing a
# cluster gets: use it to show a refactor (or a new switch that defaults to the current
# behaviour) is a no-op. A change meant to alter the output regenerates them:
#
#   scripts/check-bootstrap-render.sh --update   # then review the diff of tests/render/golden
#
# The fixtures are what a k3s-on-ec2 cluster passes (see the header of each). Needs helm.
set -euo pipefail

cd "$(dirname "$0")/.."
update=false
[ "${1:-}" = "--update" ] && update=true

render() { # render <values file> [helm flags...]
    local values="$1"
    shift
    helm template bootstrap charts/bootstrap --namespace argocd --values "$values" "$@"
}

status=0
mkdir -p tests/render/golden
for values in tests/render/values/*.yaml; do
    name="$(basename "$values")"
    golden="tests/render/golden/$name"
    rendered="$(mktemp)"
    trap 'rm -f "$rendered"' EXIT
    render "$values" >"$rendered"
    if $update; then
        cp "$rendered" "$golden"
        echo "updated $golden"
    elif ! diff -u "$golden" "$rendered" >&2; then
        echo "✗ charts/bootstrap renders differently for $values than $golden." >&2
        echo "  If that is intended, run scripts/check-bootstrap-render.sh --update and review the diff." >&2
        status=1
    else
        echo "✓ $name"
    fi
    rm -f "$rendered"
done
$update && exit "$status"

# environmentConfig.bootstrap.controlPlane: unset means k3s, so an explicit k3s renders the same
# manifests; any other kind is refused until the chart bootstraps it
for values in tests/render/values/*.yaml; do
    name="$(basename "$values")"
    if render "$values" --set environmentConfig.bootstrap.controlPlane=k3s | cmp -s - "tests/render/golden/$name"; then
        echo "✓ $name with controlPlane=k3s"
    else
        echo "✗ $values renders differently with controlPlane=k3s than without it." >&2
        status=1
    fi
done
fixtures=(tests/render/values/*.yaml)
values="${fixtures[0]}"
if out="$(render "$values" --set environmentConfig.bootstrap.controlPlane=eks 2>&1 >/dev/null)"; then
    echo "✗ controlPlane=eks rendered; it should be refused until the chart bootstraps it." >&2
    status=1
elif ! grep -q 'only bootstraps k3s clusters' <<<"$out"; then
    echo "✗ controlPlane=eks failed, but not with the controlPlane message: $out" >&2
    status=1
else
    echo "✓ controlPlane=eks refused"
fi

# argocd.sso (k3s-on-ec2's argocdSso): off is the goldens above, which carry no SSO; on puts
# oidc.config with PKCE and a role:admin line per group into the argocd Application, and is
# refused while incomplete
sso=(--set argocd.sso.enabled=true --set argocd.sso.issuerUrl=https://issuer.example.com/dex
    --set argocd.sso.clientId=argocd-acme --set 'argocd.sso.adminGroups={acme:admins,Platform Admins}')
if grep -q 'oidc.config' tests/render/golden/*.yaml; then
    echo "✗ a golden file configures SSO, but no fixture enables argocd.sso." >&2
    status=1
else
    echo "✓ argocd.sso off renders no SSO"
fi
app="$(render "$values" "${sso[@]}" --show-only templates/argo-cd/argocd-app.yaml)"
missing=""
for line in '              oidc.config: |' '                issuer: "https://issuer.example.com/dex"' \
    '                clientID: "argocd-acme"' '                enablePKCEAuthentication: true' \
    '            rbac:' '                g, acme:admins, role:admin' '                g, Platform Admins, role:admin'; do
    grep -qxF -- "$line" <<<"$app" || missing+="${missing:+, }'${line#"${line%%[! ]*}"}'"
done
if [ -n "$missing" ]; then
    echo "✗ argocd.sso on: the argocd Application lacks $missing" >&2
    status=1
else
    echo "✓ argocd.sso on configures OIDC with PKCE and the admin groups"
fi
# viewerGroups get role:readonly, and groupsClaim moves the roles to that claim
app="$(render "$values" "${sso[@]}" --set 'argocd.sso.viewerGroups={acme:viewers}' --set argocd.sso.groupsClaim=app_roles --show-only templates/argo-cd/argocd-app.yaml)"
missing=""
for line in '                requestedScopes: [openid, profile, email, offline_access]' '              scopes: "[app_roles]"' \
    '                g, acme:viewers, role:readonly'; do
    grep -qxF -- "$line" <<<"$app" || missing+="${missing:+, }'${line#"${line%%[! ]*}"}'"
done
if [ -n "$missing" ]; then
    echo "✗ argocd.sso viewers/groupsClaim: the argocd Application lacks $missing" >&2
    status=1
else
    echo "✓ argocd.sso viewerGroups and groupsClaim"
fi
refusals=( # --set value, then the error it must fail with
    argocd.sso.issuerUrl= "issuerUrl must be an https URL"
    argocd.sso.issuerUrl=http://issuer.example.com "issuerUrl must be an https URL"
    argocd.sso.clientId= "clientId is required"
    argocd.sso.adminGroups=null "adminGroups is required"
    "argocd.sso.adminGroups={a b }" "adminGroups and viewerGroups entries must be"
    "argocd.sso.viewerGroups={a b }" "adminGroups and viewerGroups entries must be"
    'argocd.sso.groupsClaim=a]b' "groupsClaim must be a plain claim name"
)
for ((i = 0; i < ${#refusals[@]}; i += 2)); do
    set_arg="${refusals[i]}" want="${refusals[i + 1]}"
    if out="$(render "$values" "${sso[@]}" --set "$set_arg" 2>&1 >/dev/null)"; then
        echo "✗ argocd.sso with $set_arg rendered; it should be refused." >&2
        status=1
    elif ! grep -qF "$want" <<<"$out"; then
        echo "✗ argocd.sso with $set_arg failed, but not with '$want': $out" >&2
        status=1
    else
        echo "✓ argocd.sso with $set_arg refused"
    fi
done
# podNetworkMode (k3s-on-ec2's podNetworkMode): overlay is every fixture but k3s-eni.yaml; eni
# needs its VPC CIDR and operator role, and is refused with dual-stack or an unknown mode
eni=tests/render/values/k3s-eni.yaml
pod_network_refusals=( # values file, --set value, then the error it must fail with
    "$eni" environmentConfig.bootstrap.podNetworkMode=vpc-cni "podNetworkMode must be overlay or eni"
    "$eni" environmentConfig.bootstrap.enableDualStack=true "does not support enableDualStack"
    "$eni" environmentConfig.bootstrap.vpcCidr= "vpcCidr is required with podNetworkMode=eni"
    "$eni" environmentConfig.bootstrap.ciliumOperatorRoleArn= "ciliumOperatorRoleArn is required with podNetworkMode=eni"
)
for ((i = 0; i < ${#pod_network_refusals[@]}; i += 3)); do
    file="${pod_network_refusals[i]}" set_arg="${pod_network_refusals[i + 1]}" want="${pod_network_refusals[i + 2]}"
    if out="$(render "$file" --set "$set_arg" 2>&1 >/dev/null)"; then
        echo "✗ podNetworkMode with $set_arg rendered; it should be refused." >&2
        status=1
    elif ! grep -qF "$want" <<<"$out"; then
        echo "✗ podNetworkMode with $set_arg failed, but not with '$want': $out" >&2
        status=1
    else
        echo "✓ podNetworkMode with $set_arg refused"
    fi
done
# (k3s-on-ec2 never sets overlay; spelled out, it only adds the key to the EnvironmentConfig)
cilium_app=(--show-only templates/cilium/cilium-app.yaml)
if cmp -s <(render "$values" "${cilium_app[@]}") <(render "$values" "${cilium_app[@]}" --set environmentConfig.bootstrap.podNetworkMode=overlay); then
    echo "✓ $(basename "$values") Cilium the same with podNetworkMode=overlay"
else
    echo "✗ $values renders another Cilium Application with podNetworkMode=overlay than without it." >&2
    status=1
fi
exit "$status"
