#!/usr/bin/env bash
set -euo pipefail

# Retry the Espressif 4.0.0 platform + its core tool deps with conservative
# backoff. A single transient HTTP failure on a core tool dependency (for
# example 618 on mklittlefs during core install) should not abort the entire
# compile job before the sketch is ever reached. The platform install itself is
# the only operation that needs retry here — the sketch compile step is not
# retried because a real sketch error should fail fast.
#
# This script is the backend compile step called from .github/workflows/arduino-ci.yml.
# It expects arduino-cli to already be on PATH and CI_ESP32_PIN to be set (the
# workflow passes it as an env block, same as the compile-sketches action used to).

PLATFORM_DESC="${CI_ESP32_PIN}"
MAX_ATTEMPTS=5
BASE_SLEEP=12
CURL_RETRIES=3
CURL_BACKOFF=4

attempt=1
while : ; do
  echo "::group::platform install (attempt ${attempt}/${MAX_ATTEMPTS})"
  if curl --retry $CURL_RETRIES --retry-delay $CURL_BACKOFF --retry-connrefused --location --fail --silent --show-error --output /dev/null "https://espressif.github.io/arduino-esp32/package_esp32_index.json"; then
    echo "::notice::Espressif index reachable — running arduino-cli core install"
  else
    echo "::warning::Espressif index not reachable on attempt ${attempt} — will retry the whole install"
  fi
  if arduino-cli core install --additional-urls "https://espressif.github.io/arduino-esp32/package_esp32_index.json" $PLATFORM_DESC; then
    echo "::endgroup::platform install — success"
    break
  fi
  rc=$?
  echo "::endgroup::platform install — failed (rc=${rc})"
  if (( attempt >= MAX_ATTEMPTS )); then
    echo "::error::platform install failed after ${MAX_ATTEMPTS} attempts"
    exit $rc
  fi
  attempt=$(( attempt + 1 ))
  backoff=$(( BASE_SLEEP * attempt ))
  echo "::warning::platform install attempt ${attempt}/$MAX_ATTEMPTS — backing off ${backoff}s"
  sleep $backoff
done
