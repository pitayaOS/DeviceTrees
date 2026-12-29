# Using the trees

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

## Memory below the kernel

`rp1` leaves out `knows-low-memory`. With it, and with a loader and a boot argument that ask for it, macOS also gets the memory below the kernel. **That can destroy data**; see [RP1's page](https://github.com/pitayaOS/RP1/blob/main/Documents/RP1.md).

## Where the values come from

- Addresses, interrupts and clocks of the chips: Raspberry Pi's documents for RP1, what the firmware of a Raspberry Pi 5 hands over, registers read on the boards, and facts from the device tree that Linux runs with on the board (GPL-2.0 OR MIT). No text of that tree is in here.
- The names `brcm,bcm2712-cpu` and `psci-entry-addr`, and what else the kernel's board support asks for, go back to Tanuj Ravi Rao's port of XNU: <https://github.com/tansanrao/xnu>.
- What macOS asks for in `chosen`, `product` and the like: found by starting macOS without it.
