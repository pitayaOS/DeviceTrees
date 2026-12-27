# Copyright 2026 Alex Garcia
# SPDX-License-Identifier: Apache-2.0

# make                all trees, as build/<platform>/<board>.adt
# make ADTC=<path>    with an adtc that is not in PATH

ADTC ?= adtc
TREES := $(patsubst %.dts,build/%.adt,$(wildcard */*.dts))

all: $(TREES)

build/%.adt: %.dts $(wildcard */*.dtsi)
	@mkdir -p $(@D)
	$(ADTC) -I dts -O adt -o $@ $<

clean:
	rm -f $(TREES)

.PHONY: all clean
