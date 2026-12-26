r="${XDG_RUNTIME_DIR:-/tmp}/dantelpano"; d="${XDG_DATA_HOME:-$HOME/.local/share}/dantelpano"
mkdir -p -m 700 "$r" "$d"
case "$1" in
copy)
    case "$2" in
        file://*) printf '%s\r\n' "$2" | wl-copy --type text/uri-list ;;
        *.txt) wl-copy < "$2" ;;
        *) wl-copy --type "image/${2##*.}" < "$2" ;;
    esac >/dev/null 2>&1; exit ;;
clear)
    ls -t "$d" | head -n1 > "$r/skip"; rm -f "$d"/* "$r"/*.*; exit ;;
list)
    mv -n "$r"/*.* "$d"/ 2>/dev/null
    ls -t "$d" | head -n 30 | while read -r n; do
        f="$d/$n"
        case "$n" in
            *.txt) printf 'TXT\n%s\n' "$f"; head -c 1500 "$f" ;;
            *.url) u=$(cat "$f"); printf 'IMG\n%s\n%s' "$u" "$u" ;;
            *) printf 'IMG\n%s\nfile://%s' "$f" "$f" ;;
        esac
        printf '\036'
    done; exit ;;
esac
command -v wl-paste >/dev/null || { echo NOTOOL; exit; }
if [ ! -f "$r/ok" ]; then
    timeout 1 wl-paste --watch true >/dev/null 2>&1
    [ $? -eq 124 ] || { echo OLD; exit; }
    : > "$r/ok"
fi
t=$(wl-paste --list-types 2>/dev/null) || exit 0
case "$t" in *x-kde-passwordManagerHint*) exit;; esac
# yalnızca yeni bir şey varsa diske yazar
save() {
    f="$d/$(md5sum < "$r/new" | cut -c1-32).$1"; n=${f##*/}
    [ "$n" = "$(cat "$r/skip" 2>/dev/null)" ] && return 1
    rm -f "$r/skip"
    [ "$(ls -t "$d" | head -n1)" = "$n" ] && return 0
    cp "$r/new" "$f"
    ls -t "$d" | tail -n +31 | while read -r o; do rm -f "$d/$o"; done
}
m=$(printf '%s\n' "$t" | grep -m1 -E '^image/(png|jpeg|webp|bmp)')
if [ -n "$m" ]; then
    wl-paste --type "$m" > "$r/new" || exit 0
    save "${m#image/}" || exit 0
    printf 'IMG\n%s\nfile://%s' "$f" "$f"; exit
fi
if printf '%s\n' "$t" | grep -q '^text/uri-list'; then
    u=$(wl-paste --type text/uri-list | head -n1 | tr -d '\r')
    if printf '%s' "$u" | LC_ALL=C grep -qiE '^file://.*\.(png|jpe?g|webp|svg|gif|bmp)$'; then
        printf '%s' "$u" > "$r/new"; save url || exit 0
        printf 'IMG\n%s\n%s' "$u" "$u"; exit
    fi
fi
if printf '%s\n' "$t" | grep -qE '^(text/plain|UTF8_STRING|STRING|TEXT)'; then
    wl-paste --no-newline --type text > "$r/new" || exit 0
    [ -s "$r/new" ] || exit 0; save txt || exit 0
    printf 'TXT\n%s\n' "$f"; head -c 1500 "$f"
fi
