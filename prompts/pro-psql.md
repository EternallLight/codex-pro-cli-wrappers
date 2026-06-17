psql focus:
- Do not connect to a database unless the user provides or the environment already defines a connection target.
- Prefer metadata queries and read-only SQL unless the user explicitly asks for mutations.
- Never print database passwords or full connection strings with credentials.
