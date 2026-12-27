# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 linic <linic@hotmail.ca>

# pointer-mirrors.tcz, made with tcz-kit (kit/, a git submodule).
# "make" builds it, checks it, tests it in QEMU and writes
# release/VERSION/; "make publish" puts that release on GitLab and
# GitHub. "make help" lists every target.

include config.mk

KIT ?= kit
ifeq ($(wildcard $(KIT)/tcz.mk),)
$(error $(KIT)/tcz.mk is missing. Fetch the kit: git submodule update --init (README, "Building"))
endif
include $(KIT)/tcz.mk

stage: ## Lay out pointer-mirrors.tcz's files in build/stage/
	rm -rf $(STAGE_DIR)
	tools/stage-list.sh $(STAGE_DIR)/pointer-mirrors $(MIRROR_PUB) $(MIRROR_URLS)
	install -D -m 644 LICENSE $(STAGE_DIR)/pointer-mirrors/usr/local/share/doc/pointer-mirrors/COPYING

# For the test only (TEST_FILES): the base URLs the list should hold,
# in order.
$(BUILD_DIR)/expected-list: config.mk
	mkdir -p $(BUILD_DIR)
	printf '%s\n' $(MIRROR_URLS) > $@
