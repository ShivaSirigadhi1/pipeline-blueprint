package kubernetes.admission

import rego.v1

# Test: deny privileged containers
test_deny_privileged if {
    deny_privileged with input as {
        "request": {
            "object": {
                "spec": {
                    "template": {
                        "spec": {
                            "containers": [{
                                "name": "test-container",
                                "securityContext": {
                                    "privileged": true,
                                },
                            }],
                        },
                    },
                },
            },
        },
    }
}

# Test: allow non-privileged containers
test_allow_non_privileged if {
    not deny_privileged with input as {
        "request": {
            "object": {
                "spec": {
                    "template": {
                        "spec": {
                            "containers": [{
                                "name": "test-container",
                                "securityContext": {
                                    "privileged": false,
                                    "runAsNonRoot": true,
                                    "readOnlyRootFilesystem": true,
                                    "capabilities": {"drop": ["ALL"]},
                                    "seccompProfile": {"type": "RuntimeDefault"},
                                },
                            }],
                        },
                    },
                },
            },
        },
    }
}

# Test: deny root user
test_deny_root_user if {
    deny_root_user with input as {
        "request": {
            "object": {
                "spec": {
                    "template": {
                        "spec": {
                            "containers": [{
                                "name": "test-container",
                                "securityContext": {},
                            }],
                        },
                    },
                },
            },
        },
    }
}

# Test: deny writable rootfs
test_deny_writable_rootfs if {
    deny_writable_rootfs with input as {
        "request": {
            "object": {
                "spec": {
                    "template": {
                        "spec": {
                            "containers": [{
                                "name": "test-container",
                                "securityContext": {
                                    "readOnlyRootFilesystem": false,
                                },
                            }],
                        },
                    },
                },
            },
        },
    }
}