#!/usr/bin/env bash
set -euo pipefail
mkdir -p /work/home /work/candidate
candidate=30ff94e50a35ef1d89bf93e50d5ed51641dbd2c6
git -C /work/candidate init -q
git -C /work/candidate fetch --no-tags --depth=1 https://github.com/openclaw/openclaw.git "$candidate"
git -C /work/candidate checkout --detach FETCH_HEAD
test "$(git -C /work/candidate rev-parse HEAD)" = "$candidate"
test "$(git -C /work/candidate cat-file commit HEAD | sed -n 's/^parent //p')" = $'5af552572a64d988ec6c41782b9bd35f7733d937\nc071b936d6f2d548d6ae455db0291e9e95e7d6f4'
for stable in 2026.12.5 2026.12.6; do
  npm install --prefix "/work/stable-$stable" --no-fund --no-audit --ignore-scripts "openclaw@$stable"
  node "/work/stable-$stable/node_modules/openclaw/openclaw.mjs" --version | tee -a /work/versions.txt
done
npm install --prefix /work/tools --no-fund --no-audit --ignore-scripts pnpm@12.15.0
cd /work/candidate
export PATH="/work/tools/node_modules/.bin:$PATH"
pnpm install --frozen-lockfile --store-dir /work/pnpm-store
pnpm build:runtime
node dist/index.js --version | tee -a /work/versions.txt
git rev-parse HEAD | tee -a /work/versions.txt
