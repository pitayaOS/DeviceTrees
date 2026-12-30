# DeviceTrees

Device trees for starting macOS's kernel on boards that Apple does not make. The format is Apple's own, the one that iBoot hands to the kernel, not the flattened device tree that Linux uses.

| Board | File |
|---|---|
| Raspberry Pi 5. Changed NVRAM variables are lost at a restart | `raspberrypi/rpi5.dts` |
| Raspberry Pi 5 with a W25Q128 flash chip on the header for the NVRAM variables | `raspberrypi/rpi5-spi-nvram.dts` |
| The same with the chip laid out as on a Mac, or with [PitayaNOR](https://github.com/pitayaOS/PitayaNOR)'s partition in its place, for macOS Recovery, from which Apple's installer starts | `raspberrypi/rpi5-macos-recovery.dts` |
| The same for the second stage of Apple's installer | `raspberrypi/rpi5-macos-update.dts` |
| The same for the macOS that it has installed | `raspberrypi/rpi5-macos.dts` |

A tree needs a loader, which fills in what belongs to one board or one start, such as [planckBoot](https://github.com/pitayaOS/planckBoot), and the [kernel](https://github.com/pitayaOS/xnu) with its drivers.

## Building

With [adtc](https://github.com/pitayaOS/adtc) in `PATH`, `make` writes `build/raspberrypi/rpi5.adt` and the others. `make ADTC=<path>` uses an adtc that lies elsewhere.

[Using.md](Using.md) says how the files belong together, how to add a board, and what the loader fills in.

## Security

These trees switch System Integrity Protection off and allow a system volume without Apple's seal (`lp-sip0` and `lp-sip1` in `/chosen/asmb`), as the kernel and the drivers are not signed by Apple.

## License

Apache License 2.0, see [LICENSE](LICENSE).

Raspberry Pi is a trademark of Raspberry Pi Ltd. This project is not affiliated with Raspberry Pi Ltd or Apple Inc.
