# Create directory and move into it
mcd() {
    [ -n "$1" ] && mkdir -p "$1" && cd "$1"
}

# Open media and PDFs in their default app, anything else in IntelliJ IDEA
# Detect the type from the content: by extension, a TypeScript .ts is a video
_o_open_file() {
  case "$(file --brief --dereference --mime-type -- "$1")" in
  image/svg+xml)
    idea "$1"
    ;;
  image/* | video/* | audio/* | application/pdf)
    xdg-open "$1"
    ;;
  *)
    idea "$1"
    ;;
  esac
}

# Open the selected file with keybindings
# Usage:   o [FUZZY PATTERN]
# Example: o file.py
#    - press ctrl-o to open
#    - press ctrl-e to edit in $EDITOR
#    - press enter to open in Jetbrains IntelliJ IDEA (media and PDFs: default app)
o() {
  if [ -d "$1" ]; then
    xdg-open "$1"
  elif [ -f "$1" ]; then
    _o_open_file "$1"
  elif ! [ -z "$1" ] && ! [ -f "$1" ]; then
    echo "File $1 does not exist. Create it? (y/n)"
    read -k 1 answer
    if [ -z "$answer" ] || [ "$answer" = "y" ]; then
      touch "$1"
      idea "$1"
    fi
    echo
  else
    local out file key
    IFS=$'\n' out=($(fzf --query="$1" --exit-0 --select-1 --expect=ctrl-o,ctrl-e))
    key=$(head -1 <<<"$out")
    file=$(head -2 <<<"$out" | tail -1)
    if [ -n "$file" ]; then
      case "$key" in
      "ctrl-o")
        xdg-open "$file"
        ;;
      "ctrl-e")
        ${EDITOR:-nvim} "$file"
        ;;
      *)
        _o_open_file "$file"
        ;;
      esac
    fi
  fi
}
