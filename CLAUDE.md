<!--
SPDX-License-Identifier: GPL-2.0-or-later
SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>
-->

# Notes for working on pointer-mirrors-tcz

A package made with tcz-kit (`kit/`, from
https://gitlab.com/linichotmailca/tcz-kit): the kit's CLAUDE.md and
docs/writing-a-package.md apply. What's particular to this one:

- Data only: `tools/stage-list.sh` writes the list and the key from
  `config.mk`. Their layout is what tcz-pointer-fetch reads, and
  tcz-pointer-mirror's tests write a test copy of the same files
  themselves (tests/lib.sh), so a change to the layout means a change
  in both of those.
- `mirror.pub.pem` is the only key here, and it's public. The private
  key stays on the machine that runs tcz-pointer-mirror's scan.
- Every machine that installed this extension trusts its key until
  it installs a new version by hand: a key change is slow, so it
  needs a new version and a line in `info/changelog.txt` saying why.
