// Battery charge limit for ASUS B1402CBA (BIOS 317). Darwin only.
// Does nothing by itself: BBAsusChargeLimit.kext calls SETL/GETL on request.
// EC registers (from DSDT ATKD.SRSC): 038F limit, 07E7 mode bits 7:6, 07E5 start, 07E6 stop.
DefinitionBlock ("", "SSDT", 2, "B1402", "CHGLIMIT", 0x00000000)
{
    External (_SB_.ATKD.SRSC, MethodObj)            // 1 argument
    External (_SB_.PC00.LPCB.EC0_.RR_M, MethodObj)  // 1 argument

    Scope (\_SB)
    {
        Device (CHGL)
        {
            Name (_HID, "CHGL0000")
            Method (_STA, 0, NotSerialized)
            {
                If (_OSI ("Darwin"))
                {
                    If ((CondRefOf (\_SB.ATKD.SRSC) && CondRefOf (\_SB.PC00.LPCB.EC0.RR_M)))
                    {
                        Return (0x0F)
                    }
                }

                Return (Zero)
            }

            // Returns 038F << 24 | 07E7 << 16 | 07E5 << 8 | 07E6, or 0xFFFFFFFF on EC timeout
            Method (GETL, 0, Serialized)
            {
                Local0 = \_SB.PC00.LPCB.EC0.RR_M (0x038F)
                Local1 = \_SB.PC00.LPCB.EC0.RR_M (0x07E7)
                Local2 = \_SB.PC00.LPCB.EC0.RR_M (0x07E5)
                Local3 = \_SB.PC00.LPCB.EC0.RR_M (0x07E6)
                If ((((Local0 > 0xFF) || (Local1 > 0xFF)) || ((Local2 > 0xFF) || (Local3 > 0xFF))))
                {
                    Return (0xFFFFFFFF)
                }

                Return (((Local0 << 0x18) | ((Local1 << 0x10) | ((Local2 << 0x08) | Local3))))
            }

            // Arg0 = 80 or 100. Returns 0 when sent, 1 bad value, 2 EC timeout. Caller verifies with GETL.
            Method (SETL, 1, Serialized)
            {
                If (((Arg0 != 0x50) && (Arg0 != 0x64)))
                {
                    Return (One)
                }

                // Probe the EC first: SRSC itself does not check for a failed read
                Local0 = \_SB.PC00.LPCB.EC0.RR_M (0x07E7)
                If ((Local0 > 0xFF))
                {
                    Return (0x02)
                }

                \_SB.ATKD.SRSC (Arg0)               // ASUS' own path, also used by MyASUS
                Return (Zero)
            }
        }
    }
}
