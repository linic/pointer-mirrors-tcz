# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>

# pointer-mirrors.tcz: the pointer mirrors tcz-pointer-fetch trusts,
# and their public keys. Data only. Everything else comes from the kit
# (kit/tcz.mk, whose comments say what each setting does).

NAME = pointer-mirrors
VERSION = 1.0.0
EXTENSIONS = pointer-mirrors

# The mirror's base URLs, each with its trees under it
# (BASE/tinycore/, BASE/tinycore-pentium2/...): one site, served by
# GitLab Pages and GitHub Pages. And its public key, which
# tcz-pointer-mirror's "make keygen" writes as KEY.pub: copied here,
# public, committed. A new key or a new address is a new VERSION.
MIRROR_URLS = https://linichotmailca.gitlab.io/tcz-pointer-mirror/ https://linic.github.io/tcz-pointer-mirror/
MIRROR_PUB = mirror.pub.pem

# The test reads the keys with openssl, which the extension doesn't
# need itself (tcz-pointer-fetch.tcz brings it on a real machine).
TEST_DEPS = openssl
TEST_FILES = $(BUILD_DIR)/expected-list
LINT_FILES = tools/stage-list.sh test/run.sh

# make publish: the same release on GitLab and GitHub, signed with
# linic.asc's key.
PROJECT_URL = https://gitlab.com/linichotmailca/pointer-mirrors-tcz
GITHUB_URL = https://github.com/linic/pointer-mirrors-tcz
SIGNING_KEY = linic.asc
