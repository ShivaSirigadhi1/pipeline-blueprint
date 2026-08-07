package kubernetes.admission

import rego.v1

# Test: deny missing CPU limit
test_deny_missing_cpu_limit if {
    deny_missing_cpu_limit with input as {
        "request": {
            "object": {
                "spec": {
                    "template": {
                        "spec": {
                            "containers": [{
                                "name": "test-container",
                                "resources": {
                                    "requests": {"cpu": "100m", "memory": "128Mi"},
                                    "limits": {"memory": "256Mi"},
                                },
                            }],
                        },
                    },
                },
            },
        },
    }
}

# Test: deny missing memory request
test_deny_missing_memory_request if {
    deny_missing_memory_request with input as {
        "request": {
            "object": {
                "spec": {
                    "template": {
                        "spec": {
                            "containers": [{
                                "name": "test-container",
                                "resources": {
                                    "requests": {"cpu": "100m"},
                                    "limits": {"cpu": "200m", "memory": "256Mi"},
                                },
                            }],
                        },
                    },
                },
            },
        },
    }
}

# Test: allow container with all resources
test_allow_full_resources if {
    not deny_missing_cpu_limit with input as {
        "request": {
            "object": {
                "spec": {
                    "template": {
                        "spec": {
                            "containers": [{
                                "name": "test-container",
                                "resources": {
                                    "requests": {"cpu": "250m", "memory": "256Mi"},
                                    "limits": {"cpu": "500m", "memory": "512Mi"},
                                },
                            }],
                        },
                    },
                },
            },
        },
    }
}

# Test: deny non-guaranteed QoS in production
test_deny_non_guaranteed_qos if {
    deny_non_guaranteed_qos with input as {
        "request": {
            "object": {
                "metadata": {"namespace": "blueprint-production"},
                "spec": {
                    "template": {
                        "spec": {
                            "containers": [{
                                "name": "test-container",
                                "resources": {
                                    "requests": {"cpu": "250m", "memory": "256Mi"},
                                    "limits": {"cpu": "500m", "memory": "512Mi"},
                                },
                            }],
                        },
                    },
                },
            },
        },
    }
}