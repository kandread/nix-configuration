# Go to, fill, rename or unname niri workspaces by name, picked with bemenu.
# Usage: workspace-menu.sh go|move|rename
# $BEMENU_MENU takes bemenu arguments, entries on stdin, choice on stdout.
set -euo pipefail

mode=${1:-}
case $mode in
  go) prompt=Workspace ;;
  move) prompt="Move to" ;;
  rename) prompt=Rename ;;
  *) echo "usage: $0 go|move|rename" >&2; exit 2 ;;
esac

reject() { notify-send "Workspaces" "$1"; exit 0; }

state=$(niri msg --json workspaces)
query() { jq -r "$1" <<<"$state"; }
focused='(.[] | select(.is_focused))'

current=$(query "$focused.name // empty")

if [ "$mode" = move ] && [ "$(query "$focused.active_window_id")" = null ]; then
  reject "No window to move"
fi

# Named workspaces other than the focused one.
others=$(query '[.[] | select(.name != null and (.is_focused | not))]
  | sort_by(.output, .idx) | .[].name')

if [ "$mode" = rename ]; then
  entries=${current:+remove name}
else
  entries=$others
fi

choice=$(printf '%s' "${entries:+$entries$'\n'}" | "$BEMENU_MENU" -p "$prompt") || exit 0
choice=${choice#"${choice%%[![:space:]]*}"}
choice=${choice%"${choice##*[![:space:]]}"}
[ -n "$choice" ] || exit 0

if [ "$mode" = rename ] && [ "$choice" = "remove name" ]; then
  exec niri msg action unset-workspace-name
fi

# The stored spelling of the other workspace with this name, if there is one.
match=
while IFS= read -r name; do
  if [ -n "$name" ] && [ "${name,,}" = "${choice,,}" ]; then
    match=$name
  fi
done <<<"$others"

if [ "$mode" != rename ]; then
  [ "${choice,,}" != "${current,,}" ] || exit 0
  if [ "$mode" = go ]; then
    action=focus-workspace
  else
    action=move-column-to-workspace
  fi
  [ -z "$match" ] || exec niri msg action "$action" -- "$match"
fi

[[ ! $choice =~ ^[0-9]+$ ]] || reject "A name cannot be only digits"

if [ "$mode" = rename ]; then
  [ -z "$match" ] || reject "'$match' is already in use"
else
  # niri keeps an empty workspace at the bottom of every output.
  bottom=$(query "$focused.output as \$o | [.[] | select(.output == \$o) | .idx] | max")
  niri msg action "$action" "$bottom"
fi
exec niri msg action set-workspace-name -- "$choice"
