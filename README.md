# GitHub Actions Toolkit — Production-Ready CI/CD Workflows

A portfolio of battle-tested, reusable GitHub Actions workflows for modern cloud-native applications. Drop these into any project to get enterprise-grade CI/CD in minutes.

## Quick Start

```yaml
# .github/workflows/ci.yml — one-liner setup
uses: your-org/github-actions-toolkit/.github/workflows/ci.yml@main
```

Or use the composite action for environment setup:

```yaml
- uses: your-org/github-actions-toolkit@main
  with:
    node-version: '20'
    python-version: '3.12'
    working-directory: './backend'
```

## Workflows

| Workflow | Trigger | Description |
|----------|---------|-------------|
| [`ci.yml`](.github/workflows/ci.yml) | push/PR to `main` | Full CI pipeline — lint, test (matrix), build, security scan |
| [`deploy-ecs.yml`](.github/workflows/deploy-ecs.yml) | push to `main` / manual | Docker build → ECR → ECS deployment with health checks & rollback |
| [`deploy-s3.yml`](.github/workflows/deploy-s3.yml) | push to `main` | Static site build → S3 sync → CloudFront invalidation |
| [`terraform.yml`](.github/workflows/terraform.yml) | PR (plan) / push (apply) | Infrastructure-as-code with plan-on-PR, apply-on-merge |
| [`release.yml`](.github/workflows/release.yml) | push to `main` | Semantic versioning, changelog, GitHub/npm/PyPI releases |
| [`security.yml`](.github/workflows/security.yml) | schedule / push / PR | CodeQL, dependency audit, secret scanning, SAST |

## Composite Action

The root `action.yml` provides a reusable "Setup Environment" action:

| Input | Default | Description |
|-------|---------|-------------|
| `node-version` | `20` | Node.js version |
| `python-version` | `3.12` | Python version |
| `working-directory` | `.` | Working directory for dependency install |

## Templates

Starter workflows in [`templates/`](templates/) for common stacks:

- **Python** — Ruff linting, pytest, mypy type checking
- **Node.js** — ESLint, Vitest, build step
- **Docker** — Multi-arch builds (amd64/arm64) with buildx

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    GitHub Repository                     │
├──────────┬──────────┬──────────┬──────────┬─────────────┤
│  CI      │ Deploy   │ Deploy   │ Terraform│  Release    │
│  Lint    │ ECS      │ S3/CF    │ Plan/Apply│ Semantic   │
│  Test    │ Docker   │ Static   │ Lock     │ Changelog   │
│  Build   │ ECR      │ Sync     │ Comment  │ npm/PyPI   │
│  Scan    │ Health   │ Inval.   │ State    │ GitHub      │
├──────────┴──────────┴──────────┴──────────┴─────────────┤
│                  Shared Composite Action                  │
│            Node.js + Python + Caching + Deps              │
├─────────────────────────────────────────────────────────┤
│                  Security Layer                          │
│       CodeQL · Gitleaks · Trivy · Dependency Audit       │
└─────────────────────────────────────────────────────────┘
```

## Requirements

- GitHub Actions enabled on your repository
- Secrets configured per workflow:
  - **ECS deploy**: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`, `ECR_REGISTRY`, `ECS_CLUSTER`, `ECS_SERVICE`
  - **S3 deploy**: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `S3_BUCKET`, `CLOUDFRONT_DISTRIBUTION_ID`
  - **Terraform**: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`
  - **npm publish**: `NPM_TOKEN`
  - **PyPI publish**: `PYPI_API_TOKEN`

## Validation

Validate all workflow YAML files locally:

```bash
./scripts/validate-workflows.sh
```

Requires [actionlint](https://github.com/rhysd/actionlint) installed.

## License

MIT
