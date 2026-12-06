# ESP32 Maker Kit

**One double-click sets up a Windows PC to write, build, flash and publish ESP32 projects, and teaches an AI agent (OpenClaw) how to do it too.**

You describe the gadget. The agent writes the firmware, compiles it, fixes its own errors until it builds clean, flashes your board, and puts the project on GitHub. You only approve the push.

```
 you: "Make a Heltec V3 sketch that shows the time on the OLED and publish it"
  │
  ▼
 OpenClaw ──► esp32-new ──► write code ──► esp32-build ──┐
                              ▲                          │ errors?
                              └──────── fix ◄────────────┘
                                         │ builds clean
                                         ▼
                          esp32-flash (if a board is plugged in)
                                         ▼
                 gh-publish (shows you the changes and asks first)
                                         ▼
                           github.com/you/heltec-clock
```

## What it installs

| Tool | Why |
|---|---|
| **arduino-cli** + Espressif ESP32 core | Compile and upload Arduino sketches (`.ino`) |
| **PlatformIO** + espressif32 platform | Compile and upload bigger projects (`platformio.ini`) |
| **esptool** | Low-level flashing and reading chip info |
| **Git** + **GitHub CLI** | Create repos, commit and push without a browser |
| **Python 3.12** (only if missing) | Needed by PlatformIO and esptool |
| **Kit commands** | `esp32-new`, `esp32-build`, `esp32-flash`, `esp32-ports`, `gh-publish`, `kit-doctor` |
| **OpenClaw skill** `esp32-maker` | Teaches the agent the build-fix loop, board facts and GitHub safety rules |

Supported boards out of the box: **Heltec WiFi LoRa 32 V3 / V4**, **NodeMCU / generic ESP32**, **ESP32-S3**, **ESP32-C3**, or any ESP32 FQBN.

## Install

1. Click **Code → Download ZIP**, then unzip it anywhere.
2. Double-click **`install.bat`**.
3. When it asks, sign in to GitHub in the browser window that opens. *You* do the sign-in; the kit never sees your password.
4. Open a **new** terminal and run `kit-doctor`. Everything should say `[OK]`.

The ESP32 toolchains are large (about 2–3 GB). The first install takes a while.

Options: `install.bat -SkipPlatformIO`, `-SkipArduino`, `-NoGitHub`, `-Quiet`.

## Use it yourself

```bat
esp32-new   -Name LightShow -Board heltec-v3
esp32-build -Path %USERPROFILE%\ESP32-Projects\LightShow -Board heltec-v3
esp32-flash -Path %USERPROFILE%\ESP32-Projects\LightShow -Board heltec-v3 -Monitor
gh-publish  -Path %USERPROFILE%\ESP32-Projects\LightShow -Message "First version" -Pages
```

After installing, an **ESP32 Maker Kit** folder on your Desktop has one-click shortcuts:

| Shortcut | What it does |
|---|---|
| 1 - Install or Update the Kit | Downloads the latest kit from GitHub and installs it |
| 2 - Check Everything | Runs `kit-doctor` |
| 3 - New ESP32 Project | Asks for a name and board, makes a starter project |
| My ESP32 Projects | Opens your projects folder |
| Open LM Studio / Restart OpenClaw | For the local-AI side |
| Cheat Sheet / READ ME FIRST | Quick reference |

You can also grab just that folder: copy `desktop/` to your Desktop and run **1 - Install or Update the Kit**.

## Use it with OpenClaw

If OpenClaw is installed (`%USERPROFILE%\.openclaw`), the installer copies the `esp32-maker` skill into it. Restart OpenClaw, then ask things like:

- "Make a NodeMCU sketch that fades 16 LEDs in a wave. Build it until it's clean."
- "The Heltec V4 is plugged in. Flash it and show me the serial output."
- "Publish it to GitHub as led-wave and turn on Pages."

Works best with a capable coding model (tested idea: Qwen 35B-A3B class or bigger in LM Studio).

## Safety built in

- `gh-publish` **shows what will be pushed and asks first**. Agents are told to wait for the owner's yes.
- It **never force-pushes, rewrites history, or deletes repos**. If GitHub has newer changes, it pulls them in instead of overwriting them.
- The skill tells the agent to keep Wi-Fi passwords and keys out of pushed code (use a git-ignored `secrets.h`).
- **If your agent is reachable from a group chat**, consider signing `gh` in with a [fine-grained token](https://github.com/settings/personal-access-tokens) limited to specific repos, with no delete permission.

## Files

```
install.bat / install.ps1    one-click installer
scripts/                     the kit commands (PowerShell)
bin/                         .cmd shortcuts so the commands work from any terminal
skills/esp32-maker/SKILL.md  the OpenClaw skill
examples/blink-heltec-v3/    OLED + LED example for Heltec V3/V4
desktop/                     the Desktop shortcut folder
CHEATSHEET.txt               quick reference
```

## Uninstall

Remove the `%USERPROFILE%\ESP32-Maker-Kit` folder and its `bin` entry from your user PATH, and delete `%USERPROFILE%\.openclaw\skills\esp32-maker`. Git, GitHub CLI, arduino-cli and Python can be removed from *Settings → Apps*.

## License

MIT
