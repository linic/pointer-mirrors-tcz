<!--
SPDX-License-Identifier: GPL-2.0-or-later
SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>
-->

# pointer-mirrors-tcz

`pointer-mirrors.tcz` tells `tcz-pointer-fetch.tcz` (tcz-pointer-fetch-tcz)
which pointer mirrors to trust: their base URLs, and the Ed25519 key
each one signs its pointers with. It plays the part Tiny Core's own
`mirrors.tcz` plays for the official mirrors. Data only.

## The extension

```
/usr/local/share/pointer-mirrors/list               "mirror BASE KEY" lines
/usr/local/share/pointer-mirrors/mirror-HASH.pem    each mirror's public key
```

One line per base URL. The mirror tcz-pointer-mirror is one site
served from two hosts, GitLab Pages and GitHub Pages, so it's two
lines with the same key: tcz-pointer-fetch then knows the two are
copies of one mirror, and tries the other one's tree when one can't
be reached. Each key file is named after the first 16 hex digits of
the sha256 of the key, so two keys never share a name.

`tcz-pointer-fetch` never asks a pointer mirror for this extension: a
mirror that could serve it could add its own key. It's installed by
hand, from its releases, as the mirror's front page says. A new key
or a new address is a new version, installed the same way.

## Settings

In `config.mk`: `MIRROR_URLS`, the base URLs, and `MIRROR_PUB`, the
mirror's public key. tcz-pointer-mirror's `make keygen` makes the
key on the machine that runs its scan, and writes the public part as
`KEY.pub`; copy it here as `mirror.pub.pem` and commit it. The
private key never comes here.

## The tests

`make` boots the official Tiny Core 17.1 in QEMU on an emulated 486,
loads the extension with the real `tce-load` and runs `test/run.sh`:
each line's form, the base URLs in `config.mk`'s order, each key an
Ed25519 public key named after its hash, nothing else in the folder.
tcz-pointer-fetch reading the list, and trusting only those keys, is
tested in tcz-pointer-mirror.

## How to check

```sh
git submodule update --init
make 2>&1 | tee ../make.log          # build, check, QEMU test, release/1.0.0/
grep '^ok:\|FAILED' ../make.log
```

The last time, with a throwaway key as `mirror.pub.pem`: every check
of `make` passed, 6 `ok:` lines from the QEMU test and `0 failure(s)`.

## Building and publishing

With tcz-kit as `kit/` ([kit/docs/writing-a-package.md](kit/docs/writing-a-package.md)):

```sh
make                 # release/VERSION/, with the .tcz's unsigned pointer
make publish-check   # every check, nothing signed or sent
make publish         # sign SHA256SUMS with linic.asc's key, release on GitLab and GitHub
```

A new version needs a line in `info/changelog.txt` ending with it,
and `VERSION` in `config.mk`.

## Licence

GPL-2.0-or-later (`LICENSE`), with REUSE headers.
