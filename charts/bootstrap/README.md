# bootstrap

![Version: 0.4.18](https://img.shields.io/badge/Version-0.4.18-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

A Helm chart for bootstrapping Kubernetes clusters with AWS infrastructure components

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| argocd.sso.adminGroups | list | `[]` | Groups (values of the ID token's `groups` claim) that get Argo CD's `role:admin`; required when enabled |
| argocd.sso.clientId | string | `""` | OIDC client ID, registered as a public client (PKCE, no secret) with redirect URI `https://argocd.<clusterFqdn>/auth/callback`; required when enabled |
| argocd.sso.enabled | bool | `false` | OIDC login next to the local admin login (k3s-on-ec2's `argocdSso`) |
| argocd.sso.issuerUrl | string | `""` | OIDC issuer URL (https); required when enabled |
| environmentConfig.bootstrap.additionalClusterFqdns | list | `[]` |  |
| environmentConfig.bootstrap.awsAccountId | string | `""` |  |
| environmentConfig.bootstrap.awsActivemqSecurityGroups | string | `""` |  |
| environmentConfig.bootstrap.awsEbsCsiDriverRoleArn | string | `""` |  |
| environmentConfig.bootstrap.awsElasticacheSecurityGroups | string | `""` |  |
| environmentConfig.bootstrap.awsElasticacheSubnetGroup | string | `""` |  |
| environmentConfig.bootstrap.awsExternalDnsRoleArn | string | `""` |  |
| environmentConfig.bootstrap.awsLbcRoleArn | string | `""` |  |
| environmentConfig.bootstrap.awsPartition | string | `"aws"` |  |
| environmentConfig.bootstrap.awsPrivateSubnetIds | string | `""` |  |
| environmentConfig.bootstrap.awsRdsSecurityGroups | string | `""` |  |
| environmentConfig.bootstrap.awsRdsSubnetGroup | string | `""` |  |
| environmentConfig.bootstrap.awsRedshiftSecurityGroups | string | `""` |  |
| environmentConfig.bootstrap.awsRedshiftSubnetGroup | string | `""` |  |
| environmentConfig.bootstrap.awsRegion | string | `""` |  |
| environmentConfig.bootstrap.awsVpcId | string | `""` |  |
| environmentConfig.bootstrap.certManagerRoleArn | string | `""` |  |
| environmentConfig.bootstrap.clusterEndpoint | string | `""` |  |
| environmentConfig.bootstrap.clusterFqdn | string | `""` |  |
| environmentConfig.bootstrap.clusterHost | string | `""` |  |
| environmentConfig.bootstrap.clusterName | string | `""` |  |
| environmentConfig.bootstrap.crossplaneProviderAwsIamRoleArn | string | `""` |  |
| environmentConfig.bootstrap.k3sChannel | string | `""` |  |
| environmentConfig.bootstrap.k3sTokenParameterName | string | `""` |  |
| environmentConfig.bootstrap.k3sVersion | string | `""` |  |
| environmentConfig.bootstrap.k3sVersionParameterName | string | `""` |  |
| environmentConfig.bootstrap.karpenterInstanceProfile | string | `""` |  |
| environmentConfig.bootstrap.karpenterInterruptionQueueName | string | `""` |  |
| environmentConfig.bootstrap.karpenterRoleArn | string | `""` |  |
| environmentConfig.bootstrap.managedBy | string | `""` |  |
| environmentConfig.bootstrap.oidcProvider | string | `""` |  |
| environmentConfig.bootstrap.oidcProviderArn | string | `""` |  |
| environmentConfig.bootstrap.owner | string | `""` |  |
| environmentConfig.bootstrap.resourcePrefix | string | `""` |  |
| environmentConfig.managedBy | string | `""` |  |
| environmentConfig.owner | string | `""` |  |
| environmentConfig.sharedServicesAccountId | string | `""` |  |
| features.descheduler.enabled | bool | `true` |  |
| features.gatewayApi.enabled | bool | `true` |  |
| features.gatewayApi.httproutes.argocd | bool | `true` |  |
| features.gatewayApi.httproutes.grafana | bool | `false` |  |
| features.gatewayApi.sharedGateway.enabled | bool | `true` |  |
| features.hspAwsPlatform.cloudnativePg.enabled | bool | `false` |  |
| features.hspAwsPlatform.ecrPullThrough.enabled | bool | `true` |  |
| features.hspAwsPlatform.enabled | bool | `true` |  |
| features.hspAwsPlatform.hspAddons.enabled | bool | `true` |  |
| features.hspAwsPlatform.vpa.enabled | bool | `true` |  |
| features.kubePrometheusStack.enabled | bool | `true` |  |
| features.kubePrometheusStack.grafana.enabled | bool | `false` |  |
| features.kubePrometheusStack.prometheus.retention | string | `""` |  |
| features.kubePrometheusStack.prometheus.retentionSize | string | `""` |  |
| features.kubePrometheusStack.prometheus.storageSize | string | `""` |  |
| features.kyverno.requireImageDigest.enabled | bool | `false` |  |
| features.shutdown.enabled | bool | `false` |  |
| features.shutdown.image | string | `"alpine/k8s:1.35.0"` |  |
| features.spiffe.enabled | bool | `true` |  |
| features.spiffe.federation.enabled | bool | `true` |  |
| features.spiffe.oidcDiscovery.enabled | bool | `true` |  |
| features.spiffe.trustDomain | string | `""` |  |
| project | string | `"k8s-aws-bootstrap"` | Argo CD project of the root and every child Application, rendered by the chart |
| projectNamespaces | list | see values.yaml | The project's destinations; `scripts/check-appproject.sh` keeps it complete |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)
