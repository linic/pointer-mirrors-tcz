#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>

##################################################################
# Lays out pointer-mirrors.tcz's files under ROOT: the mirrors
# tcz-pointer-fetch trusts. "make stage" runs it with config.mk's
# MIRROR_URLS and MIRROR_PUB. tcz-pointer-fetch reads these files, and
# tcz-pointer-mirror's tests write a test copy of them the same way.
#
#   ROOT/usr/local/share/pointer-mirrors/list
#   ROOT/usr/local/share/pointer-mirrors/mirror-HASH.pem
#
# The list has one line per base URL,
#
#   mirror BASE KEY
#
# and KEY is the public key file next to it, named by the first 16
# hex digits of the sha256 of the key (its DER form), so two keys
# never share a name and the name says which key it is. BASE is the
# mirror's base URL, https:// and ending with /: each target's tree is
# BASE/TARGET/. One site served from two hosts (GitLab Pages and
# GitHub Pages) is two lines with the same key, which is how
# tcz-pointer-fetch knows they are copies of one mirror.
#
# usage: tools/stage-list.sh ROOT PUBLIC_KEY BASE...
#   e.g. tools/stage-list.sh build/stage/pointer-mirrors mirror.pub.pem \
#          https://linichotmailca.gitlab.io/tcz-pointer-mirror/ https://linic.github.io/tcz-pointer-mirror/
#
# Needs openssl and sha256sum. Runs on the build machine.
##################################################################

set -eu

die() { echo "stage-list.sh: $*" >&2; exit 1; }

[ $# -ge 3 ] || die "usage: tools/stage-list.sh ROOT PUBLIC_KEY BASE..."
root=$1
key=$2
shift 2

[ -f "$key" ] || die "$key: no such file. It's the mirror's public key: tcz-pointer-mirror's make keygen writes it as KEY.pub."
openssl pkey -pubin -in "$key" -noout 2> /dev/null || die "$key: not a public key openssl reads."
case $(openssl pkey -pubin -in "$key" -text -noout 2> /dev/null | head -n 1) in
  ED25519*) ;;
  *) die "$key: not an Ed25519 key." ;;
esac

share=$root/usr/local/share/pointer-mirrors
mkdir -p "$share"
name=mirror-$(openssl pkey -pubin -in "$key" -outform DER | sha256sum | cut -c 1-16).pem
openssl pkey -pubin -in "$key" -out "$share/$name"
for base in "$@"; do
  case $base in
    https://?*/) ;;
    *) die "$base: a mirror's base URL is https:// and ends with /." ;;
  esac
  echo "mirror $base $name"
done > "$share/list"
echo "stage-list.sh: $share/list ($# base URL(s)), $name"
