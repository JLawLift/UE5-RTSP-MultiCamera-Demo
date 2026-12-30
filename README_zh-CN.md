<div align="center">

# UE5 RTSP / IP 摄像头实时视频流播放器 — 12+ 路 1080p30 并发硬解

**在 Unreal Engine 5.1 – 5.8（Win64）中同时流畅解码 12+ 路 RTSP / RTSPS 监控视频流。**
D3D11VA 硬件解码 • NV12 GPU 色彩转换 • 自动断流重连 • 可选音频 • 完整 C++ 源码 • LGPL 动态链接商用安全。

[![Unreal Engine](https://img.shields.io/badge/Unreal%20Engine-5.1%20–%205.8-blue?logo=unrealengine)](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157)
[![Platform](https://img.shields.io/badge/Platform-Win64-0078D4?logo=windows)](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157)
[![Streams](https://img.shields.io/badge/Concurrent-12%2B%201080p30-10B981)](https://www.bilibili.com/video/BV1yX2gz6EBA)
[![License](https://img.shields.io/badge/Scripts-MIT-lightgrey)](LICENSE)
[![Get on Fab](https://img.shields.io/badge/Get%20Plugin-Epic%20Fab-black?logo=epicgames)](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157)

**[English](README.md)** · **[简体中文](README_zh-CN.md)** · **[Fab 商店页](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157)** · **[B站 2K 演示](https://www.bilibili.com/video/BV1yX2gz6EBA)** · **[中文在线文档](https://docs.qq.com/markdown/DT1dhQ2R2aW1xcHVy)** · **[Epic 官方论坛](https://forums.unrealengine.com/t/namidame-ffmpeg-rtsp-media-12-concurrent-camera-streams/2857069/2)**

</div>

![FFmpeg RTSP Media Cover](assets/cover.jpg)

> **说明**：本开源仓库提供 **免费免编译 Win64 测试包下载入口**、**海康/大华/宇视 RTSP 地址速查与避坑指南**，以及 **MIT 协议的 12 路本地 RTSP 压测推流脚本**。商业 UE5 插件本体（**FFmpeg RTSP Media**，含完整 C++ 源码）通过 [Epic Games Fab](https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157) 分发。

---

## 实机演示预览（12 路 1080p30 并发）

![12-Stream 1080p30 Live Demo GIF](assets/demo_12stream_preview.gif)

观看完整 **原生 2K（2560×1440 @ 30 FPS）** 实机录屏：
- **B站（2K）：** https://www.bilibili.com/video/BV1yX2gz6EBA
- **YouTube（2K）：** https://youtu.be/UdDmkemtkng

---

## 先测再买：免费 Win64 免编译测试包

无需安装 Unreal Engine、无需编译、无需安装 FFmpeg，直接拿你现场的 **海康威视、大华、宇视、ONVIF 或 MediaMTX** 摄像头地址测通再决定！

| 下载渠道 | 链接 | 说明 |
| :--- | :--- | :--- |
| **百度网盘（国内推荐）** | [下载测试包（提取码 `hprf`）](https://pan.baidu.com/s/1v4D4LSf9Y93Ur8L6-g4VJQ?pwd=hprf) | 永久有效，约 327 MB |
| **GitHub Releases** | [Download Latest Demo](https://github.com/JLawLift/UE5-RTSP-MultiCamera-Demo/releases/latest) | 全球 CDN 加速 |
| **Google Drive（海外备用）** | [Download (~327 MB)](https://drive.google.com/file/d/1o_jLYNkLqT1cBPf_7C5PS5LBV9nSvhxH/view?usp=sharing) | 海外直连 |

**测试步骤**：完整解压 → 双击 `VideoStream.exe` → 在顶部输入框粘贴你的 `rtsp://` 或 `rtsps://` 地址 → 点击 **`OPEN CUSTOM`**，即可实时查看帧率、首帧耗时、`hw=YES/NO` 硬件解码状态、`gpu=YES/NO` GPU 色彩转换状态及断流自动重连表现。

---

## 12 路 1080p30 并发硬解实测数据

| 监测项 | 12 路并发实测表现 |
| :--- | :--- |
| **并发路数 / 分辨率** | `12 × 1920×1080 @ 30 FPS` H.264（每路独立线程） |
| **解码与色彩转换路径** | 12 路全部：`fmt=NV12 \| hw=YES \| gpu=YES`（D3D11VA 硬解 + GPU 转换） |
| **持续帧率（FPS）** | `29.5 – 30.5 FPS` |
| **首帧耗时（first）** | `0.99s – 2.44s` |
| **丢帧数（dropped）** | **12 / 12 路全部 `dropped=0`** |
| **重连次数 / 错误数** | **12 / 12 路全部 `reconnect=0 \| error=0`** |

| 12 路 UMG 监控看板 | 12 块屏幕 3D 场景监控墙 |
| :---: | :---: |
| ![12-Stream UMG Wall](assets/ui12_2k.jpg) | ![12-Stream 3D Wall](assets/3dwall_2k.jpg) |

*点击任意卡片可放大至单路全屏（`CAM 01`：`29.8 FPS`，`dropped=0`），返回 4×3 全景时后台其余 11 路解码不断流、不重连。*

![4-Stream Hardware vs Software Diagnostics](assets/4stream_diag.jpg)

---

## 常见摄像头 RTSP 地址速查

| 设备 / 服务 | 主码流地址模板 | 子码流（降带宽推荐） |
| :--- | :--- | :--- |
| **海康威视（Hikvision）** | `rtsp://admin:密码@IP:554/Streaming/Channels/101` | `.../Streaming/Channels/102` |
| **大华（Dahua）** | `rtsp://admin:密码@IP:554/cam/realmonitor?channel=1&subtype=0` | `...channel=1&subtype=1` |
| **宇视（Uniview）** | `rtsp://admin:密码@IP:554/unicast/c1/s0/live` | `.../unicast/c1/s1/live` |
| **MediaMTX 本地测试流** | `rtsp://127.0.0.1:8554/multiview/camera01` | — |

### 现场联调 3 大避坑点
1. **密码含特殊字符必须 URL 编码**：`@` → `%40`、`#` → `%23`、`%` → `%25`。
2. **跨网段 / 易丢包环境优先用 TCP**：避免 UDP 花屏与丢包。
3. **纯视频（无音轨）流无需挂声卡组件**：插件已支持音频可选机制，不会再卡死第一帧。

---

## 本地一键拉起 12 路 1080p30 RTSP 压测流（`scripts/`）

没有 12 个真实摄像头？可用仓库内 MIT 协议的 PowerShell 脚本配合 [MediaMTX](https://github.com/bluenviron/mediamtx/releases) + FFmpeg 一键模拟 12 路 1080p30 RTSP 流。

```powershell
# 模式 1：自动生成 12 路 1080p30 H.264 测试图流（无需准备视频）
.\scripts\Start-12x1080p-TestBench.ps1

# 模式 2：循环推流本地 MP4 文件（-c copy 极低 CPU 占用）
.\scripts\Start-12x1080p-TestBench.ps1 -StreamCount 12 -MediaDir "C:\Videos\Cameras"

# 停止全部推流与 MediaMTX
.\scripts\Stop-12x1080p-TestBench.ps1
```

---

## 链接与支持

- **Fab 商店页（UE 5.1 – 5.8，Win64，完整 C++ 源码）：** https://www.fab.com/listings/5492978e-f126-4531-8aeb-a3ec6fd1a157
- **中文在线文档：** https://docs.qq.com/markdown/DT1dhQ2R2aW1xcHVy
- **English Docs：** https://ni-hen-de-bu-luo-yisorganization.gitbook.io/ffmpegrtspmedia
- **Epic 官方论坛：** https://forums.unrealengine.com/t/namidame-ffmpeg-rtsp-media-12-concurrent-camera-streams/2857069/2
- **邮件支持：** `namidame@sina.cn`
