<div align="center">

# UE5 RTSP / IP Camera Live Stream Player — 12+ Concurrent 1080p30 Streams

**Play 12+ live RTSP / RTSPS CCTV, NVR & IP camera streams simultaneously in Unreal Engine 5.1 – 5.8 (Win64).**
D3D11VA hardware decode • NV12 GPU color conversion • Auto-reconnect • Optional audio • Full C++ source • Commercial-safe LGPL dynamic linking.

[![Unreal Engine](https://img.shields.io/badge/Unreal%20Engine-5.1%20–%205.8-blue?logo=unrealengine)](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157)
[![Platform](https://img.shields.io/badge/Platform-Win64-0078D4?logo=windows)](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157)
[![Streams](https://img.shields.io/badge/Concurrent-12%2B%201080p30-10B981)](https://youtu.be/UdDmkemtkng)
[![License](https://img.shields.io/badge/Scripts-MIT-lightgrey)](LICENSE)
[![Get on Fab](https://img.shields.io/badge/Get%20Plugin-Epic%20Fab-black?logo=epicgames)](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157)

**[English](README.md)** · **[简体中文](README_zh-CN.md)** · **[Get on Fab](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157)** · **[2K Video Demo](https://youtu.be/UdDmkemtkng)** · **[Online Docs (EN)](https://ni-hen-de-bu-luo-yisorganization.gitbook.io/ffmpegrtspmedia)** · **[Epic Forum](https://forums.unrealengine.com/t/namidame-ffmpeg-rtsp-media-12-concurrent-camera-streams/2857069/2)**

</div>

![FFmpeg RTSP Media Cover](assets/cover.jpg)

> **Note:** This repository provides the **free evaluation demo links**, **camera RTSP URL cheat sheet**, **troubleshooting guide**, and **MIT-licensed MediaMTX + FFmpeg 12-stream local test-bench scripts**. The commercial Unreal Engine plugin itself (**FFmpeg RTSP Media**, with full C++ source) is distributed via [Epic Games Fab](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157).

---

## Live Demo Preview (12 × 1080p30 Concurrent Streams)

![12-Stream 1080p30 Live Demo GIF](assets/demo_12stream_preview.gif)

Watch the full **native 2K (2560×1440 @ 30 FPS)** real-time capture:
- **YouTube (2K):** https://youtu.be/UdDmkemtkng
- **Bilibili (2K):** https://www.bilibili.com/video/BV1yX2gz6EBA

---

## Try Before You Buy — Free Win64 Evaluation Demo

Verify your own **Hikvision, Dahua, Uniview, Axis, Reolink, ONVIF, or MediaMTX** camera feed *before* buying. No Unreal Engine install, no compiler, and no separate FFmpeg installation required.

| Mirror | Link | Notes |
| :--- | :--- | :--- |
| **GitHub Releases** *(recommended)* | [Download Latest Demo](https://github.com/JLawLift/UE5-RTSP-MultiCamera-Demo/releases/latest) | Fast global CDN |
| **Google Drive** | [Download (~327 MB)](https://drive.google.com/file/d/1o_jLYNkLqT1cBPf_7C5PS5LBV9nSvhxH/view?usp=sharing) | International backup |
| **Baidu Netdisk** *(中国大陆推荐)* | [下载测试包（提取码 `hprf`）](https://pan.baidu.com/s/1v4D4LSf9Y93Ur8L6-g4VJQ?pwd=hprf) | Permanent link |

**How to test:** Unzip → run `VideoStream.exe` → paste your `rtsp://` or `rtsps://` URL into the top box → click **`OPEN CUSTOM`** to inspect live FPS, first-frame latency, D3D11VA hardware decode (`hw=YES/NO`), GPU NV12 conversion (`gpu=YES/NO`), and auto-reconnect behavior.

---

## Verified 12-Stream Benchmark (Real Capture)

| Metric | 12 Concurrent Streams Result |
| :--- | :--- |
| **Streams / Resolution** | `12 × 1920×1080 @ 30 FPS` H.264 (independent workers) |
| **Decode & Color Path** | All 12 feeds: `fmt=NV12 \| hw=YES \| gpu=YES` (D3D11VA + GPU conversion) |
| **Sustained Frame Rate** | `29.5 – 30.5 FPS` per stream |
| **First-Frame Latency** | `0.99s – 2.44s` |
| **Dropped Frames** | **12 / 12 streams: `dropped=0`** |
| **Reconnects / Errors** | **12 / 12 streams: `reconnect=0 \| error=0`** |

| 12-Stream UMG Dashboard | 12-Screen 3D World-Space Wall |
| :---: | :---: |
| ![12-Stream UMG Wall](assets/ui12_2k.jpg) | ![12-Stream 3D Wall](assets/3dwall_2k.jpg) |

*Clicking any card zooms full-screen (`CAM 01`: `29.8 FPS`, `dropped=0`) while all 11 background feeds keep decoding continuously without reconnecting.*

![4-Stream Hardware vs Software Diagnostics](assets/4stream_diag.jpg)

---

## Why Use This Instead of Native Media Framework / Old `VlcMedia`?

- **Built for UE 5.1 – 5.8:** Works out of the box across every UE5 minor release where legacy community `VlcMedia` builds frequently fail to compile.
- **Commercial-Safe (No GPL Infection):** Dynamically loads bundled **LGPLv3-or-later FFmpeg 7.1.5 shared DLLs** (no external FFmpeg install, camera SDK, cloud account, or subscription).
- **Audio Optional:** Video-only CCTV / traffic cameras play smoothly without adding a silent track or a `MediaSoundComponent`.
- **Resilient on Real Networks:** TCP, UDP, UDP multicast, and HTTP/HTTPS tunneling; configurable startup buffering, bounded queues (no runaway latency), network timeouts, and exponential reconnect backoff.
- **3-Step Integration:**
  1. **3D Mesh:** Drag `RTSP Media Screen` into your level → paste URL → Press Play.
  2. **UMG UI:** Drag `RTSP Media Image` into a Widget Blueprint → paste URL → Done.
  3. **Custom Workflow:** Standard `Media Player` + `Media Texture` with `FFmpeg RTSP Media Source`, plus Blueprint diagnostics (`Try Get Stats` / `Get Stats Summary`).

---

## Common IP Camera RTSP URL Cheat Sheet

| Brand / Server | Main Stream URL Template | Sub Stream (lower bandwidth) |
| :--- | :--- | :--- |
| **Hikvision (海康威视)** | `rtsp://admin:PASSWORD@IP:554/Streaming/Channels/101` | `.../Streaming/Channels/102` |
| **Dahua (大华)** | `rtsp://admin:PASSWORD@IP:554/cam/realmonitor?channel=1&subtype=0` | `...channel=1&subtype=1` |
| **Uniview (宇视)** | `rtsp://admin:PASSWORD@IP:554/unicast/c1/s0/live` | `.../unicast/c1/s1/live` |
| **Axis** | `rtsp://root:PASSWORD@IP:554/axis-media/media.amp` | Add `?resolution=640x360` |
| **Reolink** | `rtsp://admin:PASSWORD@IP:554/h264Preview_01_main` | `.../h264Preview_01_sub` |
| **MediaMTX (local test)** | `rtsp://127.0.0.1:8554/multiview/camera01` | — |

### Top 3 Troubleshooting Tips
1. **URL-encode special characters in passwords:** e.g. `@` → `%40`, `#` → `%23`, `%` → `%25`, `:` → `%3A`.
2. **Use TCP transport** across VLANs, switches, or Wi-Fi to avoid UDP packet loss and macroblocking.
3. **Prefer sub-streams** when building very large walls (16–32+ tiny thumbnails) to save GPU decode bandwidth.

---

## Free Local 12-Stream RTSP Test Bench (`scripts/`)

Don't have 12 physical cameras on your desk? Use the included MIT-licensed PowerShell scripts with [MediaMTX](https://github.com/bluenviron/mediamtx/releases) + FFmpeg to spin up 12 local `1920×1080 @ 30 FPS` RTSP endpoints on `127.0.0.1:8554` in seconds.

### Prerequisites
- `ffmpeg.exe` on `PATH` (e.g. `winget install Gyan.FFmpeg`)
- `mediamtx.exe` downloaded from [bluenviron/mediamtx/releases](https://github.com/bluenviron/mediamtx/releases) and placed in `scripts/` (next to `mediamtx.yml`)

### Run 12 × 1080p30 Streams
```powershell
# Mode 1: Synthetic 1080p30 H.264 streams (no video files required)
.\scripts\Start-12x1080p-TestBench.ps1

# Mode 2: Loop your own MP4 clips via stream copy (near-zero CPU usage)
.\scripts\Start-12x1080p-TestBench.ps1 -StreamCount 12 -MediaDir "C:\Videos\Cameras"

# Stop all publishers and MediaMTX
.\scripts\Stop-12x1080p-TestBench.ps1
```

This publishes:
```text
rtsp://127.0.0.1:8554/multiview/camera01
...
rtsp://127.0.0.1:8554/multiview/camera12
```

---

## Links & Support

- **Buy on Epic Fab (UE 5.1 – 5.8, Win64, Full C++ Source):** https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157
- **Documentation (English):** https://ni-hen-de-bu-luo-yisorganization.gitbook.io/ffmpegrtspmedia
- **在线文档（简体中文）:** https://docs.qq.com/markdown/DT1dhQ2R2aW1xcHVy
- **Epic Forum Discussion & Support:** https://forums.unrealengine.com/t/namidame-ffmpeg-rtsp-media-12-concurrent-camera-streams/2857069/2
- **Email Support:** `namidame@sina.cn`

---

## Scope & License

- **Supported Platform:** Windows 64-bit (`Win64`), Unreal Engine `5.1 – 5.8`.
- **Scope:** Live RTSP/RTSPS playback (`Play`, `Pause`, `Close`, auto-reconnect). Does not include camera discovery, RTSP server hosting, DVR recording, seeking, looping, or cross-camera frame synchronization.
- **License:** Scripts and documentation in this repo are **MIT Licensed** ([LICENSE](LICENSE)). The commercial UE5 plugin is licensed separately via the Fab Standard License.
