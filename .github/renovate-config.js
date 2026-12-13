const helmRegex = {
  customType: "regex",
  datasourceTemplate: "helm",
  matchStringsStrategy: "combination",
};

module.exports = {
  username: "renovate[bot]",
  gitAuthor: "Renovate Bot <bot@renovateapp.com>",
  onboarding: false,
  platform: "github",
  forkProcessing: "disabled",
  dryRun: null,
  enabledManagers: ["custom.regex"],
  customManagers: [
    {
      customType: "regex",
      matchStringsStrategy: "any",
      managerFilePatterns: [
        "/.github/workflows/.*.(yaml|yml)/",
        "/.github/actions/.*.(yaml|yml)/",
        "/charts/.*.(yaml|yml)/"
      ],
      matchStrings: [
        '# renovate:\\s+?datasource=(?<datasource>\\S+?)\\s+?depName=(?<depName>\\S+?)\\s+?(default|(?i:.*version))\\s?(:|=|:=|\\?=)\\s+"?(?<currentValue>\\S+?)"\\s',
        '# renovate:\\s+?datasource=(?<datasource>\\S+?)\\s+?depName=(?<depName>\\S+?)\\s*\\n\\s*targetRevision:\\s*(?<currentValue>\\S+)',
        '# renovate:\\s+?datasource=(?<datasource>\\S+?)\\s+?registryUrl=(?<registryUrl>\\S+?)\\s+?depName=(?<depName>\\S+?)\\s*\\n\\s*targetRevision:\\s*(?<currentValue>\\S+)',
        '# renovate:\\s+?datasource=(?<datasource>\\S+?)\\s+?hostName=(?<registryUrl>\\S+?)\\s+?depName=(?<depName>\\S+?)\\s*\\n\\s*targetRevision:\\s*(?<currentValue>\\S+)',
        '# renovate:\\s+?datasource=(?<datasource>\\S+?)\\s+?depName=(?<depName>\\S+?)\\s*\\n\\s*image:\\s*\\S+?:(?<currentValue>\\S+)',
        '# renovate:\\s+?datasource=(?<datasource>\\S+?)\\s+?registryUrl=(?<registryUrl>\\S+?)\\s+?depName=(?<depName>\\S+?)\\s*\\n\\s*version:\\s*"?(?<currentValue>[^"\\s]+)"?',
        '# renovate:\\s+?datasource=(?<datasource>\\S+?)\\s+?depName=(?<depName>\\S+?)\\s*\\n\\s*version:\\s*"?(?<currentValue>[^"\\s]+)"?',
        '# renovate:\\s+?datasource=(?<datasource>\\S+?)\\s+?depName=(?<depName>\\S+?)\\s*\\n\\s*\\w+:\\s*"?(?<currentValue>[^"\\s]+)"?',
      ],
    },
  ],
  packageRules: [
    {
      matchDatasources: ["helm", "docker", "github-releases"],
    },
    {
      // prometheus-operator v0.95.1 published an amd64-only image index, so
      // arm64 nodes cannot pull the operator. 92.x is the last chart line on
      // v0.94.2, which is multi-arch; allow 93+ again once this is fixed:
      // https://github.com/prometheus-operator/prometheus-operator/issues/8953
      matchDepNames: ["ghcr.io/prometheus-community/charts/kube-prometheus-stack"],
      allowedVersions: "< 93.0.0",
    },
  ],
};
