# mcbsd
A lightweight Minecraft launcher for BSD systems

### Features
- Command-line interface
- Minecraft version discovery
- Client and library downloads
- Asset downloads
- File size and SHA-1 verification

### About
mcbsd aims to provide a minimal, native Minecraft launcher for FreeBSD, OpenBSD and NetBSD without relying on Linux compatibility layers.

I've lately been using FreeBSD as my only OS on desktop, and I noticed that there's no offline way to play Minecraft at all! So here it is, my own launcher.

### Usage
To open help message, simply use:
```bash
zig run main.zig -- help
```

Output:
```bash
mcbsd - a lightweight Minecraft launcher for BSD systems

Usage: mcbsd <command> [options]

Commands:
        fetch           List available Minecraft versions
        install         Download Minecraft and its resources
        launch          Run Minecraft
        help            Show this help message

Examples:
        mcbsd fetch
        mcbsd install 1.21.11
```

### Note
Right now, you can't run Minecraft, due to it's the first version.

mcbsd is an independent project and is not affiliated with Mojang or Microsoft.
