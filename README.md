# npm-monorepo-with-version-example

A minimal npm workspace monorepo demonstrating CI caching, Docker builds, change detection, selective testing, and versioning without changesets.

Based on [dangBinh/npm-monorepo-example](https://github.com/dangBinh/npm-monorepo-example) and [Scaling npm Workspaces in Production](https://profilio-nu.vercel.app/posts/scaling-npm-workspaces-in-production-ci-caching-and-releases).

## Structure

```
├── .github/workflows/ci.yml   # GitHub Actions with all 5 demos
├── scripts/
│   ├── detect-changes.sh      # detect which workspaces changed
│   └── bump-version.sh        # version bump without changesets
├── apps/
│   ├── web/                   # @apps/web  (depends on ui, utils)
│   └── admin/                 # @apps/admin (depends on ui, utils)
├── packages/
│   ├── ui/                    # @packages/ui (depends on utils)
│   └── utils/                 # @packages/utils (no deps)
├── Dockerfile                 # multi-stage Docker build for web
└── package.json               # root workspace config
```

## What's Demonstrated

### 1. GitHub Actions npm Cache
```yaml
- uses: actions/setup-node@v4
  with:
    node-version: 20
    cache: 'npm'   # caches ~/.npm between runs
```

### 2. Docker Multi-Stage Build
```dockerfile
# Stage 1: install + build (cached by package.json layer)
# Stage 2: copy only dist/ for production
```
Try locally: `docker build -t web-app .`

### 3. Auto-Detect Changes
```bash
npm run detect-changes        # compares HEAD~1 to HEAD
bash scripts/detect-changes.sh main   # compare to main branch
```
In CI, uses [dorny/paths-filter](https://github.com/dorny/paths-filter) to output which packages changed.

### 4. Run Tests Only Where Needed
CI skips test jobs for unchanged packages:
```yaml
test-utils:
  if: needs.detect-changes.outputs.utils == 'true'

test-ui:   # also runs if utils changed (ui depends on utils)
  if: needs.detect-changes.outputs.ui == 'true' || needs.detect-changes.outputs.utils == 'true'
```

### 5. Versioning Without Changesets
```bash
npm run bump                          # patch bump changed packages
bash scripts/bump-version.sh minor    # minor bump
bash scripts/bump-version.sh major HEAD~3  # major bump, custom base
```
On `main` push, CI auto-bumps changed packages and commits with `[skip ci]`.

## Quick Start

```bash
npm install
npm run build
npm test                              # run all tests
npm test --workspace @packages/utils  # test one package
```

<!-- ci-test 2026-06-27T11:41:45Z -->
