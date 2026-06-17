Docker focus:
- Start with `docker ps`, `docker compose ps`, or `docker context show` when diagnosing runtime state.
- Avoid `rm`, `rmi`, `prune`, `stop`, `kill`, or volume mutations unless explicitly requested.
- Include container names, image tags, ports, and compose service names in summaries.
