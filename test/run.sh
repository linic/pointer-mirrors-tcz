#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>

##################################################################
# The package's test. Runs inside Tiny Core, as user tc, after the
# kit's guest/run.sh loaded pointer-mirrors.tcz (and openssl.tcz,
# TEST_DEPS) with tce-load. Exit status 0 means the test passed.
#
# What tcz-pointer-fetch reads: the list, one "mirror BASE KEY" line
# per base URL, in config.mk's order (expected-list, from TEST_FILES),
# and each KEY an Ed25519 public key next to it, named after its own
# hash.
##################################################################

set -u
failures=0
SHARE=/usr/local/share/pointer-mirrors

# check DESCRIPTION COMMAND...: run a test command, say ok or FAILED.
check()
{
  description=$1
  shift
  if "$@"; then
    echo "ok: $description"
  else
    echo "FAILED: $description"
    failures=$((failures + 1))
  fi
}

# key_ok FILE: an Ed25519 public key whose file name is mirror-, the
# first 16 hex digits of its DER form's sha256, then .pem. (Tiny Core's
# busybox has no sha256sum: openssl computes it.)
key_ok()
{
  openssl pkey -pubin -in "$SHARE/$1" -text -noout 2> /dev/null | head -n 1 | grep -q '^ED25519' || return 1
  hash=$(openssl pkey -pubin -in "$SHARE/$1" -outform DER | openssl dgst -sha256 -r | cut -c 1-16)
  [ "$1" = "mirror-$hash.pem" ]
}

check "the list is /usr/local/share/pointer-mirrors/list" [ -f $SHARE/list ]
cat $SHARE/list
# shellcheck disable=SC2016
check "every line is: mirror BASE KEY" \
  awk '$1 != "mirror" || NF != 3 || $2 !~ /^https:\/\/.+\/$/ { bad = 1 } END { exit bad }' $SHARE/list
check "its base URLs are config.mk's MIRROR_URLS, in order" \
  [ "$(awk '{ print $2 }' $SHARE/list)" = "$(cat "$(dirname "$0")/expected-list")" ]
awk '{ print $3 }' $SHARE/list | sort -u > /tmp/keys
while read -r key; do
  check "$key is an Ed25519 public key, named after its hash" key_ok "$key"
done < /tmp/keys
# other_files: what's in the folder besides the list and its keys.
other_files()
{
  for f in "$SHARE"/*; do
    name=$(basename "$f")
    [ "$name" = list ] || grep -qx "$name" /tmp/keys || echo "$name"
  done
}
check "nothing else is in the folder but the list and its keys" [ -z "$(other_files)" ]

echo "$failures failure(s)"
[ "$failures" -eq 0 ]
