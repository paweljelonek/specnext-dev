# specnext-dev

> **Early version** — work in progress, expect breaking changes.

Development environment for ZX Spectrum Next — Z80N assembly and C, ZEsarUX/CSpect emulators, tape and NEX file tools. Supports ZX Spectrum Next and N-GO.

## Structure

```
specnext-dev/
├── .env               — local configuration (git-ignored, copy from .env.dist)
├── .env.dist          — configuration template
├── .gitignore
├── LICENSE
├── setup-specnext-dev.sh — install all tools (Linux Mint / Ubuntu / Debian)
└── Makefile           — build and run projects
```

Projects live separately in `~/Projects/specnext-projects/` — each as its own git repository.

## Languages

| Language  | Toolchain            | Output       |
|-----------|----------------------|--------------|
| Z80N ASM  | sjasmplus            | .nex         |
| C         | z88dk (+zxn target)  | .tap         |
| C         | SDCC (z80 backend)   | .tap / .bin  |

The Makefile auto-detects the project type — if `main.asm` is present it uses sjasmplus, if `main.c` is present it uses z88dk.

## Quick start

### 1. Install tools

```bash
./setup-specnext-dev.sh
```

Installs: sjasmplus, z88dk, SDCC, ZEsarUX, bas2tap, bin2tap, DeZog (VS Code).

Tools are installed in three locations:

| Location            | What                                                       |
|---------------------|------------------------------------------------------------|
| system (apt)        | `sdcc`, `nasm`, `zesarux`, `dotnet-sdk-8.0`               |
| `~/.specnext-dev/`  | source builds and archives (sjasmplus, z88dk, CSpect, etc.)|
| `~/.local/bin/`     | compiled binaries and wrappers                             |

> **Note:** CSpect, Vortex Tracker II and the official Next SD image/ROMs
> require manual download — see links below.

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
| DeZog        | VS Code debugger extension for Z80 (maziac.dezog)       | https://github.com/maziac/DeZog                  |
| Vortex Tracker II | AY music tracker (manual download)                 | https://github.com/ivanpirog/vortextracker       |

## VS Code Extensions

| Extension        | Description                                              | ID                        |
|------------------|----------------------------------------------------------|---------------------------|
| DeZog            | Z80 debugger with ZEsarUX/CSpect integration             | maziac.dezog              |
| Z80 Assembly     | Z80/Z80N syntax highlighting and snippets                | maziac.z80-asm-meter      |
| sjasmplus        | sjasmplus syntax highlighting                            | theNestruo.z80-asm        |
| Z80 Macro-Assembler | Language support for sjasmplus                        | mborik.z80-macroasm       |
| Hex Editor       | View and edit binary files (.nex, .tap, .bin)            | ms-vscode.hexeditor       |
| GitLens          | Enhanced git integration                                 | eamodio.gitlens           |

Install all at once:

```bash
code --install-extension maziac.dezog
code --install-extension maziac.z80-asm-meter
code --install-extension theNestruo.z80-asm
code --install-extension mborik.z80-macroasm
code --install-extension ms-vscode.hexeditor
code --install-extension eamodio.gitlens
```

## Contributing

Feel free to use this, copy it, hack it, break it, fix it — do whatever you want with it. I hope it saves you some time getting started on Spectrum Next.

If you run into a bug, have an idea for improvement, or just want to share what you built with it — drop me a line. All feedback welcome.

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

MIT — see [LICENSE](LICENSE)

## Author

**Paweł Jelonek** — pawel.jelonek [at] gmail [dot] com
