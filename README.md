# NanoOS

An ultra-lightweight, bare-metal 16-bit x86 operating system written from zero in NASM assembly.

## Overview

**NanoOS** is a hobbyist operating system that boots directly from a 512-byte boot sector without any underlying OS, runtime, or external libraries. The entire compiled floppy image (`nanoos.img`) takes up only **2 KB** (2,048 bytes).

- **Architecture:** 16-bit x86 (Real Mode)
- **Language:** x86 Assembly (NASM)
- **Image Size:** 2 KB
- **Current Version:** v0.1

## Project Structure

```text
NanoOS/
├── nanoos.asm   # Main bootloader and kernel source code
├── nanoos.img   # Compiled 2 KB bootable raw binary image
└── README.md    # Project documentation
```

## How It Works

1. **Booting:** The BIOS loads the first 512-byte sector (with the `0x55AA` boot signature) from the floppy image into memory at `0x7C00`.
2. **Kernel Load:** The bootloader reads the remaining kernel sectors from the disk into RAM using BIOS interrupt `int 0x13` and jumps to the kernel entry point.
3. **Interactive Shell:** The kernel initializes video text mode (`int 0x10`) and runs an interactive command loop reading keyboard input via `int 0x16`.

## Built-in Commands

Once booted into the `NanoOS>` prompt, you can use the following commands:

| Command | Description |
| :--- | :--- |
| `help` | Display the list of available shell commands |
| `info` | Show kernel version, CPU mode, and build details |
| `cls` | Clear the terminal screen |
| `reboot` | Perform a warm system reboot |

## Build & Run

### Prerequisites
- [NASM](https://www.nasm.us/) (Netwide Assembler)
- [QEMU](https://www.qemu.org/) (`qemu-system-i386`)

### 1. Compile from Source
Assemble `nanoos.asm` into a raw binary image:
```bash
nasm -f bin nanoos.asm -o nanoos.img
```

### 2. Run in QEMU
Boot the compiled image as a virtual floppy disk:
```bash
qemu-system-i386 -m 512 -fda nanoos.img
```

*(Optional)* On Windows, you can automate building and running with a simple `.bat` script:
```bat
@echo off
nasm -f bin nanoos.asm -o nanoos.img
qemu-system-i386 -m 512 -fda nanoos.img
```

## Roadmap (Planned Features)

- [ ] Colored text output and custom BIOS color attributes
- [ ] PC Speaker sound effects (`beep` command)
- [ ] Simple built-in text mini-game
- [ ] Basic calculator / memory viewer commands

## License

This project is open-source and free to use for learning, testing, and experimentation.