# Vanguard CPU Limiter (League of Legends)

*[Leia em Português](README.pt-BR.md)*

A lightweight PowerShell script that automatically adjusts the **CPU priority** and **affinity** of Riot Vanguard processes (`vgc.exe` and `vgtray.exe`) whenever League of Legends is running.

Built for PCs with fewer CPU cores/threads that suffer from stuttering or 100% CPU spikes during matches — so you don't have to manually change priority and affinity in Task Manager every time the game restarts.

## How It Works

- Runs silently in the background from Windows startup via **Task Scheduler**.
- Checks every few seconds (default: `5s`) whether `LeagueClient` or `League of Legends` is running.
- When the game is detected, applies and maintains your configured priority and CPU core affinity on `vgc.exe` and `vgtray.exe`.
- Reloads `config.json` automatically whenever edited — no need to restart your PC or the scheduled task.

## Suggested Settings by Hardware

During installation, the script detects how many logical processors (threads) your CPU has and lets you pick your own settings. Starting points:

| CPU (threads) | Suggested Priority | Suggested `CpuCores` | Goal |
| --- | --- | --- | --- |
| **4 threads** (e.g., older i3/i5) | `Idle` or `BelowNormal` | `[0]` or `[3]` | Free up 3 full threads for the game |
| **6–8 threads** | `BelowNormal` | `[5]` or `[6, 7]` | Isolate Vanguard on the last threads with lower disconnect risk |
| **12+ threads** | `BelowNormal` or `Normal` | Last 2 threads (e.g., `[10, 11]`) | Reduce scheduling contention on primary cores |

> **Tip:** If Vanguard disconnects or throws errors mid-match, the selected core is likely saturated. Switch `Priority` from `Idle` to `BelowNormal` or assign an extra core in `CpuCores`.

## Installation

1. Clone this repository or download it via **Code > Download ZIP** and extract the folder:

```powershell
git clone [https://github.com/3mersonCarvalho/vanguard-cpu-limiter.git](https://github.com/3mersonCarvalho/vanguard-cpu-limiter.git)
cd vanguard-cpu-limiter
```

2. Open **Windows Terminal** or **PowerShell** as **Administrator** inside that folder and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\Instalar.ps1
```

3. Follow the prompts to choose priority, CPU core indices, and check interval.

The script installs to `C:\Scripts\VanguardLimiter` and starts immediately.

## Changing Settings Later

- **Via installer:** run `Instalar.ps1` again as Administrator to reconfigure interactively.
- **Manually:** edit `C:\Scripts\VanguardLimiter\config.json` in Notepad and save. Changes take effect on the next check cycle.

Accepted `Priority` values: `Idle`, `BelowNormal`, or `Normal`.

## Verification

1. Launch League of Legends and wait ~5 seconds.
2. Open **Task Manager** (`Ctrl + Shift + Esc`) and go to the **Details** tab.
3. Right-click `vgc.exe` and `vgtray.exe` to check **Set priority** and **Set affinity**.

## Uninstallation

In an elevated **PowerShell** window inside the repository folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\Desinstalar.ps1
```

## Development Note ("Vibe-Coded")

This project was **100% vibe-coded** (built entirely with AI assistance). Because it registers a task running as `SYSTEM`, there are **no compiled `.exe` binaries** — everything is short, readable, plain-text PowerShell using native Windows process management APIs so you can inspect every line before running it. Reviews, bug reports, and pull requests are welcome.

## Transparency & Disclaimer

- **Why Administrator / `SYSTEM` privileges?** `vgc.exe` runs as a system service; Windows blocks standard user accounts from changing its priority or affinity.
- **No game modification:** This script does not inject code or modify game/anti-cheat files or memory. On some Vanguard updates, the kernel driver (`vgk.sys`) may block external changes to `vgc.exe`, in which case only `vgtray.exe` will reflect the change.
- **Use at your own risk.**

## License

Licensed under the [MIT License](LICENSE).
