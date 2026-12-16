if [ "${1:-}" != "--new-window" ] && [ -n "${ZELLIJ:-}" ]; then
  if zellij action new-tab --cwd "$PWD"; then
    exit 0
  fi
fi

unset ZELLIJ ZELLIJ_SESSION_NAME ZELLIJ_PANE_ID
exec kitty
