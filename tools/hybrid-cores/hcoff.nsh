@echo -off
# hcoff.nsh - start macOS once with IntelHybridCores off (-hcoff).
# Run it from the OpenCore picker: Space, "UEFI Shell", fs0:\hcoff.nsh
# The text below must equal boot-args in config.plist plus " -hcoff".
# Update it whenever boot-args changes. The next normal start uses config.plist again.
setvar boot-args -guid 7C436110-AB2A-4BBB-A880-FE41995C9F82 -bs -rt -nv ="-v keepsyms=1 -allow3d -disablegfxfirmware -igfxdvmt -btleadv revcpu=1 -hcoff"
if %lasterror% ne 0 then
  echo "FAILED: boot-args was not changed. Do not start macOS from here to test -hcoff."
  goto END
endif
dmpstore boot-args -guid 7C436110-AB2A-4BBB-A880-FE41995C9F82
echo "IntelHybridCores is off for the next start only. Now choose macOS in the picker."
stall 5000000
exit
:END
