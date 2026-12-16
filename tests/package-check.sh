#!/bin/sh
set -eu
name=rpt-advanced-api
package=$1
test "$(dpkg-deb -f "$package" Package)" = "$name"
test "$(dpkg-deb -f "$package" Version)" = "$(dpkg-parsechangelog -S Version)"
test "$(dpkg-deb -f "$package" Architecture)" = "$(dpkg --print-architecture)"
deps=$(dpkg-deb -f "$package" Depends)
if printf '%s\n' "$deps" | grep -Eq '(^|[,|])[[:space:]]*rpt-advanced([[:space:],:|]|$)'; then
    echo 'API must not depend on its station consumer' >&2
    exit 1
fi
printf '%s\n' "$deps" | grep -Fq 'librptadvcontrollerapi1 (>= 0.1.0~alpha2-1)'
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
dpkg-deb -x "$package" "$stage"
dpkg-deb -e "$package" "$stage/DEBIAN"
grep -Fq 'systemd-sysusers' "$stage/DEBIAN/postinst"
if grep -Eq 'deb-systemd-helper.*[[:space:]]enable[[:space:]]|deb-systemd-invoke.*[[:space:]](start|restart|try-restart)[[:space:]]' "$stage/DEBIAN/postinst"; then
    echo 'API package must not enable, start, or restart the service' >&2
    exit 1
fi
sh tests/installed.sh "$stage"
