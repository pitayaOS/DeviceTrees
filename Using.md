# Using the trees

## How the files belong together

- `common/` has what every board needs for macOS.
- Each platform has a folder. Its `.dtsi` files describe a chip or a part of the board, and a `.dts` file puts them together to a board.
- The three trees for Apple's installer and the macOS that it installs (`rpi5-macos*.dts`) share `rpi5-macos-chosen.dtsi` and `rpi5-macos-nodes.dtsi`. In them the board names itself as Apple's virtual Mac, because Apple approves an installation only for a machine that it knows.
- An included file stands for its text. A file with properties comes before those with nodes, because a node's properties come before its children.

For a new board, write a `.dts` that includes the files of `common/` and those of its chips, and adds what is special about the board. For a new platform, add a folder.

## What the loader fills in

These values belong to one board or one start, so they are not in the files. Each is a placeholder: a text, with the flag that Apple's format has for this. The text says what is wanted and how many bytes it has: `loader/dram-size/0x8`. The loader puts the value in its place and clears the flag. **The kernel must not get a tree with a placeholder left in it.** Numbers are little-endian.

| Placeholder | Value | Without it |
|---|---|---|
| `dram-size` | end of the memory less `dram-base` | required |
| `pram` | physical address and size (0x80000) of the panic log | required |
| `random-seed` | 256 random bytes from the chip's generator | required |
| `psci-entry-addr` | physical address of the code that a processor core starts with | required |
| `utc-time` | seconds since 1970 when the kernel starts | required |
| `nvram-current-bank`, `nvram-proxy-data` | the newest bank of NVRAM variables, and its number | required |
| `pin-layout` | `c0` or `d0`, the stepping of the BCM2712 | required |
| `reg` of the node `vram`, where a tree has it. **Not a placeholder:** with the 0 that is in the file macOS does not start, and another wrong address is not noticed | address of the memory for pictures, see "Memory for pictures" | take out the node `vram` |
| `boot-uuid` | UUID of the APFS volume to start from | take it out to start from a RAM disk |
| `serial-number` | the board's own serial number | take it out |
| `supply-milliamps` | what the firmware agreed on with the power supply | take it out |
| `local-mac-address` | Ethernet address of the board | take out the node `ethernet` |
| `wifi-mac-address` | Wi-Fi address of the board | take out the node `cyw43455` |
| `wifi-firmware` | addresses and sizes of the radio chip's three files | take out the node `cyw43455` |
| `local-bd-address`, `bluetooth-firmware` | Bluetooth address, lowest byte first; address and size of the patch file | take out the node `bluetooth` |

These are only in the trees for Apple's installer and the macOS that it installs. An approval is the file with which Apple allows an installation for one machine (`apticket.der`); its fingerprint is a SHA-384.

| Placeholder | Value | Without it |
|---|---|---|
| `unique-chip-id` | the machine's number for Apple (ECID), always the same for a board | required |
| `recovery-disk`, `ramdisk` | physical address and size of the disk in memory | required |
| `boot-nonce` | the variable `com.apple.System.boot-nonce`, as a number | required |
| `boot-manifest-hash`, `sfr-manifest-hash` | fingerprint of the approval of what is started, and of that of the iBoot in the flash chip | required |
| `apfs-preboot-uuid` | UUID of the volume group of the installed macOS. In `rpi5-macos.dts`, `boot-uuid` is the same | required |
| `boot-objects-path`, `root-snapshot-name` | the folder on the Preboot volume with the files for the start, and the snapshot of the system volume | required |
| `system-volume-auth-blob`, `base-system-volume-auth-blob` | the seals in `root_hash.img4` and `base_system_root_hash.img4` | required |
| `trust-caches` | physical address and size of the lists of programs that count as Apple's | required |
| `local-policy` | physical address and size of the local policy's manifest | take it out |
| `pitaya-nor-owner`, and all in the node `pitaya-nor` | the partition of the drive that stands in for the flash chip, see [PitayaNOR](https://github.com/pitayaOS/PitayaNOR); [planckBoot](https://github.com/pitayaOS/planckBoot) fills it in, or takes the node out if there is a chip | take out both |
| `lp-nsih` and the others with `lp-` | the values of that name in the local policy | take out what the policy does not say |

The firmware of the radio chip is not ours and not in this repository.

## Memory for pictures

A node `vram` is memory in which macOS's pictures lie, so that the [display driver](https://github.com/pitayaOS/BroadcomBCM2712/blob/main/Documents/BroadcomBCM2712Display.md) can show them without a copy. Without it the display works, but every picture is copied.

**It is only for [planckBoot](https://github.com/pitayaOS/planckBoot), or a loader that does the same:**

- It puts the address of free memory into the first 8 of the 12 bytes of `reg`. In the file the address is 0, and only the length, 256 MiB, is given.
- It gives the kernel none of that memory.
- It takes the node out on a C0 or C1 chip, whose display cannot use it, and where the length does not fit.

**With any other loader, leave it out.** While the address is 0, the kernel stops as it starts. Any other address macOS takes without looking at it: if that memory is in use, two sides write to the same place, which can destroy data.

| Tree | `vram` |
|---|---|
| `rpi5-macos.dts` | is in it. With a loader other than planckBoot, take out the line that includes `bcm2712-vram.dtsi` |
| `rpi5.dts`, `rpi5-spi-nvram.dts` | is not in it. With planckBoot, take the `//` away before that line |
| `rpi5-macos-recovery.dts`, `rpi5-macos-update.dts` | is not in it, and not needed |

## SD cards

The slot for the SD card is the node `sdhci`, in the file `raspberrypi/bcm2712-sdhci.dtsi`. No tree has it switched on. With it, and with the driver `BroadcomBCM2712SDHCI` in the kernel collection, a macOS that runs from an NVMe drive shows the card in the slot. Installing macOS on a card and starting it from one are not supported yet.

To switch it on, take the `//` away before the line with `bcm2712-sdhci.dtsi`:

- in `rpi5.dts` or `rpi5-spi-nvram.dts`,
- or in `rpi5-macos-nodes.dtsi` for the macOS that Apple's installer has put on the drive. Build only that tree so, with `make build/raspberrypi/rpi5-macos.adt`: the trees for Recovery and the installer share this file, and are to stay without the slot.

The property `cards` of the node says whether macOS may write:

| `cards` | What it does |
|---|---|
| missing, or any text but `"all"` | Every card shows, and **none is ever written to** |
| `"all"` | Every card shows. On a D0 chip macOS can write to every one; on a C0 or C1 chip it only reads |

**With `"all"` on a D0 chip macOS can change and erase every card in the slot,** also one with the loader or a Linux on it. The card that the Pi was started from shows as an internal disk, so it is easily taken for the Pi's own drive in Disk Utility. macOS does not change a Linux partition by itself, but on the small FAT partition of such a card it may put hidden files, as every Mac does.

- **If macOS asks whether to initialize a card, choose Ignore,** unless the card is to be erased. It asks when it cannot read what is on it, as with a card for Linux.
- A card can be put in while macOS runs, and shows by itself. **Experimental:** if it does not show, restart. Eject a card before you take it out.
- Without a card macOS starts as usual.

## Memory below the kernel

`rp1` leaves out `knows-low-memory`. With it, and with a loader and a boot argument that ask for it, macOS also gets the memory below the kernel. **That can destroy data**; see [RP1's page](https://github.com/pitayaOS/RP1/blob/main/Documents/RP1.md).

## Where the values come from

- Addresses, interrupts and clocks of the chips: Raspberry Pi's documents for RP1, what the firmware of a Raspberry Pi 5 hands over, registers read on the boards, and facts from the device tree that Linux runs with on the board (GPL-2.0 OR MIT). No text of that tree is in here.
- The names `brcm,bcm2712-cpu` and `psci-entry-addr`, and what else the kernel's board support asks for, go back to Tanuj Ravi Rao's port of XNU: <https://github.com/tansanrao/xnu>.
- What macOS asks for in `chosen`, `product` and the like: found by starting macOS without it.
