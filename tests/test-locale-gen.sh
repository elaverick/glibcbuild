#!/bin/sh
# Regression test for the installed locale-gen helper.
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT HUP INT TERM

mkdir -p "$tmpdir/etc" "$tmpdir/share/i18n/locales" "$tmpdir/share/locale" \
  "$tmpdir/lib64/locale" "$tmpdir/bin"

sed \
  -e "s|@SYSCONFDIR@|$tmpdir/etc|g" \
  -e "s|@DATADIR@|$tmpdir/share|g" \
  "$repo_root/SOURCES/locale-gen.sh" > "$tmpdir/locale-gen"

sh -n "$tmpdir/locale-gen"

cat > "$tmpdir/etc/locale-gen.conf" <<'EOF'
# Comment lines and blank lines must be ignored.

en_US.UTF-8 UTF-8
de_DE@euro ISO-8859-15
EOF

: > "$tmpdir/share/locale/locale.alias"
: > "$tmpdir/share/i18n/locales/en_US"
: > "$tmpdir/share/i18n/locales/de_DE@euro"

# This represents locale data installed or created independently of locale-gen.
printf 'preserve this data\n' > "$tmpdir/lib64/locale/locale-archive"

cat > "$tmpdir/bin/localedef" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$CALL_LOG"
EOF
chmod 0755 "$tmpdir/bin/localedef"

CALL_LOG="$tmpdir/localedef.calls" PATH="$tmpdir/bin:$PATH" \
  sh "$tmpdir/locale-gen"

test -f "$tmpdir/lib64/locale/locale-archive"
grep -F -- '-i en_US -c -f UTF-8' "$tmpdir/localedef.calls" >/dev/null
grep -F -- '-i de_DE@euro -c -f ISO-8859-15' "$tmpdir/localedef.calls" >/dev/null
grep -F -- "-A $tmpdir/share/locale/locale.alias" "$tmpdir/localedef.calls" >/dev/null
test "$(wc -l < "$tmpdir/localedef.calls")" -eq 2

printf 'PASS: locale-gen syntax, path substitution, locale parsing and preservation\n'
