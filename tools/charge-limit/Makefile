# Build on macOS with the Xcode command line tools. MacKernelSDK is fetched on first build.
SDK    ?= MacKernelSDK
SDKREV := 3f750085caa17ec3a7880f11c11bf4f48cd6a164
OUT    := build
KEXT   := $(OUT)/BBAsusChargeLimit.kext

KFLAGS := -arch x86_64 -mmacosx-version-min=11.0 -std=c++17 -O2 -Wall -Wextra -Wno-unused-parameter \
          -mkernel -fapple-kext -fno-builtin -fno-common -fno-exceptions -fno-rtti -fno-use-cxa-atexit -nostdinc \
          -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT -isystem $(SDK)/Headers

CLICC   := xcrun clang -arch x86_64 -mmacosx-version-min=12.0 -O2 -Wall -Wextra
CLILIBS := -framework IOKit -framework CoreFoundation

all: $(KEXT) $(OUT)/chargelimit $(OUT)/install.sh $(OUT)/io.github.baobaoit.chargelimit.plist

$(SDK):
	git clone https://github.com/acidanthera/MacKernelSDK $@
	git -C $@ checkout -q $(SDKREV)

$(KEXT): kext/BBAsusChargeLimit.cpp kext/Info.plist | $(SDK)
	rm -rf $@ && mkdir -p $@/Contents/MacOS
	xcrun clang++ $(KFLAGS) -c kext/BBAsusChargeLimit.cpp -o $(OUT)/BBAsusChargeLimit.o
	xcrun clang++ -arch x86_64 -mmacosx-version-min=11.0 -nostdlib -Xlinker -kext \
		-L$(SDK)/Library/x86_64 $(OUT)/BBAsusChargeLimit.o -lkmod -o $@/Contents/MacOS/BBAsusChargeLimit
	@! xcrun nm -u $@/Contents/MacOS/BBAsusChargeLimit | grep cxa_atexit || { echo "not loadable in the kernel:" \
		"add '-mllvm -disable-atexit-based-global-dtor-lowering' to KFLAGS and rebuild"; rm -rf $@; exit 1; }
	cp kext/Info.plist $@/Contents/
	plutil -lint $@/Contents/Info.plist

$(OUT)/chargelimit: cli/chargelimit.c
	mkdir -p $(OUT)
	$(CLICC) $< -o $@ $(CLILIBS)

$(OUT)/install.sh: install.sh
	mkdir -p $(OUT)
	cp $< $@

$(OUT)/io.github.baobaoit.chargelimit.plist: cli/io.github.baobaoit.chargelimit.plist
	mkdir -p $(OUT)
	plutil -lint $<
	cp $< $@

# Test program, never installed: checks the kext's own root and value checks
rootcheck: $(OUT)/rootcheck

$(OUT)/rootcheck: tests/rootcheck.c
	mkdir -p $(OUT)
	$(CLICC) $< -o $@ $(CLILIBS)

# Install what is already in build/, without rebuilding it. The kext itself is loaded by OpenCore.
install:
	sudo sh $(OUT)/install.sh install

uninstall:
	sudo sh $(OUT)/install.sh uninstall

clean:
	rm -rf $(OUT)

.PHONY: all rootcheck install uninstall clean
