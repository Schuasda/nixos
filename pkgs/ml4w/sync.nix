{
  writeShellApplication,
  coreutils,
  findutils,
  gnugrep,
  gnused,
}:

writeShellApplication {
  name = "ml4w-sync";

  runtimeInputs = [
    coreutils
    findutils
    gnugrep
    gnused
  ];

  text = ''
    set -euo pipefail

    src_dir=""
    dest_dir=""
    local_dest_dir=""
    state_dir=""
    dry_run=0
    excludes=()
    mutables=()

    while [ "$#" -gt 0 ]; do
      case "$1" in
        --src)
          src_dir="$2"
          shift 2
          ;;
        --dest)
          dest_dir="$2"
          shift 2
          ;;
        --local-dest)
          local_dest_dir="$2"
          shift 2
          ;;
        --state)
          state_dir="$2"
          shift 2
          ;;
        --exclude)
          excludes+=("$2")
          shift 2
          ;;
        --mutable)
          mutables+=("$2")
          shift 2
          ;;
        --dry-run)
          dry_run=1
          shift
          ;;
        *)
          echo "ml4w-sync: unknown argument: $1" >&2
          exit 1
          ;;
      esac
    done

    if [ -z "$src_dir" ] || [ -z "$dest_dir" ] || [ -z "$state_dir" ]; then
      echo "ml4w-sync: --src, --dest, and --state are required" >&2
      exit 1
    fi

    matches_any() {
      local rel="$1"
      shift
      local pat
      for pat in "$@"; do
        # shellcheck disable=SC2053
        if [ "$rel" = "$pat" ] || [[ "$rel" == "$pat"/* ]] || [[ "$rel" == $pat ]]; then
          return 0
        fi
      done
      return 1
    }

    sync_tree() {
      local tree_src="$1"
      local manifest="$2"
      local tree_dest="$3"
      local state_file="$4"
      local prefix="$5"

      if [ ! -f "$manifest" ] || [ ! -d "$tree_src" ]; then
        return 0
      fi

      local tmp_managed
      tmp_managed=$(mktemp)
      # Ensure cleanup on return
      trap 'rm -f "$tmp_managed"' RETURN

      while IFS= read -r rel; do
        [ -z "$rel" ] && continue

        local match_rel="$rel"
        if [ -n "$prefix" ]; then
          match_rel="$prefix/$rel"
        fi

        if [ "''${#excludes[@]}" -gt 0 ] && matches_any "$match_rel" "''${excludes[@]}"; then
          continue
        fi

        local src_path="$tree_src/$rel"
        local dest_path="$tree_dest/$rel"
        local dest_parent
        dest_parent=$(dirname "$dest_path")

        if [ "''${#mutables[@]}" -gt 0 ] && matches_any "$match_rel" "''${mutables[@]}"; then
          local should_seed=0
          if [ ! -e "$dest_path" ] && [ ! -L "$dest_path" ]; then
            should_seed=1
          elif [ -L "$dest_path" ]; then
            local target
            target=$(readlink "$dest_path" || true)
            if [ ! -e "$dest_path" ] || [[ "$target" == /nix/store/* ]]; then
              should_seed=1
            fi
          fi

          if [ "$should_seed" -eq 1 ]; then
            local mode="0644"
            if [ -x "$src_path" ]; then
              mode="0755"
            fi
            if [ "$dry_run" -eq 1 ]; then
              echo "[dry-run] seed mutable $dest_path"
            else
              mkdir -p "$dest_parent"
              rm -f "$dest_path"
              install -m "$mode" "$src_path" "$dest_path"
            fi
          fi
          continue
        fi

        printf '%s\n' "$rel" >> "$tmp_managed"

        if [ -L "$dest_path" ]; then
          local current_target
          current_target=$(readlink "$dest_path" || true)
          if [ "$current_target" = "$src_path" ]; then
            continue
          fi
        fi

        if [ -e "$dest_path" ] && [ ! -L "$dest_path" ]; then
          local backup_path="$dest_path.ml4w-backup"
          if [ -e "$backup_path" ] || [ -L "$backup_path" ]; then
            backup_path="$dest_path.ml4w-backup.$(date +%s)"
          fi
          if [ "$dry_run" -eq 1 ]; then
            echo "[dry-run] backup $dest_path -> $backup_path"
          else
            mv "$dest_path" "$backup_path"
          fi
        fi

        if [ "$dry_run" -eq 1 ]; then
          echo "[dry-run] link $dest_path -> $src_path"
        else
          mkdir -p "$dest_parent"
          ln -sfn "$src_path" "$dest_path"
        fi
      done < "$manifest"

      if [ -f "$state_file" ]; then
        while IFS= read -r old_rel; do
          [ -z "$old_rel" ] && continue
          if ! grep -Fxq -- "$old_rel" "$tmp_managed"; then
            local old_dest="$tree_dest/$old_rel"
            if [ -L "$old_dest" ]; then
              local old_target
              old_target=$(readlink "$old_dest" || true)
              if [[ "$old_target" == /nix/store/* ]]; then
                if [ "$dry_run" -eq 1 ]; then
                  echo "[dry-run] prune stale symlink $old_dest"
                else
                  rm -f "$old_dest"
                  local dir
                  dir=$(dirname "$old_dest")
                  while [ "$dir" != "$tree_dest" ] && [ "$dir" != "/" ]; do
                    rmdir "$dir" 2>/dev/null || break
                    dir=$(dirname "$dir")
                  done
                fi
              fi
            fi
          fi
        done < "$state_file"
      fi

      if [ "$dry_run" -eq 0 ]; then
        mkdir -p "$(dirname "$state_file")"
        LC_ALL=C sort -u "$tmp_managed" > "$state_file.tmp"
        mv "$state_file.tmp" "$state_file"
      fi
    }

    sync_tree "$src_dir/config" "$src_dir/manifest.txt" "$dest_dir" "$state_dir/managed-config.txt" ""

    if [ -n "$local_dest_dir" ] && [ -f "$src_dir/local-manifest.txt" ]; then
      sync_tree "$src_dir/local" "$src_dir/local-manifest.txt" "$local_dest_dir" "$state_dir/managed-local.txt" ".local"
    fi
  '';
}
