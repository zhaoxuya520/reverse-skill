# Code audit checklist (condensed)

- [ ] List of every external input entry point
- [ ] Coverage of authentication/authorization middleware
- [ ] Is the multi-tenant ID bound to the session
- [ ] Deserialization / pickle / YAML load
- [ ] SSRF egress and protocol restrictions
- [ ] Key and token storage
- [ ] File upload paths and types
- [ ] Dangerous exec/system/Runtime
