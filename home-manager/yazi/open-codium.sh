target="${1:-.}"
if [ -d "$target" ]; then
  dir="$target"
else
  dir="$(dirname -- "$target")"
fi

cd "$dir" || exit 1
target_dir="$PWD"

find_up() {
  local d="$PWD"
  while true; do
    if [ -f "$d/$1" ]; then
      printf '%s\n' "$d/$1"
      return 0
    fi
    [ "$d" = "/" ] && return 1
    d="$(dirname -- "$d")"
  done
}

status=0
if find_up .envrc >/dev/null; then
  echo "Loading direnv environment for $target_dir..."
  direnv exec . bash -c 'exec setsid -f codium . </dev/null >/dev/null 2>&1' || status=$?
elif devenv_file="$(find_up devenv.nix)"; then
  devenv_dir="$(dirname -- "$devenv_file")"
  echo "Loading devenv environment from $devenv_dir..."
  (
    cd "$devenv_dir" || exit 1
    devenv shell -- bash -c 'cd "$1" && exec setsid -f codium . </dev/null >/dev/null 2>&1' _ "$target_dir"
  ) || status=$?
else
  setsid -f codium . </dev/null >/dev/null 2>&1 || status=$?
fi

if [ "$status" -ne 0 ]; then
  printf '\nFailed to open Codium (exit %d). Press Enter to return to yazi...' "$status"
  read -r _ || true
  exit "$status"
fi
