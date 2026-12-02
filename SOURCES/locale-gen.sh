#!/bin/sh
set -eu

SYSCONFDIR="@SYSCONFDIR@"
DATADIR="@DATADIR@"
LIBDIR="@LIBDIR@"

LOCALEGEN="${SYSCONFDIR}/locale-gen.conf"
LOCALES="${DATADIR}/i18n/locales"
LOCALE_ALIAS="${DATADIR}/locale/locale.alias"
LOCALEDIR="${LIBDIR}/locale"

if [ -n "${POSIXLY_CORRECT:-}" ]; then
  unset POSIXLY_CORRECT
fi

[ -f "$LOCALEGEN" ] && [ -s "$LOCALEGEN" ] || exit 0

umask 022
printf 'Generating locales...\n'

while read -r locale charset; do
  case "$locale" in
    ''|\\#*) continue ;;
  esac

  if [ -z "${charset:-}" ]; then
    printf "error: Bad locale entry '%s'\n" "$locale" >&2
    continue
  fi

  if [ -f "$LOCALES/$locale" ]; then
    input=$locale
  else
    input=$(printf '%s\n' "$locale" | sed 's/\\([^.]*\\)[^@]*\\(.*\\)/\\1\\2/')
  fi

  printf '  %s.%s...\n' "$locale" "$charset"
  localedef -i "$input" -c -f "$charset" -A "$LOCALE_ALIAS" "$locale"
done < "$LOCALEGEN"

printf 'Generation complete.\n'
