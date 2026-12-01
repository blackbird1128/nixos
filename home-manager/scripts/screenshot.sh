copy_to_clipboard=false
if [[ "${1:-}" == "--clipboard" ]]; then
  copy_to_clipboard=true
fi

if ! geometry="$(slop)" || [[ -z "$geometry" ]]; then
  exit 0
fi

screenshot_dir="$HOME/inbox/screenshot"
timestamp="$(date '+%F %T')"
file="$screenshot_dir/$timestamp.png"

mkdir -p "$screenshot_dir"

magick import -window root -crop "$geometry" "$file"

if "$copy_to_clipboard"; then
  xclip -selection clipboard -t image/png -i "$file"
  notify-send "Screenshot saved to $file and copied to clipboard"
else
  notify-send "Screenshot saved to $file"
fi
