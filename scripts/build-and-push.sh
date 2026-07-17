#!/usr/bin/env bash
set -euo pipefail

# Build and push both targets (runner + migrate) to ghcr.io
# Run from the repo root: ./scripts/build-and-push.sh [tag]
#
# Usage:
#   ./scripts/build-and-push.sh              # tag = short commit SHA
#   ./scripts/build-and-push.sh v1.0.0       # custom tag (recommended for releases)
#
# Requires: gh CLI authenticated with write:packages scope

TAG="${1:-$(git rev-parse --short HEAD)}"
REGISTRY="ghcr.io"
ORG="${GITHUB_ORG:-your-org}"
APP="${APP_NAME:-app}"

echo "Building and pushing ${ORG}/${APP} with tag: ${TAG}"

# Login to ghcr.io via gh CLI
echo "→ Logging in to ${REGISTRY}..."
echo "$(gh auth token)" | docker login "${REGISTRY}" -u "${ORG}" --password-stdin

# Build and push both targets
for TARGET in runner migrate; do
	echo ""
	echo "→ Building ${TARGET}..."
	docker build --target "${TARGET}" \
		-t "${REGISTRY}/${ORG}/${APP}:${TARGET}-${TAG}" \
		-t "${REGISTRY}/${ORG}/${APP}:${TARGET}-latest" \
		.
	echo "→ Pushing ${TARGET}..."
	docker push "${REGISTRY}/${ORG}/${APP}:${TARGET}-${TAG}"
	docker push "${REGISTRY}/${ORG}/${APP}:${TARGET}-latest"
done

echo ""
echo "✅ Done."
echo "  Runner:  ${REGISTRY}/${ORG}/${APP}:runner-${TAG}"
echo "  Migrate: ${REGISTRY}/${ORG}/${APP}:migrate-${TAG}"
echo ""
echo "On the server:"
echo "  docker compose pull && docker compose up -d"
