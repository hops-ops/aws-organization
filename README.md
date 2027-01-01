# aws-organization

Manage your AWS Organization, Organizational Units, and Accounts as a single resource. Define your account hierarchy declaratively and let Crossplane handle the rest.

## Why AWS Organizations?

**Without Organizations:**
- Separate bills per account
- Manual IAM user management in each account
- No guardrails - anyone can do anything
- No central view of resources

**With Organizations:**
- Consolidated billing with cost allocation tags
- Centralized identity via Identity Center
- Service Control Policies (SCPs) for guardrails
- Account factory - spin up new accounts in minutes
- Delegated administration for security tools

## The Journey

### Stage 1: Adopt Your Existing Organization

Most teams already have an AWS Organization. Start by importing it.

**Why import instead of create?**
- AWS allows only one Organization per account
- Your existing OUs and accounts are preserved
- No disruption to running workloads

```yaml
apiVersion: aws.hops.ops.com.ai/v1alpha1
kind: Organization
metadata:
  name: my-org
  namespace: default
spec:
  # Import existing org - get ID from: aws organizations describe-organization
  externalName: o-abc123xyz

  # Don't delete the org if this resource is deleted
  managementPolicies: ["Create", "Observe", "Update", "LateInitialize"]

  # Enable trusted access for services you use
  organization:
    awsServiceAccessPrincipals:
      - sso.amazonaws.com
```

### Stage 2: Define Your OU Structure

Organizational Units group accounts for policy application and billing.

**Recommended OU structure:**
- **Security** - Security tooling, audit logs, GuardDuty
- **Infrastructure** - Shared services, networking, CI/CD
- **Workloads** - Application accounts
  - **Workloads/Prod** - Production workloads
  - **Workloads/NonProd** - Dev, staging, sandbox

**Why this structure?**
- Security accounts are isolated from workloads
- Infrastructure is shared but separate from applications
- Prod/NonProd separation enables different SCPs

```yaml
apiVersion: aws.hops.ops.com.ai/v1alpha1
kind: Organization
metadata:
  name: acme
  namespace: default
spec:
  externalName: o-abc123xyz
  managementPolicies: ["Create", "Observe", "Update", "LateInitialize"]

  organization:
    awsServiceAccessPrincipals:
      - sso.amazonaws.com
      - cloudtrail.amazonaws.com
      - config.amazonaws.com

  # Path-based OU definition - parent OUs created automatically
  organizationalUnits:
    - path: Security
    - path: Infrastructure
    - path: Workloads
    - path: Workloads/Prod
    - path: Workloads/NonProd
    - path: Workloads/Sandbox

  tags:
    organization: acme
    managed-by: crossplane
```

### Stage 3: Add Accounts to OUs

Accounts are defined inline within OUs. This keeps the hierarchy visible and ensures accounts are created in the right place.

**Why inline accounts?**
- Single source of truth for account placement
- Account creation waits for parent OU to be ready
- Easier to visualize the hierarchy

```yaml
organizationalUnits:
  - path: Security
    accounts:
      - name: acme-security
        email: aws-security@acme.example.com

  - path: Infrastructure
    accounts:
      - name: acme-shared-services
        email: aws-shared@acme.example.com

  - path: Workloads/Prod
    accounts:
      - name: acme-prod
        email: aws-prod@acme.example.com

  - path: Workloads/NonProd
    accounts:
      - name: acme-staging
        email: aws-staging@acme.example.com
      - name: acme-dev
        email: aws-dev@acme.example.com
```

### Stage 4: Import Existing Accounts

Already have accounts? Import them with `externalName`.

**Why import?**
- Preserves existing resources and configurations
- No downtime or migration needed
- Gradually bring accounts under Crossplane management

```yaml
organizationalUnits:
  - path: Security
    externalName: ou-abc1-security  # Import existing OU
    accounts:
      - name: acme-security
        email: aws-security@acme.example.com
        externalName: "111111111111"  # Import existing account
        managementPolicies: ["Create", "Observe", "Update", "LateInitialize"]

  - path: Workloads/Prod
    externalName: ou-abc1-prod
    accounts:
      - name: acme-prod
        email: aws-prod@acme.example.com
        externalName: "222222222222"
        managementPolicies: ["Create", "Observe", "Update", "LateInitialize"]
```

Accounts that sit directly under the organization root (never moved into an OU) go in the top-level `accounts` list. They take the same fields as accounts in an OU; their parent is the organization's root, and they render as soon as the root ID is observed. A name may appear in only one place: listing the same account at the root and in an OU fails the composition.

```yaml
accounts:
  - name: acme-legacy
    email: aws-legacy@acme.example.com
    externalName: "333333333333"
    managementPolicies: ["Observe"]  # Read it; never modify, move, or close it
```

### Stage 5: Delegate Administration

Move service administration out of the management account.

**Why delegate?**
- Management account should only manage the Organization
- Reduces blast radius if credentials are compromised
- Teams can self-service within delegated scope
- Required for some services (IPAM, Security Hub)

```yaml
apiVersion: aws.hops.ops.com.ai/v1alpha1
kind: Organization
metadata:
  name: acme
  namespace: default
spec:
  externalName: o-abc123xyz
  managementPolicies: ["Create", "Observe", "Update", "LateInitialize"]

  organization:
    awsServiceAccessPrincipals:
      - sso.amazonaws.com
      - ipam.amazonaws.com
      - guardduty.amazonaws.com
      - securityhub.amazonaws.com
      - ram.amazonaws.com

  organizationalUnits:
    - path: Security
      accounts:
        - name: acme-security
          email: aws-security@acme.example.com

    - path: Infrastructure
      accounts:
        - name: acme-shared-services
          email: aws-shared@acme.example.com

    - path: Workloads/Prod
    - path: Workloads/NonProd

  # Delegate services to appropriate accounts
  delegatedAdministrators:
    - servicePrincipal: sso.amazonaws.com
      accountRef:
        name: acme-shared-services

    - servicePrincipal: ipam.amazonaws.com
      accountRef:
        name: acme-shared-services

    - servicePrincipal: guardduty.amazonaws.com
      accountRef:
        name: acme-security

    - servicePrincipal: securityhub.amazonaws.com
      accountRef:
        name: acme-security

  tags:
    organization: acme
```

A delegated administrator names its account with `accountRef` (an account declared in this
Organization) or with `accountId` (any account, by its 12-digit ID). AWS identifies a
registration by `<account ID>/<service principal>`. When the account ID is stated, either
as `accountId` or as the `externalName` of the account referred to, it is used directly;
otherwise the provider resolves it from the account once it exists.

### Stage 6: Observe an Existing Organization Exactly As It Is

Adopting (Stage 1 and 4) lets Crossplane manage what exists, and it writes the package's
defaults: accounts named after their key, default tags on OUs and accounts, four enabled
policy types. To model an organization without changing anything, state what AWS holds and
use `managementPolicies: ["Observe"]`:

```yaml
spec:
  externalName: o-abc123def4
  managementPolicies: ["Observe"]

  organization:
    managementPolicies: ["Observe"]
    featureSet: ALL
    enabledPolicyTypes:              # exactly these; [] means none
      - SERVICE_CONTROL_POLICY
    awsServiceAccessPrincipals:
      - sso.amazonaws.com

  organizationalUnits:
    - path: Workloads/Prod-EU        # a key: letters, digits and dashes
      externalName: ou-ab12-prod0001
      forProvider:
        name: Prod EU                # the OU name in AWS
        tags: {}                     # the exact tags: none
      accounts:
        - name: prod                 # a key: a Kubernetes name
          email: aws+prod@example.com
          externalName: "333333333333"
          forProvider:
            name: Acme Prod          # the account name in AWS
            tags:                    # the exact tags
              Environment: prod

  delegatedAdministrators:
    - servicePrincipal: ipam.amazonaws.com
      accountRef:
        name: prod
    - servicePrincipal: guardduty.amazonaws.com
      accountId: "555555555555"      # an account not declared here

  policies:
    - name: deny-leave               # a key
      externalName: p-abcd1234
      type: SERVICE_CONTROL_POLICY
      content: '{"Version":"2012-10-17","Statement":[{"Effect":"Deny","Action":"organizations:LeaveOrganization","Resource":"*"}]}'
      forProvider:
        name: Deny leaving           # the policy name in AWS
        description: ""
        tags: {}
      attachments:
        root: true
        organizationalUnits: [Workloads/Prod-EU]
        accounts: [prod]
        targetIds: ["555555555555"]  # a root, OU or account not declared here
```

`forProvider` on an OU overrides any field of the OrganizationalUnit resource; on an
account it is passed to the Account composite, which overrides any field of the
organizations Account resource. In both, `tags` replaces the whole tag set instead of
merging into the defaults. Without `forProvider`, names and tags are written as before.
See `examples/organizations/scan-import.yaml`.

### Policies

`policies` declares organization policies (service control policies and the other policy
types) and what each is attached to. It works for new policies as well as existing ones:

```yaml
spec:
  organization:
    enabledPolicyTypes: [SERVICE_CONTROL_POLICY]   # a type must be enabled to be attached
  policies:
    - name: deny-leave
      content: '{"Version":"2012-10-17","Statement":[{"Effect":"Deny","Action":"organizations:LeaveOrganization","Resource":"*"}]}'
      attachments:
        organizationalUnits: [Workloads]
```

- `name` is a key: it names the resources and is the policy's name in AWS unless
  `forProvider.name` states another. `type` defaults to `SERVICE_CONTROL_POLICY`.
- `content` is the policy document as JSON text. The provider compares it with AWS by
  meaning (whitespace and key order do not count).
- `attachments` lists targets: `root: true`, `organizationalUnits` (paths), `accounts`
  (names of accounts declared here) and `targetIds` (any root, OU or account ID).
- Policies and attachments are rendered once the organization root is observed. An
  attachment needs two IDs, the policy's and the target's: stated as `externalName` they
  are known at once, otherwise as soon as the policy, OU or account has been created.
- A policy and its attachments share `policies[].managementPolicies`.
- AWS-managed policies (`p-FullAWSAccess`) are not meant to be listed: AWS attaches them
  itself, and the provider warns that an AWS-managed policy cannot be imported.

## Status

The Organization exposes IDs needed by other resources:

```yaml
status:
  ready: true
  organizationId: o-abc123xyz
  managementAccountId: "000000000000"
  rootId: r-abc1
  organizationalUnits:
    Security: ou-abc1-security
    Infrastructure: ou-abc1-infra
    Workloads/Prod: ou-abc1-prod
  accounts:
    - name: acme-security
      id: "111111111111"
      ready: true
      adminRoleArn: arn:aws:iam::111111111111:role/OrganizationAccountAccessRole
```

## Accessing Member Accounts

When accounts are created via Organizations, AWS creates `OrganizationAccountAccessRole` in each account. Create ProviderConfigs that assume this role:

```yaml
apiVersion: aws.m.upbound.io/v1beta1
kind: ProviderConfig
metadata:
  name: acme-prod
spec:
  assumeRoleChain:
    - roleARN: arn:aws:iam::222222222222:role/OrganizationAccountAccessRole
  credentials:
    source: PodIdentity
```

## Development

```bash
make render               # Render default example
make test                 # Run tests
make validate             # Validate compositions
make e2e                  # E2E tests
```

## License

Apache-2.0
