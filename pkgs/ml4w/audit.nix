{
  pkgs,
  ml4wDotfiles,
}:

pkgs.runCommand "ml4w-audit" { } ''
  set -euo pipefail

  if [ ! -s "${ml4wDotfiles}/share/ml4w/manifest.txt" ]; then
    echo "ERROR: ml4w manifest.txt is missing or empty" >&2
    exit 1
  fi

  if [ ! -s "${ml4wDotfiles}/share/ml4w/version" ]; then
    echo "ERROR: ml4w version file is missing or empty" >&2
    exit 1
  fi

  # Verify no executable scripts retained unpatched /bin/bash or /usr/bin/env shebangs
  bad_shebangs=$(
    find "${ml4wDotfiles}/share/ml4w" -type f -perm -0100 -print0 \
      | xargs -0 -r grep -lE '^#![[:space:]]*(/bin/bash|/usr/bin/env[[:space:]]+)' || true
  )
  if [ -n "$bad_shebangs" ]; then
    echo "ERROR: Unpatched shebangs detected in:" >&2
    printf '%s\n' "$bad_shebangs" >&2
    exit 1
  fi

  {
    echo "version=$(cat "${ml4wDotfiles}/share/ml4w/version")"
    echo "config_files=$(wc -l < "${ml4wDotfiles}/share/ml4w/manifest.txt")"
    echo "top_dirs:"
    ls -1 "${ml4wDotfiles}/share/ml4w/config"
  } > "$out"
''
