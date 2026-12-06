---
name: esp32-maker
description: Write, compile, flash and publish ESP32 firmware (Heltec WiFi LoRa 32 V3/V4, NodeMCU ESP32, ESP32-S3/C3) and push projects to GitHub, using the ESP32 Maker Kit commands on this Windows PC.
---

# ESP32 Maker

Use this skill when the user wants ESP32 firmware written, fixed, built, flashed,
or a project put on GitHub.

## Commands on this PC (ESP32 Maker Kit)

| Command | What it does |
|---|---|
| `esp32-new -Name MyThing -Board heltec-v3 [-Type platformio]` | New project folder in `%USERPROFILE%\ESP32-Projects` with a working starter sketch |
| `esp32-build -Path <folder> -Board <board>` | Compile. Exit 0 = clean build. Errors printed otherwise |
| `esp32-ports` | List plugged-in boards and COM ports |
| `esp32-flash -Path <folder> -Board <board> [-Port COMx]` | Build and upload |
| `gh-publish -Path <folder> -Message "..." [-Private] [-Pages] [-Yes]` | Commit and push (creates the GitHub repo the first time) |
| `kit-doctor` | Check every tool is installed and GitHub is signed in |

Boards: `heltec-v3`, `heltec-v4`, `nodemcu`, `esp32`, `esp32-s3`, `esp32-c3`, or a full FQBN.
If a command isn't found (OpenClaw running inside WSL), call it as
`powershell.exe -File "$USERPROFILE\ESP32-Maker-Kit\scripts\<name>.ps1" ...`.

Lower-level tools are there too: `arduino-cli`, `python -m platformio`, `python -m esptool`, `git`, `gh`.
Install libraries with `arduino-cli lib install "Name"`, or `lib_deps` in platformio.ini.

## How to work

1. **Build loop.** After writing or changing code, run `esp32-build`. If it fails,
   read the first error, fix it, and build again. Repeat until it builds clean
   (stop after about 8 tries and tell the user what's stuck). Never claim code
   works unless it built.
2. **Flashing.** Only run `esp32-flash` when the user says a board is plugged in.
   If upload fails, tell them to hold BOOT/PRG while it connects or to try a data USB cable.
3. **Board facts.** Heltec V3/V4 are ESP32-S3 with an SX1262 LoRa radio and a 128x64
   SSD1306 OLED (SDA 17, SCL 18, RST 21, and Vext on GPIO 36 must be LOW to power it).
   White LED on GPIO 35. PRG button on GPIO 0. Check `arduino-cli board listall heltec`
   if unsure of a board name.
4. **Keep it small.** ESP32 RAM is tight: prefer `PROGMEM`/`F()` strings, avoid big
   `String` concatenation in loops, and watch the "Global variables use..." line.

## GitHub rules (important)

- **Ask the owner before pushing.** Show the repo name, the commit message and the
  list of changed files, and wait for a clear yes. Only add `-Yes` after they say yes.
- If the request came from a group chat, only the PC's owner can approve a push.
- **Never** delete a repository, force-push (`--force`), rewrite history, or change
  repo settings other than turning on Pages when asked.
- Write commit messages that say what changed in plain words, e.g.
  "Add OLED status screen and fix Wi-Fi reconnect".
- Every new project gets a README that says what it does, which board, and how to build it.
- Never put Wi-Fi passwords, API keys or tokens in code that gets pushed. Use a
  `secrets.h` file listed in `.gitignore`, and tell the user to fill it in.
