# specnext-dev

> **Unstable / ZX Spectrum Next variant** - this is very early stage software. Things may not work or may behave unstably.
> Significant breaking changes should be expected at any time. **Use at your own risk.**

Development environment for ZX Spectrum Next - Z80N assembly and C, ZEsarUX/CSpect emulators, tape and NEX file tools. Supports ZX Spectrum Next and N-GO.

## Structure

```
specnext-dev/
├── .env                  - local configuration (git-ignored, copy from .env.dist)
├── .env.dist             - configuration template
├── .gitignore
├── LICENSE
├── setup-specnext-dev.sh - install all tools (Linux Mint / Ubuntu / Debian)
├── Makefile              - build and run projects
└── examples/             - ready-to-run examples to verify the setup
    ├── Makefile
    ├── hello-asm/        - Hello World in Z80N assembly (sjasmplus → .nex)
    │   └── main.asm
    └── hello-c/          - Hello World in C (z88dk +zxn → .tap)
        └── main.c
```

Projects live separately in `~/Projects/specnext-projects/` - each as its own git repository.

## Examples

The `examples/` directory contains minimal working programs to verify your setup.

```bash
cd examples

make hello-asm      # build assembly example  → hello-asm/main.nex
make hello-c        # build C example         → hello-c/main.tap

make run-asm        # build and launch hello-asm in ZEsarUX
make run-c          # build and launch hello-c in ZEsarUX

make                # build all examples
make clean          # remove all build artifacts
```

| Example     | Language | Toolchain          | Output       | What it does                    |
|-------------|----------|--------------------|--------------|----------------------------------|
| hello-asm   | Z80N ASM | sjasmplus          | main.nex     | Prints text via ROM, hangs after |
| hello-c     | C        | z88dk (+zxn)       | main.tap     | printf via z88dk stdio, hangs after |

## Languages

| Language  | Toolchain            | Output       |
|-----------|----------------------|--------------|
| Z80N ASM  | sjasmplus            | .nex         |
| C         | z88dk (+zxn target)  | .tap         |
| C         | SDCC (z80 backend)   | .tap / .bin  |

The Makefile auto-detects the project type - if `main.asm` is present it uses sjasmplus, if `main.c` is present it uses z88dk.

## Quick start

### 1. Install tools

```bash
./setup-specnext-dev.sh
```

Installs: sjasmplus, z88dk, SDCC, ZEsarUX, bas2tap, bin2tap, DeZog (Visual Studio Code).

Tools are installed in three locations:

| Location            | What                                                       |
|---------------------|------------------------------------------------------------|
| system (apt)        | `sdcc`, `nasm`, `zesarux`, `dotnet-sdk-8.0`               |
| `~/.specnext-dev/`  | source builds and archives (sjasmplus, z88dk, CSpect, etc.)|
| `~/.local/bin/`     | compiled binaries and wrappers                             |

> **Note:** CSpect, Vortex Tracker II and the official Next SD image/ROMs
> require manual download - see links below.

### 2. Configure

Copy `.env.dist` to `.env` and adjust the path:

```bash
cp .env.dist .env
```

```env
NEXT_PROJECTS=/home/you/Projects/specnext-projects
```

### 3. New project

**Assembly:**
```bash
mkdir ~/Projects/specnext-projects/my-project
cd ~/Projects/specnext-projects/my-project
git init
echo -e "*.nex\n*.tap\n*.bin\n*.sym\n*.map\n*.o" > .gitignore
# create main.asm and start coding
```

**C:**
```bash
mkdir ~/Projects/specnext-projects/my-project
cd ~/Projects/specnext-projects/my-project
git init
echo -e "*.nex\n*.tap\n*.bin\n*.sym\n*.map\n*.o" > .gitignore
# create main.c and start coding
```

### 4. Build and run

```bash
make PROJECT=my-project               # build (auto-detects ASM or C)
make run PROJECT=my-project           # build and launch in ZEsarUX
make run-cspect PROJECT=my-project    # build and launch in CSpect
make clean PROJECT=my-project         # remove build artifacts
make list                             # list available projects
```

## Tools

| Tool         | Description                                             | Link                                             |
|--------------|---------------------------------------------------------|--------------------------------------------------|
| sjasmplus    | Z80N assembler with Next extensions (default)           | https://github.com/z00m128/sjasmplus             |
| z88dk / zcc  | C compiler and toolchain, target: +zxn                  | https://github.com/z88dk/z88dk                   |
| sdcc         | Small Device C Compiler with Z80 backend                | https://sdcc.sourceforge.net/                    |
| zesarux      | ZX Spectrum Next emulator, Linux native                 | https://github.com/chernandezba/zesarux          |
| cspect       | Spectrum Next emulator via .NET (manual download)       | https://dailly.blogspot.com/                     |
| bas2tap      | BASIC to TAP file converter                             | https://github.com/speccytools/bas2tap            |
| bin2tap      | Binary to TAP file converter                            | https://github.com/speccytools/bin2tap            |
| DeZog        | Visual Studio Code debugger extension for Z80 (maziac.dezog)       | https://github.com/maziac/DeZog                  |
| Vortex Tracker II | AY music tracker (manual download)                 | https://github.com/ivanpirog/vortextracker       |

## Visual Studio Code Extensions (suggested)

| Extension           | Description                                           | ID                     | Link                                                                              |
|---------------------|-------------------------------------------------------|------------------------|-----------------------------------------------------------------------------------|
| DeZog               | Z80 debugger with ZEsarUX/CSpect integration          | maziac.dezog           | https://marketplace.visualstudio.com/items?itemName=maziac.dezog                  |
| Z80 Assembly        | Z80/Z80N syntax highlighting and snippets             | maziac.z80-asm-meter   | https://marketplace.visualstudio.com/items?itemName=maziac.z80-asm-meter          |
| sjasmplus           | sjasmplus syntax highlighting                         | theNestruo.z80-asm     | https://marketplace.visualstudio.com/items?itemName=theNestruo.z80-asm            |
| Z80 Macro-Assembler | Language support for sjasmplus                        | mborik.z80-macroasm    | https://marketplace.visualstudio.com/items?itemName=mborik.z80-macroasm           |
| Hex Editor          | View and edit binary files (.nex, .tap, .bin)         | ms-vscode.hexeditor    | https://marketplace.visualstudio.com/items?itemName=ms-vscode.hexeditor           |
| GitLens             | Enhanced git integration                              | eamodio.gitlens        | https://marketplace.visualstudio.com/items?itemName=eamodio.gitlens               |

Install all at once:

```bash
code --install-extension maziac.dezog
code --install-extension maziac.z80-asm-meter
code --install-extension theNestruo.z80-asm
code --install-extension mborik.z80-macroasm
code --install-extension ms-vscode.hexeditor
code --install-extension eamodio.gitlens
```

## File Formats

| Format | Description                                              | ZEsarUX | CSpect |
|--------|----------------------------------------------------------|---------|--------|
| .nex   | ZX Spectrum Next executable — preferred format for Next  | yes     | yes    |
| .tap   | Tape image — classic Spectrum format, widely supported   | yes     | yes    |
| .tzx   | Tape image with timing data — more accurate than .tap    | yes     | yes    |
| .sna   | Snapshot — 48K/128K memory state dump                    | yes     | yes    |
| .z80   | Snapshot — alternative format, supports 128K             | yes     | yes    |
| .szx   | Snapshot — extended format with Next state support       | yes     | yes    |
| .dsk   | Disk image — +3 disk format                              | yes     | yes    |
| .mdr   | Microdrive cartridge image                               | yes     | no     |
| .nxd   | Next SD card image                                       | yes     | yes    |

> `.nex` is the recommended output format for Spectrum Next projects — it supports Next-specific features like layers, sprites and extended memory.

## Where to get the hardware

| Device          | Description                                              | Link                                        |
|-----------------|----------------------------------------------------------|---------------------------------------------|
| ZX Spectrum Next | Official FPGA-based Spectrum Next (Issue 2)             | https://www.specnext.com/                   |
| N-GO            | Alternative Spectrum Next compatible board               | https://www.bytedelight.com/                |
| Kickstarter archive | Original campaign page (for reference)              | https://www.kickstarter.com/projects/spectrumnext/zx-spectrum-next |

> The ZX Spectrum Next is produced in limited runs — check the official site and community forums for availability.

## Contributing

Feel free to use this, copy it, hack it, break it, fix it - do whatever you want with it. I hope it saves you some time getting started on Spectrum Next.

If you run into a bug, have an idea for improvement, or just want to share what you built with it - drop me a line. All feedback welcome.

pawel.jelonek [at] gmail [dot] com

## Links

- [ZX Spectrum Next Dev Wiki](https://wiki.specnext.dev/)
- [Z80N Instruction Set](https://wiki.specnext.dev/Extended_Z80_instruction_set)
- [Next Hardware Reference](https://www.specnext.com/tbblue-io-port-system/)
- [NextZXOS Programmers Manual](https://wiki.specnext.dev/NextZXOS)
- [z88dk Spectrum Next target](https://github.com/z88dk/z88dk/wiki/Platform---ZX-Spectrum-Next)
- [sjasmplus documentation](https://z00m128.github.io/sjasmplus/documentation.html)
- [Next SD image / ROMs](https://www.specnext.com/downloads/)
- [Spectrum Next community](https://spectrumnext.boards.net/)

## License

MIT - see [LICENSE](LICENSE)

## Author

**Paweł Jelonek** - pawel.jelonek [at] gmail [dot] com
