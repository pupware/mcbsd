# mcbsd
A lightweight Minecraft launcher for BSD systems

### Features
- Command-line interface
- Minecraft version discovery
- Client and library downloads
- Asset downloads
- File size and SHA-1 verification
- Multiple installed Minecraft versions
- Local launch using saved version metadata
### About
mcbsd aims to provide a minimal, native Minecraft launcher for FreeBSD, OpenBSD and NetBSD without relying on Linux compatibility layers.

I've lately been using FreeBSD as my only OS on desktop, and I noticed that there's no offline way to play Minecraft at all! So here it is, my own launcher.

### Usage
Build from the repository root:
```bash
zig build-exe src/main.zig -fstrip -O ReleaseSmall --name mcbsd
./mcbsd help
```

Output:
```bash
mcbsd - a lightweight Minecraft launcher for BSD systems

Usage: mcbsd <command> [options]

Commands:
        fetch           List available Minecraft versions
        install         Download Minecraft and its resources
        list            List installed Minecraft versions
        launch          Run Minecraft
        config          Show configuration file contents
        help            Show this help message

Examples:
        mcbsd fetch
        mcbsd install 1.21.11
```

### Screenshots
Minecraft 1.21.11 running natively on FreeBSD:
![FreeBSD gameplay](images/freebsd.png)

Minecraft 1.21.11 running natively on OpenBSD:
![OpenBSD gameplay](images/openbsd.png)

### AI
No AI-generated code

### Status
Experimental

mcbsd is an independent project and is not affiliated with Mojang or Microsoft.
