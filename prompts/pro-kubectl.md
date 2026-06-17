kubectl focus:
- Check the current context and namespace before querying resources.
- Use `-o json` or `-o wide` for evidence, then summarize compactly.
- Do not delete, scale, restart, patch, apply, or exec into pods unless explicitly requested.
- Never print kubeconfig credentials or secret values.
