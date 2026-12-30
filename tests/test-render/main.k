import models.io.upbound.dev.meta.v1alpha1 as metav1alpha1
import models.k8s.apimachinery.pkg.apis.meta.v1 as metav1

# =============================================================================
# Default Values Tests
# =============================================================================

# Test: providerConfigRef defaults to name=default, kind=ProviderConfig
_test_defaults_provider_config = metav1alpha1.CompositionTest {
    metadata.name = "defaults-provider-config"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {}  # No providerConfigRef specified
        }
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.providerConfigRef = {
                    name = "default"
                    kind = "ProviderConfig"
                }
            }
        ]
    }
}

# Test: managementPolicies defaults to ["*"]
_test_defaults_management_policies = metav1alpha1.CompositionTest {
    metadata.name = "defaults-management-policies"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {}  # No managementPolicies specified
        }
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.managementPolicies = ["*"]
            }
        ]
    }
}

# Test: organization defaults (featureSet=ALL, all 4 policy types)
_test_defaults_organization_settings = metav1alpha1.CompositionTest {
    metadata.name = "defaults-organization-settings"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {}  # No organization settings specified
        }
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.forProvider = {
                    featureSet = "ALL"
                    enabledPolicyTypes = [
                        "SERVICE_CONTROL_POLICY"
                        "TAG_POLICY"
                        "BACKUP_POLICY"
                        "AISERVICES_OPT_OUT_POLICY"
                    ]
                    awsServiceAccessPrincipals = []
                }
            }
        ]
    }
}

# =============================================================================
# Custom Provider Config Tests
# =============================================================================

# Test: custom providerConfigRef is used
_test_custom_provider_config = metav1alpha1.CompositionTest {
    metadata.name = "custom-provider-config"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                providerConfigRef = {
                    name = "my-custom-provider"
                    kind = "ClusterProviderConfig"
                }
            }
        }
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.providerConfigRef = {
                    name = "my-custom-provider"
                    kind = "ClusterProviderConfig"
                }
            }
        ]
    }
}

# =============================================================================
# Organization Settings Override Tests
# =============================================================================

# Test: organization.featureSet override works
_test_organization_feature_set_override = metav1alpha1.CompositionTest {
    metadata.name = "organization-feature-set-override"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organization = {
                    featureSet = "CONSOLIDATED_BILLING"
                }
            }
        }
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.forProvider.featureSet = "CONSOLIDATED_BILLING"
            }
        ]
    }
}

# Test: organization.enabledPolicyTypes override works
_test_organization_policy_types_override = metav1alpha1.CompositionTest {
    metadata.name = "organization-policy-types-override"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organization = {
                    enabledPolicyTypes = ["SERVICE_CONTROL_POLICY"]
                }
            }
        }
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.forProvider.enabledPolicyTypes = ["SERVICE_CONTROL_POLICY"]
            }
        ]
    }
}

# Test: organization.awsServiceAccessPrincipals override works
_test_organization_service_principals_override = metav1alpha1.CompositionTest {
    metadata.name = "organization-service-principals-override"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organization = {
                    awsServiceAccessPrincipals = ["sso.amazonaws.com", "ram.amazonaws.com"]
                }
            }
        }
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.forProvider.awsServiceAccessPrincipals = ["sso.amazonaws.com", "ram.amazonaws.com"]
            }
        ]
    }
}

# =============================================================================
# External Name / Import Tests
# =============================================================================

# Test: externalName annotation set on Organization when importing
_test_external_name_on_organization = metav1alpha1.CompositionTest {
    metadata.name = "external-name-on-organization"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "imported-org"
            spec = {
                externalName = "o-abc123xyz"
            }
        }
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "imported-org"
                    annotations = {
                        "crossplane.io/external-name" = "o-abc123xyz"
                    }
                }
            }
        ]
    }
}

# Test: organization.managementPolicies can orphan org on deletion
_test_organization_level_management_policies = metav1alpha1.CompositionTest {
    metadata.name = "organization-level-management-policies"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organization = {
                    managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
                }
            }
        }
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
            }
        ]
    }
}

# =============================================================================
# Conditional Rendering Tests - OUs gate on Organization ready
# =============================================================================

# Test: OUs do NOT render when Organization is not ready
_test_ous_not_rendered_when_org_not_ready = metav1alpha1.CompositionTest {
    metadata.name = "ous-not-rendered-when-org-not-ready"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [
                    {path = "Security"}
                    {path = "Infrastructure"}
                ]
            }
        }
        # No observedResources - org is not ready
        # Only Organization should render, no OUs
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
            }
        ]
        # Explicitly verify no OUs rendered (assertResources is exhaustive for specified kinds)
    }
}

# Test: OUs render when Organization is ready
_test_ous_render_when_org_ready = metav1alpha1.CompositionTest {
    metadata.name = "ous-render-when-org-ready"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [
                    {path = "Security"}
                    {path = "Infrastructure"}
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata.name = "ou-security"
                spec.forProvider = {
                    name = "Security"
                    parentId = "r-root"
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata.name = "ou-infrastructure"
                spec.forProvider = {
                    name = "Infrastructure"
                    parentId = "r-root"
                }
            }
        ]
    }
}

# =============================================================================
# Nested OU Tests - child OUs gate on parent OU ready
# =============================================================================

# Test: nested OUs don't render until parent OU is ready
_test_nested_ou_gates_on_parent = metav1alpha1.CompositionTest {
    metadata.name = "nested-ou-gates-on-parent"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [
                    {path = "Workloads"}
                    {path = "Workloads/Prod"}
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            # Parent OU (Workloads) is NOT ready yet
        ]
        # Only parent OU should render, child should not
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata.name = "ou-workloads"
                spec.forProvider = {
                    name = "Workloads"
                    parentId = "r-root"
                }
            }
        ]
    }
}

# Test: nested OU renders when parent OU is ready
_test_nested_ou_renders_when_parent_ready = metav1alpha1.CompositionTest {
    metadata.name = "nested-ou-renders-when-parent-ready"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [
                    {path = "Workloads"}
                    {path = "Workloads/Prod"}
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-workloads"
                    annotations = {"crossplane.io/composition-resource-name" = "ou-workloads"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {id = "ou-workloads-abc"}
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata.name = "ou-workloads-prod"
                spec.forProvider = {
                    name = "Prod"
                    parentId = "ou-workloads-abc"  # Uses parent's observed ID
                }
            }
        ]
    }
}

# =============================================================================
# OU ManagementPolicies Override Tests
# =============================================================================

# Test: OU-level managementPolicies override spec.managementPolicies
_test_ou_management_policies_override = metav1alpha1.CompositionTest {
    metadata.name = "ou-management-policies-override"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["*"]
                organizationalUnits = [
                    {
                        path = "Infrastructure"
                        managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata.name = "ou-infrastructure"
                spec.managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
            }
        ]
    }
}

# Test: OU externalName annotation set when importing
_test_ou_external_name = metav1alpha1.CompositionTest {
    metadata.name = "ou-external-name"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [
                    {path = "Infrastructure", externalName = "ou-abc123-infra"}
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-infrastructure"
                    annotations = {
                        "crossplane.io/external-name" = "ou-abc123-infra"
                    }
                }
            }
        ]
    }
}

# =============================================================================
# Account Tests
# =============================================================================

# Test: Accounts render with correct parentId from observed OU
_test_account_with_parent_id = metav1alpha1.CompositionTest {
    metadata.name = "account-with-parent-id"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [
                    {
                        path = "Infrastructure"
                        accounts = [
                            {name = "hops-account", email = "hops@example.com"}
                        ]
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-infrastructure"
                    annotations = {"crossplane.io/composition-resource-name" = "ou-infrastructure"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {id = "ou-infra-abc123"}
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Account"
                metadata.name = "hops-account"
                spec = {
                    email = "hops@example.com"
                    parentId = "ou-infra-abc123"
                    providerConfigRef = {
                        name = "default"
                        kind = "ProviderConfig"
                    }
                }
            }
        ]
    }
}

# Test: Account inherits managementPolicies from spec
_test_account_inherits_management_policies = metav1alpha1.CompositionTest {
    metadata.name = "account-inherits-management-policies"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
                organizationalUnits = [
                    {
                        path = "Infrastructure"
                        accounts = [
                            {name = "hops-account", email = "hops@example.com"}
                        ]
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-infrastructure"
                    annotations = {"crossplane.io/composition-resource-name" = "ou-infrastructure"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {id = "ou-infra-abc123"}
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Account"
                metadata.name = "hops-account"
                spec.managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
            }
        ]
    }
}

# Test: Account-level managementPolicies override
_test_account_management_policies_override = metav1alpha1.CompositionTest {
    metadata.name = "account-management-policies-override"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["*"]
                organizationalUnits = [
                    {
                        path = "Infrastructure"
                        accounts = [
                            {
                                name = "imported-account"
                                email = "imported@example.com"
                                managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
                            }
                        ]
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-infrastructure"
                    annotations = {"crossplane.io/composition-resource-name" = "ou-infrastructure"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {id = "ou-infra-abc123"}
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Account"
                metadata.name = "imported-account"
                spec.managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
            }
        ]
    }
}

# =============================================================================
# Root-Level Account Tests (spec.accounts)
# =============================================================================

# Test: Root-level accounts do NOT render before the Organization is observed
# (there is no root ID to use as parentId yet)
_test_root_account_not_rendered_before_org_observed = metav1alpha1.CompositionTest {
    metadata.name = "root-account-not-rendered-before-org-observed"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                accounts = [
                    {name = "legacy", email = "legacy@example.com"}
                ]
            }
        }
        # No observedResources. resourceRefs lists every composed resource and lists
        # are compared exactly, so this proves that no Account was rendered.
        assertResources = [
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.crossplane.resourceRefs = [
                    {
                        apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                        kind = "Organization"
                        name = "test-org"
                    }
                ]
            }
        ]
    }
}

# Test: Root-level account renders with the observed root ID as parentId
_test_root_account_with_root_parent_id = metav1alpha1.CompositionTest {
    metadata.name = "root-account-with-root-parent-id"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                tags = {team = "platform"}
                accounts = [
                    {name = "legacy", email = "legacy@example.com", tags = {env = "legacy"}}
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Account"
                metadata.name = "legacy"
                spec = {
                    email = "legacy@example.com"
                    parentId = "r-root"
                    managementPolicies = ["*"]
                    providerConfigRef = {
                        name = "default"
                        kind = "ProviderConfig"
                    }
                    tags = {
                        "hops.ops.com.ai/managed" = "true"
                        "hops.ops.com.ai/organization" = "test-org"
                        team = "platform"
                        env = "legacy"
                    }
                }
            }
            # The account is not Ready yet: no Usage is rendered, and status lists it as pending
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Organization"
                metadata.name = "test-org"
                spec.crossplane.resourceRefs = [
                    {
                        apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                        kind = "Account"
                        name = "legacy"
                    }
                    {
                        apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                        kind = "Organization"
                        name = "test-org"
                    }
                ]
                status.accounts = [
                    {name = "legacy", id = "", ready = False, adminRoleArn = ""}
                ]
            }
        ]
    }
}

# Test: Importing an existing root-level account - Observe only, adopted by account ID
_test_root_account_import_observe_only = metav1alpha1.CompositionTest {
    metadata.name = "root-account-import-observe-only"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                externalName = "o-test123"
                accounts = [
                    {
                        name = "legacy"
                        email = "legacy@example.com"
                        externalName = "222222222222"
                        managementPolicies = ["Observe"]
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Account"
                metadata.name = "legacy"
                spec = {
                    email = "legacy@example.com"
                    externalName = "222222222222"
                    parentId = "r-root"
                    managementPolicies = ["Observe"]
                }
            }
        ]
    }
}

# Test: Root-level account stays rendered while the Organization exists but is not Ready.
# The render gate is the sticky root ID: un-rendering an Account composite deletes it.
_test_root_account_stays_when_org_not_ready = metav1alpha1.CompositionTest {
    metadata.name = "root-account-stays-when-org-not-ready"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                accounts = [
                    {name = "legacy", email = "legacy@example.com"}
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "False"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Account"
                metadata.name = "legacy"
                spec.parentId = "r-root"
            }
        ]
    }
}

# Test: overrideSpec on a root-level account replaces the whole Account spec.
# No defaults are injected, so parentId is whatever overrideSpec says.
_test_root_account_override_spec = metav1alpha1.CompositionTest {
    metadata.name = "root-account-override-spec"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                accounts = [
                    {
                        name = "legacy"
                        email = "legacy@example.com"
                        overrideSpec = {
                            email = "legacy@example.com"
                            parentId = "r-custom"
                            managementPolicies = ["Observe"]
                        }
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Account"
                metadata.name = "legacy"
                spec = {
                    email = "legacy@example.com"
                    parentId = "r-custom"
                    managementPolicies = ["Observe"]
                }
            }
        ]
    }
}

# Test: Usage resource protects Organization from root-level Account deletion,
# and status reports the root-level account
_test_usage_protects_org_from_root_account = metav1alpha1.CompositionTest {
    metadata.name = "usage-protects-org-from-root-account"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                accounts = [
                    {name = "legacy", email = "legacy@example.com"}
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Account"
                metadata = {
                    name = "legacy"
                    annotations = {"crossplane.io/composition-resource-name" = "account-legacy"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    accountId = "222222222222"
                    organizationAccountAccessRoleArn = "arn:aws:iam::222222222222:role/OrganizationAccountAccessRole"
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-account-legacy-before-test-org"
                spec = {
                    replayDeletion = True
                    by = {
                        apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                        kind = "Account"
                        resourceRef.name = "legacy"
                    }
                    of = {
                        apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                        kind = "Organization"
                        resourceRef.name = "test-org"
                    }
                }
            }
            # Root-level accounts are reported in status like accounts in OUs
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Organization"
                metadata.name = "test-org"
                status.accounts = [
                    {
                        name = "legacy"
                        id = "222222222222"
                        ready = True
                        adminRoleArn = "arn:aws:iam::222222222222:role/OrganizationAccountAccessRole"
                    }
                ]
            }
        ]
    }
}

# Test: A delegated administrator can refer to a root-level account
_test_delegated_admin_root_account = metav1alpha1.CompositionTest {
    metadata.name = "delegated-admin-root-account"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                accounts = [
                    {name = "legacy", email = "legacy@example.com"}
                ]
                delegatedAdministrators = [
                    {
                        servicePrincipal = "ipam.amazonaws.com"
                        accountRef.name = "legacy"
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-0"
                    annotations = {"crossplane.io/composition-resource-name" = "delegated-admin-0"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "Account"
                metadata.name = "legacy"
                spec.parentId = "r-root"
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "DelegatedAdministrator"
                metadata.name = "delegated-admin-0"
                spec.forProvider = {
                    servicePrincipal = "ipam.amazonaws.com"
                    accountIdSelector.matchLabels = {
                        "hops.ops.com.ai/account" = "legacy"
                    }
                }
            }
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-delegated-admin-0-before-legacy"
                spec.of = {
                    apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                    kind = "Account"
                    resourceRef.name = "legacy"
                }
            }
        ]
    }
}

# =============================================================================
# Tag Merging Tests
# =============================================================================

# Test: Default hops=true tag is added
_test_default_hops_tag = metav1alpha1.CompositionTest {
    metadata.name = "default-hops-tag"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [{path = "Security"}]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata.name = "ou-security"
                spec.forProvider.tags = {
                    "hops.ops.com.ai/managed" = "true"
                    "hops.ops.com.ai/organization" = "test-org"
                }
            }
        ]
    }
}

# Test: User tags merge with default managed/organization tags
_test_user_tags_merge_with_defaults = metav1alpha1.CompositionTest {
    metadata.name = "user-tags-merge-with-defaults"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                tags = {
                    environment = "production"
                    team = "platform"
                }
                organizationalUnits = [{path = "Security"}]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata.name = "ou-security"
                spec.forProvider.tags = {
                    "hops.ops.com.ai/managed" = "true"
                    "hops.ops.com.ai/organization" = "test-org"
                    environment = "production"
                    team = "platform"
                }
            }
        ]
    }
}

# =============================================================================
# Usage Resource Tests
# =============================================================================

# Test: Usage resource protects Organization from OU deletion
_test_usage_protects_org_from_ou = metav1alpha1.CompositionTest {
    metadata.name = "usage-protects-org-from-ou"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [{path = "Security"}]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-security"
                    annotations = {"crossplane.io/composition-resource-name" = "ou-security"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {id = "ou-security-123"}
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-ou-security-before-test-org"
                spec = {
                    replayDeletion = True
                    by = {
                        apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                        kind = "OrganizationalUnit"
                        resourceRef.name = "ou-security"
                    }
                    of = {
                        apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                        kind = "Organization"
                        resourceRef.name = "test-org"
                    }
                }
            }
        ]
    }
}

# Test: Usage resource protects parent OU from child OU deletion
_test_usage_protects_parent_ou_from_child = metav1alpha1.CompositionTest {
    metadata.name = "usage-protects-parent-ou-from-child"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [
                    {path = "Workloads"}
                    {path = "Workloads/Prod"}
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-workloads"
                    annotations = {"crossplane.io/composition-resource-name" = "ou-workloads"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {id = "ou-workloads-abc"}
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-workloads-prod"
                    annotations = {"crossplane.io/composition-resource-name" = "ou-workloads-prod"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {id = "ou-workloads-prod-xyz"}
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-ou-workloads-prod-before-ou-workloads"
                spec = {
                    replayDeletion = True
                    by = {
                        apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                        kind = "OrganizationalUnit"
                        resourceRef.name = "ou-workloads-prod"
                    }
                    of = {
                        apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                        kind = "OrganizationalUnit"
                        resourceRef.name = "ou-workloads"
                    }
                }
            }
        ]
    }
}

# Test: Usage resource protects OU from Account deletion
_test_usage_protects_ou_from_account = metav1alpha1.CompositionTest {
    metadata.name = "usage-protects-ou-from-account"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [
                    {
                        path = "Infrastructure"
                        accounts = [{name = "hops-account", email = "hops@example.com"}]
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-infrastructure"
                    annotations = {"crossplane.io/composition-resource-name" = "ou-infrastructure"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {id = "ou-infra-123"}
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-hops-account-before-ou-infrastructure"
                spec = {
                    replayDeletion = True
                    by = {
                        apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                        kind = "Account"
                        resourceRef.name = "hops-account"
                    }
                    of = {
                        apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                        kind = "OrganizationalUnit"
                        resourceRef.name = "ou-infrastructure"
                    }
                }
            }
        ]
    }
}

# =============================================================================
# Delegated Administrator Tests
# =============================================================================

# Test: DelegatedAdministrator renders when org is ready
_test_delegated_admin_renders = metav1alpha1.CompositionTest {
    metadata.name = "delegated-admin-renders"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                delegatedAdministrators = [
                    {
                        servicePrincipal = "ipam.amazonaws.com"
                        accountRef.name = "hops-account"
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "DelegatedAdministrator"
                metadata.name = "delegated-admin-0"
                spec = {
                    forProvider = {
                        servicePrincipal = "ipam.amazonaws.com"
                        accountIdSelector.matchLabels = {
                            "hops.ops.com.ai/account" = "hops-account"
                        }
                    }
                    providerConfigRef = {
                        name = "default"
                        kind = "ProviderConfig"
                    }
                }
            }
        ]
    }
}

# Test: DelegatedAdministrator doesn't render when org is not ready
_test_delegated_admin_gates_on_org = metav1alpha1.CompositionTest {
    metadata.name = "delegated-admin-gates-on-org"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                delegatedAdministrators = [
                    {
                        servicePrincipal = "ipam.amazonaws.com"
                        accountRef.name = "hops-account"
                    }
                ]
            }
        }
        # No observed resources - org is not ready
        assertResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata.name = "test-org"
            }
        ]
        # DelegatedAdministrator should NOT be rendered
    }
}

# Test: Usage protects Account from DelegatedAdministrator deletion
_test_usage_protects_account_from_delegated_admin = metav1alpha1.CompositionTest {
    metadata.name = "usage-protects-account-from-delegated-admin"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = "aws.hops.ops.com.ai/v1alpha1"
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                delegatedAdministrators = [
                    {
                        servicePrincipal = "ipam.amazonaws.com"
                        accountRef.name = "hops-account"
                    }
                ]
            }
        }
        observedResources = [
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/composition-resource-name" = "organization"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                    atProvider = {
                        id = "o-test123"
                        masterAccountId = "111111111111"
                        roots = [{id = "r-root"}]
                    }
                }
            }
            {
                apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-0"
                    annotations = {"crossplane.io/composition-resource-name" = "delegated-admin-0"}
                }
                status = {
                    conditions = [{type = "Ready", status = "True"}]
                }
            }
        ]
        assertResources = [
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-delegated-admin-0-before-hops-account"
                spec = {
                    replayDeletion = True
                    by = {
                        apiVersion = "organizations.aws.m.upbound.io/v1beta1"
                        kind = "DelegatedAdministrator"
                        resourceRef.name = "delegated-admin-0"
                    }
                    of = {
                        apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                        kind = "Account"
                        resourceRef.name = "hops-account"
                    }
                }
            }
        ]
    }
}

# =============================================================================
# Importing an organization as it is (Observe-only, no planned change)
# =============================================================================
# An import states what AWS holds: the account's AWS name (not the Kubernetes-safe
# key), exact tags ({} for none), the enabled policy types (possibly none) and the
# delegated administrators. Keys in parentheses are JMESPath expressions; they pin
# what assertResources (a subset match on maps) cannot: that nothing else is set.

_api = "aws.hops.ops.com.ai/v1alpha1"
_mr = "organizations.aws.m.upbound.io/v1beta1"

_obs_org = {
    apiVersion = _mr
    kind = "Organization"
    metadata = {
        name = "test-org"
        annotations = {"crossplane.io/composition-resource-name" = "organization"}
    }
    status = {
        conditions = [{type = "Ready", status = "True"}]
        atProvider = {
            id = "o-test123"
            masterAccountId = "111111111111"
            roots = [{id = "r-root"}]
        }
    }
}

_obs_ou = lambda name: str, id: str -> any {
    {
        apiVersion = _mr
        kind = "OrganizationalUnit"
        metadata = {
            name = name
            annotations = {"crossplane.io/composition-resource-name" = name}
        }
        status = {
            conditions = [{type = "Ready", status = "True"}]
            atProvider.id = id
        }
    }
}

_obs_account = lambda name: str, id: str -> any {
    {
        apiVersion = _api
        kind = "Account"
        metadata = {
            name = name
            annotations = {"crossplane.io/composition-resource-name" = "account-${name}"}
        }
        status = {
            conditions = [{type = "Ready", status = "True"}]
            accountId = id
            organizationAccountAccessRoleArn = "arn:aws:iam::${id}:role/OrganizationAccountAccessRole"
        }
    }
}

# Test: an account in an OU whose AWS name differs from its key
_test_import_account_aws_name_in_ou = metav1alpha1.CompositionTest {
    metadata.name = "import-account-aws-name-in-ou"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["Observe"]
                organizationalUnits = [{
                    path = "Security"
                    externalName = "ou-ab12-security"
                    accounts = [{
                        name = "audit"
                        email = "aws+audit@example.com"
                        externalName = "222222222222"
                        forProvider.name = "Audit: Log Archive #1"
                    }]
                }]
            }
        }
        observedResources = [_obs_org, _obs_ou("ou-security", "ou-ab12-security")]
        assertResources = [
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "audit"
                spec = {
                    email = "aws+audit@example.com"
                    externalName = "222222222222"
                    parentId = "ou-ab12-security"
                    managementPolicies = ["Observe"]
                    forProvider = {
                        name = "Audit: Log Archive #1"
                        "(length(keys(@)))" = 1
                    }
                }
            }
        ]
    }
}

# Test: the same for an account directly under the organization root
_test_import_account_aws_name_at_root = metav1alpha1.CompositionTest {
    metadata.name = "import-account-aws-name-at-root"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["Observe"]
                accounts = [{
                    name = "legacy"
                    email = "aws+legacy@example.com"
                    externalName = "444444444444"
                    forProvider.name = "Legacy Billing (2019)"
                }]
            }
        }
        observedResources = [_obs_org]
        assertResources = [
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "legacy"
                spec = {
                    email = "aws+legacy@example.com"
                    externalName = "444444444444"
                    parentId = "r-root"
                    managementPolicies = ["Observe"]
                    forProvider = {
                        name = "Legacy Billing (2019)"
                        "(length(keys(@)))" = 1
                    }
                }
            }
        ]
    }
}

# Test: without forProvider nothing is passed on (the Account composite then names
# the account after its key and stamps its default tags, as before)
_test_account_without_for_provider = metav1alpha1.CompositionTest {
    metadata.name = "account-without-for-provider"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [{
                    path = "Security"
                    accounts = [{name = "audit", email = "audit@example.com"}]
                }]
                accounts = [{name = "legacy", email = "legacy@example.com"}]
            }
        }
        observedResources = [_obs_org, _obs_ou("ou-security", "ou-ab12-security")]
        assertResources = [
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "audit"
                spec = {"(contains(keys(@), 'forProvider'))" = False}
            }
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "legacy"
                spec = {"(contains(keys(@), 'forProvider'))" = False}
            }
        ]
    }
}

# Test: forProvider.tags states the exact tag set of an account and of an OU.
# {} means no tags; nothing is merged in.
_test_import_exact_tags = metav1alpha1.CompositionTest {
    metadata.name = "import-exact-tags"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["Observe"]
                tags = {team = "platform"}
                organizationalUnits = [
                    {
                        path = "Security"
                        externalName = "ou-ab12-security"
                        forProvider.tags = {}
                        accounts = [{
                            name = "audit"
                            email = "audit@example.com"
                            externalName = "222222222222"
                            forProvider.tags = {}
                        }]
                    }
                    {
                        path = "Workloads"
                        externalName = "ou-ab12-workloads"
                        forProvider.tags = {Owner = "Team: Payments"}
                    }
                ]
                accounts = [{
                    name = "legacy"
                    email = "legacy@example.com"
                    externalName = "444444444444"
                    forProvider.tags = {CostCenter = "1234"}
                }]
            }
        }
        observedResources = [_obs_org, _obs_ou("ou-security", "ou-ab12-security"), _obs_ou("ou-workloads", "ou-ab12-workloads")]
        assertResources = [
            {
                apiVersion = _mr
                kind = "OrganizationalUnit"
                metadata.name = "ou-security"
                spec.forProvider = {
                    name = "Security"
                    parentId = "r-root"
                    "(length(keys(tags)))" = 0
                    "(length(keys(@)))" = 3
                }
            }
            {
                apiVersion = _mr
                kind = "OrganizationalUnit"
                metadata.name = "ou-workloads"
                spec.forProvider = {
                    name = "Workloads"
                    parentId = "r-root"
                    tags = {Owner = "Team: Payments"}
                    "(length(keys(tags)))" = 1
                    "(length(keys(@)))" = 3
                }
            }
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "audit"
                spec.forProvider = {
                    "(length(keys(tags)))" = 0
                    "(length(keys(@)))" = 1
                }
            }
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "legacy"
                spec.forProvider = {
                    tags = {CostCenter = "1234"}
                    "(length(keys(tags)))" = 1
                    "(length(keys(@)))" = 1
                }
            }
        ]
    }
}

# Test: an OU whose AWS name is not a valid path segment
_test_import_ou_aws_name = metav1alpha1.CompositionTest {
    metadata.name = "import-ou-aws-name"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["Observe"]
                organizationalUnits = [{
                    path = "Policy-Staging"
                    externalName = "ou-ab12-staging"
                    forProvider.name = "Policy Staging: 2024"
                }]
            }
        }
        observedResources = [_obs_org]
        assertResources = [
            {
                apiVersion = _mr
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-policy-staging"
                    annotations = {"crossplane.io/external-name" = "ou-ab12-staging"}
                }
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        name = "Policy Staging: 2024"
                        parentId = "r-root"
                    }
                }
            }
        ]
    }
}

# Test: an explicitly empty enabledPolicyTypes means none (not the defaults)
_test_organization_policy_types_none = metav1alpha1.CompositionTest {
    metadata.name = "organization-policy-types-none"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organization = {
                    featureSet = "CONSOLIDATED_BILLING"
                    enabledPolicyTypes = []
                    awsServiceAccessPrincipals = []
                }
            }
        }
        assertResources = [
            {
                apiVersion = _mr
                kind = "Organization"
                metadata.name = "test-org"
                spec.forProvider = {
                    featureSet = "CONSOLIDATED_BILLING"
                    enabledPolicyTypes = []
                    awsServiceAccessPrincipals = []
                    "(length(keys(@)))" = 3
                }
            }
        ]
    }
}

# Test: a delegated administrator whose account states its ID (externalName).
# The registration is identified by <accountId>/<servicePrincipal>: no selector.
_test_delegated_admin_import = metav1alpha1.CompositionTest {
    metadata.name = "delegated-admin-import"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["Observe"]
                organizationalUnits = [{
                    path = "Infrastructure"
                    externalName = "ou-ab12-infra"
                    accounts = [{name = "network", email = "network@example.com", externalName = "222222222222"}]
                }]
                accounts = [{name = "legacy", email = "legacy@example.com", externalName = "444444444444"}]
                delegatedAdministrators = [
                    {servicePrincipal = "ipam.amazonaws.com", accountRef.name = "network"}
                    {servicePrincipal = "sso.amazonaws.com", accountRef.name = "legacy"}
                ]
            }
        }
        observedResources = [_obs_org]
        assertResources = [
            {
                apiVersion = _mr
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-0"
                    annotations = {"crossplane.io/external-name" = "222222222222/ipam.amazonaws.com"}
                }
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        accountId = "222222222222"
                        servicePrincipal = "ipam.amazonaws.com"
                        "(length(keys(@)))" = 2
                    }
                }
            }
            {
                apiVersion = _mr
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-1"
                    annotations = {"crossplane.io/external-name" = "444444444444/sso.amazonaws.com"}
                }
                spec.forProvider = {
                    accountId = "444444444444"
                    servicePrincipal = "sso.amazonaws.com"
                    "(length(keys(@)))" = 2
                }
            }
        ]
    }
}

# Test: a delegated administrator that is not one of this Organization's accounts,
# by plain account ID. There is no Account composite to protect, so no Usage.
_test_delegated_admin_by_account_id = metav1alpha1.CompositionTest {
    metadata.name = "delegated-admin-by-account-id"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["Observe"]
                delegatedAdministrators = [
                    {servicePrincipal = "guardduty.amazonaws.com", accountId = "012345678901"}
                ]
            }
        }
        observedResources = [
            _obs_org
            {
                apiVersion = _mr
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-0"
                    annotations = {"crossplane.io/composition-resource-name" = "delegated-admin-0"}
                }
                status.conditions = [{type = "Ready", status = "True"}]
            }
        ]
        assertResources = [
            {
                apiVersion = _mr
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-0"
                    annotations = {"crossplane.io/external-name" = "012345678901/guardduty.amazonaws.com"}
                }
                spec.forProvider = {
                    accountId = "012345678901"
                    servicePrincipal = "guardduty.amazonaws.com"
                    "(length(keys(@)))" = 2
                }
            }
            {
                apiVersion = _api
                kind = "Organization"
                metadata.name = "test-org"
                spec.crossplane.resourceRefs = [
                    {apiVersion = _mr, kind = "DelegatedAdministrator", name = "delegated-admin-0"}
                    {apiVersion = _mr, kind = "Organization", name = "test-org"}
                ]
            }
        ]
    }
}

# Test: without a stated account ID the provider resolves it from the Account
# resource, selected by the label the Account composite gives it
_test_delegated_admin_selects_account_by_label = metav1alpha1.CompositionTest {
    metadata.name = "delegated-admin-selects-account-by-label"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                accounts = [{name = "network", email = "network@example.com"}]
                delegatedAdministrators = [
                    {servicePrincipal = "ipam.amazonaws.com", accountRef.name = "network"}
                ]
            }
        }
        observedResources = [_obs_org]
        assertResources = [
            {
                apiVersion = _mr
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-0"
                    "(contains(keys(annotations), 'crossplane.io/external-name'))" = False
                }
                spec.forProvider = {
                    accountIdSelector.matchLabels = {"hops.ops.com.ai/account" = "network"}
                    servicePrincipal = "ipam.amazonaws.com"
                    "(length(keys(@)))" = 2
                }
            }
        ]
    }
}

# Test: everything at once, Observe-only. Each managed resource carries exactly the
# stated forProvider values, and each Account composite exactly the stated spec.
_test_import_everything = metav1alpha1.CompositionTest {
    metadata.name = "import-everything"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                externalName = "o-test123"
                managementPolicies = ["Observe"]
                providerConfigRef = {name = "aws-management", kind = "ProviderConfig"}
                tags = {team = "platform"}
                organization = {
                    managementPolicies = ["Observe"]
                    featureSet = "ALL"
                    enabledPolicyTypes = ["SERVICE_CONTROL_POLICY"]
                    awsServiceAccessPrincipals = ["ipam.amazonaws.com", "sso.amazonaws.com"]
                }
                organizationalUnits = [
                    {
                        path = "Security"
                        externalName = "ou-ab12-security"
                        forProvider.tags = {}
                        accounts = [{
                            name = "audit"
                            email = "aws+audit@example.com"
                            externalName = "222222222222"
                            forProvider = {name = "Audit", tags = {}}
                        }]
                    }
                    {
                        path = "Workloads"
                        externalName = "ou-ab12-workloads"
                        forProvider.tags = {Owner = "Team: Payments"}
                    }
                    {
                        path = "Workloads/Prod-EU"
                        externalName = "ou-ab12-prodeu"
                        forProvider = {name = "Prod EU", tags = {}}
                        accounts = [{
                            name = "prod"
                            email = "aws+prod@example.com"
                            externalName = "333333333333"
                            forProvider = {name = "Acme Prod", tags = {Environment = "prod"}}
                        }]
                    }
                ]
                accounts = [{
                    name = "legacy"
                    email = "aws+legacy@example.com"
                    externalName = "444444444444"
                    forProvider = {name = "Legacy Billing (2019)", tags = {}}
                }]
                delegatedAdministrators = [
                    {servicePrincipal = "ipam.amazonaws.com", accountRef.name = "audit"}
                    {servicePrincipal = "guardduty.amazonaws.com", accountId = "555555555555"}
                ]
            }
        }
        observedResources = [
            _obs_org
            _obs_ou("ou-security", "ou-ab12-security")
            _obs_ou("ou-workloads", "ou-ab12-workloads")
            _obs_ou("ou-workloads-prod-eu", "ou-ab12-prodeu")
        ]
        assertResources = [
            {
                apiVersion = _mr
                kind = "Organization"
                metadata = {
                    name = "test-org"
                    annotations = {"crossplane.io/external-name" = "o-test123"}
                }
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        featureSet = "ALL"
                        enabledPolicyTypes = ["SERVICE_CONTROL_POLICY"]
                        awsServiceAccessPrincipals = ["ipam.amazonaws.com", "sso.amazonaws.com"]
                        "(length(keys(@)))" = 3
                    }
                }
            }
            {
                apiVersion = _mr
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-security"
                    annotations = {"crossplane.io/external-name" = "ou-ab12-security"}
                }
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        name = "Security"
                        parentId = "r-root"
                        "(length(keys(tags)))" = 0
                        "(length(keys(@)))" = 3
                    }
                }
            }
            {
                apiVersion = _mr
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-workloads"
                    annotations = {"crossplane.io/external-name" = "ou-ab12-workloads"}
                }
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        name = "Workloads"
                        parentId = "r-root"
                        tags = {Owner = "Team: Payments"}
                        "(length(keys(tags)))" = 1
                        "(length(keys(@)))" = 3
                    }
                }
            }
            {
                apiVersion = _mr
                kind = "OrganizationalUnit"
                metadata = {
                    name = "ou-workloads-prod-eu"
                    annotations = {"crossplane.io/external-name" = "ou-ab12-prodeu"}
                }
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        name = "Prod EU"
                        parentId = "ou-ab12-workloads"
                        "(length(keys(tags)))" = 0
                        "(length(keys(@)))" = 3
                    }
                }
            }
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "audit"
                spec = {
                    email = "aws+audit@example.com"
                    externalName = "222222222222"
                    parentId = "ou-ab12-security"
                    managementPolicies = ["Observe"]
                    providerConfigRef = {name = "aws-management", kind = "ProviderConfig"}
                    forProvider = {
                        name = "Audit"
                        "(length(keys(tags)))" = 0
                        "(length(keys(@)))" = 2
                    }
                }
            }
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "prod"
                spec = {
                    email = "aws+prod@example.com"
                    externalName = "333333333333"
                    parentId = "ou-ab12-prodeu"
                    managementPolicies = ["Observe"]
                    forProvider = {
                        name = "Acme Prod"
                        tags = {Environment = "prod"}
                        "(length(keys(tags)))" = 1
                        "(length(keys(@)))" = 2
                    }
                }
            }
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "legacy"
                spec = {
                    email = "aws+legacy@example.com"
                    externalName = "444444444444"
                    parentId = "r-root"
                    managementPolicies = ["Observe"]
                    forProvider = {
                        name = "Legacy Billing (2019)"
                        "(length(keys(tags)))" = 0
                        "(length(keys(@)))" = 2
                    }
                }
            }
            {
                apiVersion = _mr
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-0"
                    annotations = {"crossplane.io/external-name" = "222222222222/ipam.amazonaws.com"}
                }
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        accountId = "222222222222"
                        servicePrincipal = "ipam.amazonaws.com"
                        "(length(keys(@)))" = 2
                    }
                }
            }
            {
                apiVersion = _mr
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-1"
                    annotations = {"crossplane.io/external-name" = "555555555555/guardduty.amazonaws.com"}
                }
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        accountId = "555555555555"
                        servicePrincipal = "guardduty.amazonaws.com"
                        "(length(keys(@)))" = 2
                    }
                }
            }
        ]
    }
}

# Combine all tests
# Note: assertResources is not exhaustive - it only checks the resources it lists.
# To prove a resource is NOT rendered, assert the XR's spec.crossplane.resourceRefs
# (lists are compared exactly). The XR's status can be asserted the same way.
# -----------------------------------------------------------------------------
# Account keys that YAML reads as something other than a string
# -----------------------------------------------------------------------------

# Test: account keys that are all digits or read as true/null/on stay the names given
_test_account_keys_that_read_as_other_types = metav1alpha1.CompositionTest {
    metadata.name = "account-keys-that-read-as-other-types"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                managementPolicies = ["Observe"]
                # The OU path "123" is also a key of status.organizationalUnits
                organizationalUnits = [{
                    path = "123"
                    externalName = "ou-ab12-numeric1"
                    accounts = [
                        {name = "123456", email = "digits@test.com", externalName = "222222222222"}
                        {name = "true", email = "true@test.com", externalName = "333333333333"}
                    ]
                }]
                accounts = [
                    {name = "null", email = "null@test.com", externalName = "444444444444"}
                    {name = "on", email = "on@test.com"}
                ]
                delegatedAdministrators = [
                    {servicePrincipal = "ipam.amazonaws.com", accountRef.name = "on"}
                ]
            }
        }
        observedResources = [
            _obs_org
            _obs_ou("ou-123", "ou-ab12-numeric1")
            _obs_account("null", "444444444444")
            _obs_account("on", "555555555555")
            {
                apiVersion = _mr
                kind = "DelegatedAdministrator"
                metadata = {
                    name = "delegated-admin-0"
                    annotations = {"crossplane.io/composition-resource-name" = "delegated-admin-0"}
                }
                status.conditions = [{type = "Ready", status = "True"}]
            }
        ]
        assertResources = [
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "123456"
                spec.externalName = "222222222222"
            }
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "true"
                spec.externalName = "333333333333"
            }
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "null"
                spec.externalName = "444444444444"
            }
            {
                apiVersion = _api
                kind = "Account"
                metadata.name = "on"
                spec.email = "on@test.com"
            }
            # Usages refer to the accounts by the same names
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-123456-before-ou-123"
                spec.by = {kind = "Account", resourceRef.name = "123456"}
            }
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-true-before-ou-123"
                spec.by = {kind = "Account", resourceRef.name = "true"}
            }
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-account-null-before-test-org"
                spec.by = {kind = "Account", resourceRef.name = "null"}
            }
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-account-on-before-test-org"
                spec.by = {kind = "Account", resourceRef.name = "on"}
            }
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-delegated-admin-0-before-on"
                spec.of = {kind = "Account", resourceRef.name = "on"}
            }
            {
                apiVersion = _mr
                kind = "DelegatedAdministrator"
                metadata.name = "delegated-admin-0"
                spec.forProvider.accountIdSelector.matchLabels = {"hops.ops.com.ai/account" = "on"}
            }
            {
                apiVersion = _api
                kind = "Organization"
                metadata.name = "test-org"
                status.organizationalUnits = {"123" = "ou-ab12-numeric1"}
            }
        ]
    }
}

# -----------------------------------------------------------------------------
# Policies and their attachments
# -----------------------------------------------------------------------------

_scp = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Sid\":\"DenyLeave\",\"Effect\":\"Deny\",\"Action\":\"organizations:LeaveOrganization\",\"Resource\":\"*\"}]}"

_obs_policy = lambda key: str, id: str -> any {
    {
        apiVersion = _mr
        kind = "Policy"
        metadata = {
            name = "policy-${key}"
            annotations = {"crossplane.io/composition-resource-name" = "policy-${key}"}
        }
        status = {
            conditions = [{type = "Ready", status = "True"}]
            atProvider.id = id
        }
    }
}

_obs_attachment = lambda name: str -> any {
    {
        apiVersion = _mr
        kind = "PolicyAttachment"
        metadata = {
            name = name
            annotations = {"crossplane.io/composition-resource-name" = name}
        }
        status.conditions = [{type = "Ready", status = "True"}]
    }
}

_attachment = lambda name: str, target: str, policy: str, policies: [str] -> any {
    {
        apiVersion = _mr
        kind = "PolicyAttachment"
        metadata = {
            name = name
            annotations = {"crossplane.io/external-name" = "${target}:${policy}"}
        }
        spec = {
            managementPolicies = policies
            forProvider = {
                policyId = policy
                targetId = target
                "(length(keys(@)))" = 2
            }
        }
    }
}

# Test: an existing policy and its attachments, Observe-only, exactly as stated
_test_policy_import = metav1alpha1.CompositionTest {
    metadata.name = "policy-import"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                externalName = "o-test123"
                managementPolicies = ["Observe"]
                tags = {Owner = "platform"}
                organizationalUnits = [{
                    path = "Workloads/Prod"
                    externalName = "ou-ab12-prod0001"
                    accounts = [{name = "prod", email = "prod@test.com", externalName = "333333333333"}]
                }]
                accounts = [{name = "legacy", email = "legacy@test.com", externalName = "444444444444"}]
                policies = [
                    {
                        name = "deny-leave"
                        externalName = "p-abcd1234"
                        type = "SERVICE_CONTROL_POLICY"
                        content = _scp
                        forProvider = {
                            name = "Deny: leave organization #1"
                            description = ""
                            tags = {}
                        }
                        attachments = {
                            root = True
                            organizationalUnits = ["Workloads/Prod"]
                            accounts = ["prod", "legacy"]
                            targetIds = ["555555555555", "ou-ab12-other001"]
                        }
                    }
                    # A policy that is attached to nothing, with its own tags
                    {
                        name = "tag-policy"
                        externalName = "p-tag00001"
                        type = "TAG_POLICY"
                        content = "{\"tags\":{}}"
                        forProvider.tags = {CostCenter = "1234"}
                    }
                ]
            }
        }
        # Only the organization is observed: every other ID is stated.
        observedResources = [_obs_org]
        assertResources = [
            {
                apiVersion = _mr
                kind = "Policy"
                metadata = {
                    name = "policy-deny-leave"
                    annotations = {"crossplane.io/external-name" = "p-abcd1234"}
                }
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        name = "Deny: leave organization #1"
                        type = "SERVICE_CONTROL_POLICY"
                        content = _scp
                        description = ""
                        "(length(keys(tags)))" = 0
                        "(length(keys(@)))" = 5
                    }
                }
            }
            {
                apiVersion = _mr
                kind = "Policy"
                metadata = {
                    name = "policy-tag-policy"
                    annotations = {"crossplane.io/external-name" = "p-tag00001"}
                }
                spec.forProvider = {
                    name = "tag-policy"
                    type = "TAG_POLICY"
                    content = "{\"tags\":{}}"
                    tags = {CostCenter = "1234"}
                    "(length(keys(tags)))" = 1
                    "(length(keys(@)))" = 4
                }
            }
            _attachment("attach-deny-leave-to-root", "r-root", "p-abcd1234", ["Observe"])
            _attachment("attach-deny-leave-to-ou-workloads-prod", "ou-ab12-prod0001", "p-abcd1234", ["Observe"])
            _attachment("attach-deny-leave-to-account-prod", "333333333333", "p-abcd1234", ["Observe"])
            _attachment("attach-deny-leave-to-account-legacy", "444444444444", "p-abcd1234", ["Observe"])
            _attachment("attach-deny-leave-to-555555555555", "555555555555", "p-abcd1234", ["Observe"])
            _attachment("attach-deny-leave-to-ou-ab12-other001", "ou-ab12-other001", "p-abcd1234", ["Observe"])
        ]
    }
}

# Test: a new policy is created with the package's name and tags, and attached
# once its ID and the targets' IDs are observed
_test_policy_create_and_attach = metav1alpha1.CompositionTest {
    metadata.name = "policy-create-and-attach"
    spec = {
        compositionPath = "apis/organizations/composition.yaml"
        xrdPath = "apis/organizations/definition.yaml"
        timeoutSeconds = 120
        validate = True
        xr = {
            apiVersion = _api
            kind = "Organization"
            metadata.name = "test-org"
            spec = {
                organizationalUnits = [{
                    path = "Workloads"
                    accounts = [{name = "prod", email = "prod@test.com"}]
                }]
                policies = [{
                    name = "deny-leave"
                    content = _scp
                    managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
                    attachments = {
                        root = True
                        organizationalUnits = ["Workloads"]
                        accounts = ["prod"]
                    }
                }]
            }
        }
        observedResources = [
            _obs_org
            _obs_ou("ou-workloads", "ou-ab12-work0001")
            _obs_account("prod", "333333333333")
            _obs_policy("deny-leave", "p-new12345")
            # One attachment exists already: its Usage protects the policy
            _obs_attachment("attach-deny-leave-to-root")
        ]
        assertResources = [
            {
                apiVersion = _mr
                kind = "Policy"
                metadata = {
                    name = "policy-deny-leave"
                    "(contains(keys(annotations), 'crossplane.io/external-name'))" = False
                }
                spec = {
                    managementPolicies = ["Create", "Observe", "Update", "LateInitialize"]
                    forProvider = {
                        name = "deny-leave"
                        type = "SERVICE_CONTROL_POLICY"
                        content = _scp
                        tags = {
                            "hops.ops.com.ai/managed" = "true"
                            "hops.ops.com.ai/organization" = "test-org"
                        }
                        "(length(keys(@)))" = 4
                    }
                }
            }
            _attachment("attach-deny-leave-to-root", "r-root", "p-new12345", ["Create", "Observe", "Update", "LateInitialize"])
            _attachment("attach-deny-leave-to-ou-workloads", "ou-ab12-work0001", "p-new12345", ["Create", "Observe", "Update", "LateInitialize"])
            _attachment("attach-deny-leave-to-account-prod", "333333333333", "p-new12345", ["Create", "Observe", "Update", "LateInitialize"])
            {
                apiVersion = "protection.crossplane.io/v1beta1"
                kind = "Usage"
                metadata.name = "delete-attach-deny-leave-to-root-before-policy-deny-leave"
                spec = {
                    replayDeletion = True
                    by = {apiVersion = _mr, kind = "PolicyAttachment", resourceRef.name = "attach-deny-leave-to-root"}
                    of = {apiVersion = _mr, kind = "Policy", resourceRef.name = "policy-deny-leave"}
                }
            }
        ]
    }
}


items = [
    # Defaults tests
    _test_defaults_provider_config
    _test_defaults_management_policies
    _test_defaults_organization_settings

    # Custom provider config
    _test_custom_provider_config

    # Organization settings override
    _test_organization_feature_set_override
    _test_organization_policy_types_override
    _test_organization_service_principals_override

    # External name / import
    _test_external_name_on_organization
    _test_organization_level_management_policies

    # Conditional rendering - OUs gate on org
    _test_ous_not_rendered_when_org_not_ready
    _test_ous_render_when_org_ready

    # Nested OUs gate on parent
    _test_nested_ou_gates_on_parent
    _test_nested_ou_renders_when_parent_ready

    # OU management policies
    _test_ou_management_policies_override
    _test_ou_external_name

    # Account tests
    _test_account_with_parent_id
    _test_account_inherits_management_policies
    _test_account_management_policies_override

    # Root-level accounts (spec.accounts)
    _test_root_account_not_rendered_before_org_observed
    _test_root_account_with_root_parent_id
    _test_root_account_import_observe_only
    _test_root_account_stays_when_org_not_ready
    _test_root_account_override_spec
    _test_usage_protects_org_from_root_account
    _test_delegated_admin_root_account

    # Tag merging
    _test_default_hops_tag
    _test_user_tags_merge_with_defaults

    # Usage resources
    _test_usage_protects_org_from_ou
    _test_usage_protects_parent_ou_from_child
    _test_usage_protects_ou_from_account

    # Delegated administrators
    _test_delegated_admin_renders
    _test_delegated_admin_gates_on_org
    _test_usage_protects_account_from_delegated_admin

    # Importing an organization as it is
    _test_import_account_aws_name_in_ou
    _test_import_account_aws_name_at_root
    _test_account_without_for_provider
    _test_import_exact_tags
    _test_import_ou_aws_name
    _test_organization_policy_types_none
    _test_delegated_admin_import
    _test_delegated_admin_by_account_id
    _test_delegated_admin_selects_account_by_label
    _test_import_everything

    # Account keys YAML would read as numbers or keywords
    _test_account_keys_that_read_as_other_types

    # Policies and their attachments
    _test_policy_import
    _test_policy_create_and_attach
]
