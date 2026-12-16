{
  writeShellApplication,
  curl,
  jq,
  nix,
  coreutils,
  git,
}:

writeShellApplication {
  name = "update-ml4w";

  runtimeInputs = [
    curl
    jq
    nix
    coreutils
    git
  ];

  text = ''
    set -euo pipefail

    force=0
    target_file=""

    while [ "$#" -gt 0 ]; do
      case "$1" in
        --force)
          force=1
          shift
          ;;
        --file)
          target_file="$2"
          shift 2
          ;;
        -h|--help)
          echo "Usage: update-ml4w [--force] [--file PATH]"
          exit 0
          ;;
        *)
          echo "Unknown argument: $1" >&2
          exit 1
          ;;
      esac
    done

    if [ -z "$target_file" ]; then
      if repo_root=$(git rev-parse --show-toplevel 2>/dev/null); then
        target_file="$repo_root/pkgs/ml4w/sources.json"
      else
        target_file="./pkgs/ml4w/sources.json"
      fi
    fi

    owner="mylinuxforwork"
    repo="dotfiles"
    api_url="https://api.github.com/repos/$owner/$repo/releases/latest"

    curl_args=(
      -fsSL
      -H "Accept: application/vnd.github+json"
      -H "X-GitHub-Api-Version: 2022-11-28"
    )
    if [ -n "''${GITHUB_TOKEN:-}" ]; then
      curl_args+=(-H "Authorization: Bearer $GITHUB_TOKEN")
    fi

    release_json=$(curl "''${curl_args[@]}" "$api_url")
    tag=$(printf '%s' "$release_json" | jq -er '.tag_name')

    if [ -f "$target_file" ] && [ "$force" -eq 0 ]; then
      current_tag=$(jq -r '.tag // empty' "$target_file")
      if [ "$current_tag" = "$tag" ]; then
        echo "ml4w-dotfiles is already at latest release: $tag"
        exit 0
      fi
    fi

    url="https://github.com/$owner/$repo/archive/refs/tags/$tag.tar.gz"
    echo "Prefetching $owner/$repo $tag ($url)..."
    prefetch_json=$(nix store prefetch-file --unpack --json "$url")
    hash=$(printf '%s' "$prefetch_json" | jq -er '.hash')

    mkdir -p "$(dirname "$target_file")"
    tmp_file=$(mktemp "$(dirname "$target_file")/.sources.XXXXXX")
    jq -n \
      --arg owner "$owner" \
      --arg repo "$repo" \
      --arg tag "$tag" \
      --arg url "$url" \
      --arg hash "$hash" \
      '{
        owner: $owner,
        repo: $repo,
        tag: $tag,
        url: $url,
        hash: $hash
      }' > "$tmp_file"
    mv "$tmp_file" "$target_file"

    echo "Updated $target_file to $tag ($hash)"
  '';
}
