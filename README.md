<p align="center">
  <img src="assets/logo.svg" alt="VIctory Luxury" width="100%">
</p>

<p align="center">
  <b>Smooth, low-lag VIctory, built on your own PC with one double-click.</b><br>
  <sub>Detects your graphics card · installs what it needs · builds · ready to play</sub>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0b0b12?style=for-the-badge&logo=windows&logoColor=e9c46a&labelColor=1a1424" alt="Windows 10 | 11">
  <img src="https://img.shields.io/badge/NVIDIA-RTX%2020%20to%2050-0b0b12?style=for-the-badge&logo=nvidia&logoColor=e9c46a&labelColor=1a1424" alt="NVIDIA RTX 20 to 50">
  <img src="https://img.shields.io/badge/Frame%20Gen-up%20to%206X-0b0b12?style=for-the-badge&logoColor=e9c46a&labelColor=1a1424" alt="Frame generation up to 6X">
  <img src="https://img.shields.io/badge/License-GPL--3.0-0b0b12?style=for-the-badge&labelColor=1a1424" alt="GPL-3.0">
</p>

> [!NOTE]
> **Made for low-end PCs.** Tested on a PC with **16 GB of RAM** and an **8 GB VRAM** graphics card.

<p align="center"><img src="assets/divider.svg" width="100%" alt=""></p>

## ✦ What it adds

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>🚀 Multi frame generation</h3>
      Up to 6X: 4X by default, 2X–6X in the F1 menu. On RTX 40 through a mod, native on RTX 50, experimental on RTX 20/30.
    </td>
    <td width="50%" valign="top">
      <h3>⏱️ No slow motion</h3>
      The world keeps real time even when the frame rate drops.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🧊 Fewer freezes</h3>
      Faster texture loading and no long stalls on new shaders.
    </td>
    <td width="50%" valign="top">
      <h3>💎 Sharper picture</h3>
      The newest DLSS model, made for low render sizes.
    </td>
  </tr>
  <tr>
    <td colspan="2" valign="top">
      <h3>🎛️ Optional low-lag tweaks</h3>
      Asked during install: an NVIDIA driver profile (Resizable BAR, unlimited shader cache, max performance) and a Windows Defender exclusion for the game folder.
    </td>
  </tr>
</table>

<p align="center"><img src="assets/divider.svg" width="100%" alt=""></p>

## ✦ Your card, your setup

| Graphics card | Frame generation | Installed for you |
| :--- | :---: | :--- |
| **RTX 50** | **4X** DLSS, native | NVIDIA DLSS files |
| **RTX 40** | **4X** DLSS | NVIDIA DLSS files · RTX40MFG mod · DLSS-G 310.9.1 |
| **RTX 20 / 30** | **4X** DLSS *(experimental)* | NVIDIA DLSS files · ReShade + MFG Unlock · AMD FSR 3 fallback |
| Other cards | **2X** FSR 3 | AMD FSR 3 files |

<p align="center"><img src="assets/divider.svg" width="100%" alt=""></p>

## ✦ Install

> [!IMPORTANT]
> No game files are included. You need **your own dump** of the game: the folder with `game_scarlett_master.exe`.

1. **Download [VIctory-Luxury-v1.0.zip](https://github.com/Luxuryig/victory-luxury/releases/latest)** from Releases and unzip it.
2. **Double-click `Install.cmd`**. Run it normally, not as administrator.
3. Answer the questions, and give it **your game folder** when asked.
4. **Double-click `Play.cmd`** to play. Press **F1** in game for the settings.

<details>
<summary><b>What the installer does, step by step</b></summary>

- Installs Rust and the Visual Studio C++ Build Tools if they are missing (via winget).
- Builds VIctory Luxury from `src\` (10–30 minutes the first time).
- Downloads NVIDIA's DLSS and frame generation files from NVIDIA's GitHub, and the mods from their own GitHub pages.
- Writes the settings: Xbox Series S profile, 540p, DLSS model L, frame generation by card.
- Asks before each optional admin step.
- Makes `Play.cmd` for your game folder.

The first minutes of the first start stutter more while shaders are built; it gets smoother after.
</details>

<details>
<summary><b>Undo</b></summary>

- **Frame generation mod:** delete `src\target\release\winmm.dll` (RTX 40) or `dxgi.dll` (RTX 20/30).
- **DLSS-G file:** rename `src\nvidia-sdk\Streamline\bin\x64\nvngx_dlssg.dll.original` back to `nvngx_dlssg.dll`.
- **NVIDIA profile:** delete "VIctory Fork Smooth Motion" in `tools\nvidiaProfileInspector`.
- **Defender:** as admin, `Remove-MpPreference -ExclusionPath '<game folder>','%LOCALAPPDATA%\victory\cache'`.
</details>

<p align="center"><img src="assets/divider.svg" width="100%" alt=""></p>

## ✦ Credits

VIctory Luxury stands on other people's work:

- **[VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA)** by trustno1-coder, built on **[foxhound](https://github.com/readmet3xt-lab/foxhound)** and **[VIctory](https://github.com/Marvisak/VIctory)** by Marvisak and their contributors: the compatibility layer itself. Full list in [`src/README.md`](src/README.md#credits).
- **[RTX40MFG-minimal](https://github.com/danzig666/RTX40MFG-minimal)** by danzig666, from **[RTX40MFG-Unlock](https://github.com/dashdogy/RTX40MFG-Unlock)** by dashdogy: multi frame generation on RTX 40.
- **[MFG Unlock](https://github.com/mavismmg/MFGAdaUnlock-RenoDx)** by mavismmg, with **[MFGAmpereUnlock-RenoDx](https://github.com/nefh/MFGAmpereUnlock-RenoDx)** by nefh: frame generation on RTX 20/30.
- **[ReShade](https://reshade.me/)** by crosire · **[Ultimate ASI Loader](https://github.com/ThirteenAG/Ultimate-ASI-Loader)** by ThirteenAG · **[NVIDIA Profile Inspector](https://github.com/Orbmu2k/nvidiaProfileInspector)** by Orbmu2k · **[gta6-victory-preload](https://github.com/Itsbatt/gta6-victory-preload)** by Itsbatt.
- NVIDIA: Streamline, DLSS, DLSS frame generation and Reflex. AMD: FidelityFX FSR 3.

<p align="center"><img src="assets/divider.svg" width="100%" alt=""></p>

<p align="center">
  <sub>GPL-3.0-or-later, like VIctory and VIctory-NVIDIA. The frame generation mods are unofficial and patch NVIDIA's files in memory only; not for games with anti-cheat.</sub>
</p>
