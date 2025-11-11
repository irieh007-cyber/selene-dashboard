# Copilot / AI Agent Instructions — SeleneDashboardApp

Purpose
- Help AI coding agents be immediately productive when working in this repository.
- Keep guidance concise, actionable and tied to discoverable repository artifacts.

Model preference
- Preferred model: Claude Sonnet 3.5 for all clients (if available in your environment). If you cannot select models, follow the guidance below and surface a short note to maintainers requesting Sonnet 3.5 be enabled.

Repository snapshot
- At the time these instructions were created, the repository contains no application source files or common manifests (no `package.json`, `pyproject.toml`, `README.md`, `Dockerfile`, or `src/` directory were found). Many rules below guide how to proceed when those files are present.

How to discover the project type (run these checks in this order)
1. Look for top-level manifests: `package.json`, `pyproject.toml`, `requirements.txt`, `Pipfile`, `setup.py`, `go.mod`, `pom.xml`, `*.csproj`, `Cargo.toml`.
2. If `package.json` exists: this is a Node/JS project — typical commands: `npm install`, `npm run build`, `npm run dev`.
3. If `pyproject.toml` or `requirements.txt` exists: Python — use venv, `pip install -r requirements.txt`, or `pip install -e .` and run tests with `pytest` when present.
4. If Dockerfiles/`docker-compose.yml` exist: prefer reproducing the dev environment with `docker compose up --build`.

Key developer workflows to surface (if not present, ask maintainers)
- Build: locate primary build command in manifests; prefer platform-specific commands over guessing.
- Tests: run `npm test`, `pytest`, `go test`, or `dotnet test` depending on language.
- Debug: look for `.vscode/launch.json`, `Procfile`, or container debug notes.

Project-specific conventions (how AI agents should behave here)
- Always search for top-level manifest files first. If none found, open `README.md` or `docs/` for hints; if still none, create a brief PR asking maintainers for the project's language and run commands.
- When adding code, follow existing folder structure — create `src/` or `app/` only if the repo lacks structure and you have maintainer confirmation.
- Environment variables: search for `.env`, `.env.example`, `config/`, or `secrets/` folders. Never put secrets in commits; create `.env.example` instead.

Integration & external services
- Look for connectors in code: `axios`, `requests`, `HttpClient`, `aws-sdk`, `@azure/` packages, or `google-cloud` libs and then create tests/mocks for them.
- If `docker-compose.yml` or `k8s/` is present, run integration changes against the compose stack locally.

PR & commit guidance for AI agents
- Keep PRs small and focused (one feature/fix per PR).
- Include a short description referencing exact files changed, test steps, and verification notes (how to run locally).
- Add or update `CHANGELOG.md` only if the repo already uses it.

Examples of useful searches in this repo (commands for agent to run locally when files exist)
- Find manifests: `ls -la | Select-String -Pattern "package.json|pyproject.toml|requirements.txt|Dockerfile|docker-compose.yml|README.md"`
- Search for entrypoints: `git grep "main(" -- "**/*.py" || git grep "index.js" || git grep "App.tsx"`

Organization-level Model Configuration Request

Subject: Enable Claude Sonnet 3.5 as default model for all clients

Request details:
- Model: Claude Sonnet 3.5
- Scope: All clients/environments
- Priority: High
- Impact: Improved code generation and analysis capabilities

Rationale:
1. Enhanced code understanding and generation accuracy
2. Better handling of complex, multi-file changes
3. Improved context management for large codebases
4. More consistent adherence to project-specific patterns

Test plan:
1. Sample prompts:
   - "Analyze this codebase architecture"
   - "Implement feature X following our patterns"
   - "Refactor component Y for better performance"
2. Expected behavior:
   - More accurate code generation
   - Better preservation of project conventions
   - Improved handling of complex refactoring
   - More consistent documentation generation

Implementation steps:
1. Update organization settings in AI platform dashboard
2. Set Claude Sonnet 3.5 as default model
3. Apply setting to all environments
4. Verify model selection in test environment
5. Roll out to production

When you can't find needed info
- Create a small issue or PR labeled `infrastructure:ask` that briefly lists the missing artifacts (manifest files, README, run commands) and a suggested minimal `README.md` template for maintainers to fill.

Where to look first (priority order)
1. Top-level: `README.md`, `package.json`, `pyproject.toml`, `requirements.txt`, `Dockerfile`.
2. `src/`, `app/`, `backend/`, `frontend/` directories for code structure.
3. `.github/` for workflows and CI definitions (`workflows/*.yml`).

Contact / follow-ups
- If anything in the above guidance is unclear or the repository contents change, open an issue titled `ai-agent: update copilot instructions` with links to the new files.

Trim and iterate
- Keep this file short. When the repository gains actual source files, update this doc with repository-specific commands and examples (I can do that automatically if you want).

---
Please review this file. Do you want me to (choose one):
- Enable an organization-level request text to actually change model settings (I can prepare the request text), or
- Scan the repo again and populate this doc with concrete commands once source files are present?
