[ "$#" -gt 0 ] || exit 0
first="$1"

mime="$(gio info -a standard::content-type -- "$first" 2>/dev/null | awk -F': ' '/standard::content-type:/ { print $2; exit }')"

recommended=""
if [ -n "$mime" ]; then
  recommended="$(
    LC_ALL=C gio mime "$mime" 2>/dev/null | awk '
      /^Default application for / {
        sub(/^.*: /, "")
        if ($0 != "") print
        next
      }
      /^\t/ {
        sub(/^\t+/, "")
        if ($0 != "") print
      }
    '
  )"
fi

data_dirs="${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

entries="$(
  IFS=':' read -ra dirs <<< "$data_dirs"
  for base in "${dirs[@]}"; do
    [ -n "$base" ] || continue
    app_dir="${base%/}/applications"
    [ -d "$app_dir" ] || continue
    while IFS= read -r -d '' f; do
      rel="${f#"$app_dir"/}"
      id="${rel//\//-}"
      printf '%s\x1f%s\n' "$id" "$f"
    done < <(find -L "$app_dir" -maxdepth 2 -type f -name '*.desktop' -print0 2>/dev/null)
  done | awk -F $'\x1f' -v rec="$recommended" '
    BEGIN {
      n = split(rec, arr, "\n")
      for (i = 1; i <= n; i++) {
        if (arr[i] != "" && !(arr[i] in rec_order)) {
          rec_order[arr[i]] = i
        }
      }
    }
    {
      id = $1
      path = $2
      if (id == "" || (id in seen)) next
      seen[id] = 1

      in_entry = 0
      type = ""
      name = ""
      icon = ""
      exec_cmd = ""
      no_display = ""
      hidden = ""

      while ((getline line < path) > 0) {
        sub(/\r$/, "", line)
        if (line == "[Desktop Entry]") {
          in_entry = 1
          continue
        }
        if (line ~ /^\[/) {
          if (in_entry) break
          continue
        }
        if (!in_entry) continue
        if (line ~ /^Type=/) type = substr(line, 6)
        else if (line ~ /^Name=/) name = substr(line, 6)
        else if (line ~ /^Icon=/) icon = substr(line, 6)
        else if (line ~ /^Exec=/) exec_cmd = substr(line, 6)
        else if (line ~ /^NoDisplay=/) no_display = tolower(substr(line, 11))
        else if (line ~ /^Hidden=/) hidden = tolower(substr(line, 8))
      }
      close(path)

      if (type != "Application" || name == "" || exec_cmd == "") next
      if (no_display == "true" || hidden == "true") next

      gsub(/\x1f/, "", name)
      gsub(/\x1f/, "", icon)

      if (id in rec_order) {
        rank = rec_order[id]
        label = name "  ★"
      } else {
        rank = 1000000
        label = name
      }
      printf "%d\x1f%s\x1f%s\x1f%s\x1f%s\n", rank, tolower(name), label, icon, path
    }
  ' | LC_ALL=C sort -t $'\x1f' -k1,1n -k2,2
)"

[ -n "$entries" ] || exit 0

labels=()
icons=()
desktop_files=()
while IFS=$'\x1f' read -r _ _ label icon path; do
  labels+=("$label")
  icons+=("$icon")
  desktop_files+=("$path")
done <<< "$entries"

[ "${#desktop_files[@]}" -gt 0 ] || exit 0

prompt="Open with"
[ -n "$mime" ] && prompt="Open ($mime)"

idx="$(
  for i in "${!labels[@]}"; do
    if [ -n "${icons[$i]}" ]; then
      printf '%s\0icon\x1f%s\n' "${labels[$i]}" "${icons[$i]}"
    else
      printf '%s\n' "${labels[$i]}"
    fi
  done | rofi -dmenu -i -show-icons -format i -p "$prompt"
)" || exit 0

[[ "$idx" =~ ^[0-9]+$ ]] || exit 0
desktop_file="${desktop_files[$idx]:-}"
[ -n "$desktop_file" ] || exit 0

exec gio launch "$desktop_file" "$@"
