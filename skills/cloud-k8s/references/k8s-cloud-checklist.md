# Cloud / K8s checklist (condensed)

## IMDS
- [ ] Is 169.254.169.254 reachable through SSRF
- [ ] Is IMDSv2 enforced
- [ ] Permission surface of the IAM role returned

## K8s high risk
- [ ] Excessive cluster-admin bindings
- [ ] Secrets in plaintext environment variables
- [ ] privileged + hostPID/hostPath combinations
- [ ] Anonymous auth / insecure apiserver port

## Containers
- [ ] Runs as root
- [ ] Can load kernel modules / docker.sock is mounted
