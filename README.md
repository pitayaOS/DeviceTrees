# DeviceTrees

Device trees for starting macOS's kernel on boards that Apple does not make. The format is Apple's own, the one that iBoot hands to the kernel, not the flattened device tree that Linux uses.

A tree tells the kernel and the drivers what the board has: processor cores, memory, interrupts, and each device with its registers. Our kernel is [pitayaOS/xnu](https://github.com/pitayaOS/xnu).

| Board | File |
|---|---|
| Raspberry Pi 5. Changed NVRAM variables are lost at a restart | `raspberrypi/rpi5.dts` |
| Raspberry Pi 5 with a W25Q128 flash chip on the header for the NVRAM variables | `raspberrypi/rpi5-spi-nvram.dts` |

**A tree alone does not start anything.** It needs a loader that fills in the values below, and the drivers. The loader is not public yet. The drivers for [RP1](https://github.com/pitayaOS/RP1) (USB, Ethernet, fan, header) and for [Wi-Fi and Bluetooth](https://github.com/pitayaOS/InfineonCYW43455) are; those for the rest of the board follow.

## Building

With [adtc](https://github.com/pitayaOS/adtc) in `PATH`, `make` writes `build/raspberrypi/rpi5.adt` and the others. `make ADTC=<path>` uses an adtc that lies elsewhere.

## How the files belong together

- `common/` has what every board needs for macOS.
- Each platform has a folder. Its `.dtsi` files describe a chip or a part of the board, and a `.dts` file puts them together to a board.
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
| `boot-uuid` | UUID of the APFS volume to start from | take it out to start from a RAM disk |
| `serial-number` | the board's own serial number | take it out |
| `supply-milliamps` | what the firmware agreed on with the power supply | take it out |
| `local-mac-address` | Ethernet address of the board | take out the node `ethernet` |
| `wifi-mac-address` | Wi-Fi address of the board | take out the node `cyw43455` |
| `wifi-firmware` | addresses and sizes of the radio chip's three files | take out the node `cyw43455` |
| `local-bd-address`, `bluetooth-firmware` | Bluetooth address, lowest byte first; address and size of the patch file | take out the node `bluetooth` |

The firmware of the radio chip is not ours and not in this repository.

## What was tried

These files have the values of the trees with which three Raspberry Pi 5 run macOS 26.5 every day, but for each board's own values and `knows-low-memory` (below); a program compared them. The tree of `rpi5.dts` itself, filled in, has started macOS in QEMU. On a Pi these very files have not been used yet.

`rp1` leaves out `knows-low-memory`. With it, and with a loader and a boot argument that ask for it, macOS also gets the memory below the kernel. That is an experiment which can destroy data; see [RP1's page](https://github.com/pitayaOS/RP1/blob/main/Documents/RP1.md).

## Security

These trees switch System Integrity Protection off (`lp-sip0` in `common/chosen-nodes.dtsi` sets nearly every flag that the kernel knows, also the one for Apple's internal machines) and allow a system volume without Apple's seal (`lp-sip1`). Our kernel and drivers are not signed by Apple. Whether macOS would start on these boards with parts of the protection on has not been tried.

## Where the values come from

- Addresses, interrupts and clocks of the chips: Raspberry Pi's documents for RP1, what the firmware of a Raspberry Pi 5 hands over, registers read on the boards, and facts from the device tree that Linux runs with on the board (GPL-2.0 OR MIT). No text of that tree is in here.
- The names `brcm,bcm2712-cpu` and `psci-entry-addr`, and what else the kernel's board support asks for, go back to Tanuj Ravi Rao's port of XNU: <https://github.com/tansanrao/xnu>.
- What macOS asks for in `chosen`, `product` and the like: found by starting macOS without it.

## License

Apache License 2.0, see [LICENSE](LICENSE).

Raspberry Pi is a trademark of Raspberry Pi Ltd. This project is not affiliated with Raspberry Pi Ltd or Apple Inc.
