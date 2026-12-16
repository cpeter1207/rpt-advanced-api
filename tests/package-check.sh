#!/bin/sh
set -eu
name=rpt-advanced-api
package=$1
test "$(dpkg-deb -f "$package" Package)" = "$name"
test "$(dpkg-deb -f "$package" Version)" = "$(dpkg-parsechangelog -S Version)"
test "$(dpkg-deb -f "$package" Architecture)" = "$(dpkg --print-architecture)"
deps=$(dpkg-deb -f "$package" Depends)
printf '%s\n' "$deps" | grep -Fq 'rpt-advanced (>= 0.1.0~alpha35-1)'
printf '%s\n' "$deps" | grep -Fq 'librptadvcontrollerapi1 (>= 0.1.0~alpha2-1)'
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
dpkg-deb -x "$package" "$stage"
dpkg-deb -e "$package" "$stage/DEBIAN"
grep -Fq 'systemd-sysusers' "$stage/DEBIAN/postinst"
sh tests/installed.sh "$stage"
