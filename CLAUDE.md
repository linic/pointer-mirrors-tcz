<!--
SPDX-License-Identifier: GPL-2.0-or-later
SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>
-->

# Notes for working on pointer-mirrors-tcz

A package made with tcz-kit 0.2.3 (`kit/`, from
https://gitlab.com/linichotmailca/tcz-kit): the kit's CLAUDE.md and
docs/writing-a-package.md apply. What's particular to this one:

- Data only: `tools/stage-list.sh` writes the list and the key from
  `config.mk`. tcz-pointer-mirror's tests use this repository as a
  submodule and run that script with their own test key, so its
  arguments and output are an interface: change both sides together.
- `mirror.pub.pem` is the only key here, and it's public. The private
  key stays on the machine that runs tcz-pointer-mirror's scan.
- Every machine that installed this extension trusts its key until
  it installs a new version by hand: a key change is slow, so it
  needs a new version and a line in `info/changelog.txt` saying why.
