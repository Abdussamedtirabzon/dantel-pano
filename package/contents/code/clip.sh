d="${XDG_RUNTIME_DIR:-/tmp}/dantelpano"; mkdir -p -m 700 "$d"
if [ "$1" = copy ]; then
    case "$2" in
        file://*) printf '%s\r\n' "$2" | wl-copy --type text/uri-list ;;
        *.txt) wl-copy < "$2" ;;
        *) wl-copy --type "image/${2##*.}" < "$2" ;;
    esac >/dev/null 2>&1; exit
fi
command -v wl-paste >/dev/null || { echo NOTOOL; exit; }
if [ ! -f "$d/ok" ]; then
    timeout 1 wl-paste --watch true >/dev/null 2>&1
    [ $? -eq 124 ] || { echo OLD; exit; }
    : > "$d/ok"
fi
t=$(wl-paste --list-types 2>/dev/null) || exit 0
case "$t" in *x-kde-passwordManagerHint*) exit;; esac
save() { f="$d/$(md5sum < "$d/new" | cut -c1-32).$1"; mv "$d/new" "$f"; ls -t "$d" | grep -vx ok | tail -n +32 | while read -r o; do rm -f "$d/$o"; done; }
m=$(printf '%s\n' "$t" | grep -m1 -E '^image/(png|jpeg|webp|bmp)')
if [ -n "$m" ]; then
    wl-paste --type "$m" > "$d/new" || exit 0
    save "${m#image/}"; printf 'IMG\n%s\nfile://%s' "$f" "$f"; exit
fi
if printf '%s\n' "$t" | grep -q '^text/uri-list'; then
    u=$(wl-paste --type text/uri-list | head -n1 | tr -d '\r')
    if printf '%s' "$u" | LC_ALL=C grep -qiE '^file://.*\.(png|jpe?g|webp|svg|gif|bmp)$'; then
        printf 'IMG\n%s\n%s' "$u" "$u"; exit
    fi
fi
if printf '%s\n' "$t" | grep -qE '^(text/plain|UTF8_STRING|STRING|TEXT)'; then
    wl-paste --no-newline --type text > "$d/new" || exit 0
    save txt; printf 'TXT\n%s\n' "$f"; head -c 1500 "$f"
fi
