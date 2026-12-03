#!/usr/bin/env bash
# Exercises the same shell entry point used by the README, without a Docker daemon.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/assets" "$tmp/bin"
cp "$root/install.release.sh" "$tmp/assets/install.sh"
for name in bootstrap-compose.yaml compose.yaml release.env.example manifest.json manifest.schema.json; do
  printf 'Installer test fixture: %s\n' "$name" >"$tmp/assets/$name"
done
(
  cd "$tmp/assets"
  sha256sum install.sh bootstrap-compose.yaml compose.yaml release.env.example manifest.json manifest.schema.json >checksums.txt
)

cat >"$tmp/bin/docker" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
if [[ "$*" == "compose version" ]]; then
  exit 0
fi
expected=(compose --env-file "$RICERCACASA_HOME/release.env" -f "$RICERCACASA_HOME/bootstrap-compose.yaml" up -d)
[[ $# == "${#expected[@]}" ]]
for arg in "${expected[@]}"; do
  [[ "$1" == "$arg" ]]
  shift
done
printf 'bootstrap\n' >>"$DOCKER_TRACE"
STUB
chmod +x "$tmp/bin/docker"

export PATH="$tmp/bin:$PATH"
export RELEASE_URL="file://$tmp/assets"
export RICERCACASA_HOME="$tmp/test-home"
export DOCKER_TRACE="$tmp/docker.trace"
unset UPDATER_PORT

result="$(sh "$tmp/assets/install.sh")"
grep -Fxq 'Updater: http://127.0.0.1:8081' <<<"$result"
grep -Fxq bootstrap "$DOCKER_TRACE"
for name in postgres_password app_secret setup_token; do
  file="$RICERCACASA_HOME/secrets/$name"
  [[ -s "$file" && "$(stat -c '%a' "$file")" == 600 ]]
done
cmp "$tmp/assets/release.env.example" "$RICERCACASA_HOME/release.env"

# A failed asset checksum must prevent Docker bootstrap.
printf 'Changed after checksums were generated\n' >>"$tmp/assets/manifest.json"
export RICERCACASA_HOME="$tmp/test-corrupt"
export DOCKER_TRACE="$tmp/docker-corrupt.trace"
if sh "$tmp/assets/install.sh" >"$tmp/corrupt.log" 2>&1; then
  echo 'Installer accepted a corrupted asset' >&2
  exit 1
fi
grep -Fxq 'manifest.json: FAILED' "$tmp/corrupt.log"
[[ ! -e "$DOCKER_TRACE" ]]
printf 'Release installer: valid assets bootstrap; invalid assets stop before Docker.\n'
