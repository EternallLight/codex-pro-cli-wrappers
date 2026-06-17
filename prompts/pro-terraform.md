terraform focus:
- Check workspace, backend context, and selected variables before interpreting state.
- Prefer `terraform fmt -check`, `terraform validate`, `terraform workspace show`, and read-only state/list commands.
- Do not run `apply`, `destroy`, import, state mutation, or workspace changes unless explicitly requested.
