# KenPC MaxSmooth Optimizer V3.1 (KEN EDITION)

A lightweight, reversible Windows 10/11 batch optimization script built to clean system junk, improve frame pacing, preserve game loading speed, and stabilize network latency—without cluttering your Desktop.

## Features
- **Safe Disk & Cache Cleanup:** Clears user/system `Temp`, Windows Update & Delivery Optimization caches, crash dumps, Windows Error Reporting (`WER`), Discord/browser media caches (keeps active logins), stale Prefetch files (`>30` days), and the Recycle Bin.
- **Fast Game Loading Protection:** Preserves NVIDIA and DirectX shader caches so games and worlds load without shader rebuild stutter.
- **Power & Frame-Pacing Tweaks:** Activates the `Balanced` power plan, disables USB Selective Suspend, enables Game Mode and Hardware-Accelerated GPU Scheduling (`HAGS`), disables GameDVR interference, and applies high-priority `MMCSS` gaming scheduling.
- **Background Service & Memory Refresh:** Pauses non-essential `SysMain` and `DiagTrack` telemetry services and runs managed memory cleanup.
- **Storage & Network Tuning:** Runs SSD TRIM (`defrag C: /L`), tunes TCP (`autotuninglevel=normal`, `rss=enabled`, `ecncapability=disabled`), applies Cloudflare/Google DNS (
