VIctory Luxury
==============

VIctory Luxury: VIctory-NVIDIA (an Xbox Series compatibility layer, GPL-3.0) with a smooth, low-lag setup,
built on your own PC.
Made for low-end PCs: tested with 16 GB of RAM and an 8 GB VRAM graphics card.
No game files are included: you need your own dump of the game (the folder with game_scarlett_master.exe).

INSTALL
  1. Double-click Install.cmd (not "Run as administrator").
  2. It detects your graphics card and:
     - installs Rust and the Visual Studio C++ Build Tools if they are missing (via winget),
     - builds VIctory Luxury from src\ (10-30 minutes the first time),
     - downloads NVIDIA's DLSS / frame generation files from NVIDIA's GitHub,
     - RTX 40 only: installs the multi frame generation mod (github.com/danzig666/RTX40MFG-minimal)
       and NVIDIA's DLSS-G 310.9.1 file it needs, so frame generation runs at 4X,
     - RTX 50: native multi frame generation at 4X, no mod.
     - RTX 20/30: DLSS frame generation at 4X through ReShade + MFG Unlock
       (github.com/mavismmg/MFGAdaUnlock-RenoDx, experimental), AMD FSR 3 as the fallback.
     - Other cards: AMD FSR 3 frame generation at 2X.
  3. It asks (Y/n) about two optional system tweaks, each needing an admin prompt:
     - an NVIDIA driver profile for victory.exe (Resizable BAR on, unlimited shader cache,
       max performance, NVIDIA Smooth Motion off),
     - excluding the game folder and VIctory Luxury's shader cache from Windows Defender live scanning.
  4. It asks for your game folder (the one with game_scarlett_master.exe) and makes Play.cmd.

PLAY
  Double-click Play.cmd. F1 in game opens the settings menu (frame generation 2X-6X, DLSS model, etc.).
  The first minutes of the first start stutter more while shaders are built; it gets smoother after.

WHAT VICTORY LUXURY ADDS
  - Multi frame generation on RTX 40 cards (4X by default), native on RTX 50,
    experimental on RTX 20/30.
  - No slow motion at low frame rates.
  - Fewer freezes and faster texture loading.
  - A sharper picture with the newest DLSS model.

UNDO
  - Frame generation mod: delete src\target\release\winmm.dll (RTX 40) or dxgi.dll (RTX 20/30).
  - DLSS-G file: rename src\nvidia-sdk\Streamline\bin\x64\nvngx_dlssg.dll.original back to nvngx_dlssg.dll.
  - NVIDIA profile: delete "VIctory Fork Smooth Motion" in tools\nvidiaProfileInspector\nvidiaProfileInspector.exe.
  - Defender: as admin, Remove-MpPreference -ExclusionPath '<game folder>','%LOCALAPPDATA%\victory\cache'

The multi frame generation mod patches NVIDIA's files in memory only; it is unofficial and not for games
with anti-cheat. Credits (full list in src\README.md): VIctory-NVIDIA, VIctory and their forks, danzig666 / dashdogy (RTX40MFG),
ThirteenAG (Ultimate ASI Loader), mavismmg and nefh (MFG Unlock), crosire (ReShade), Orbmu2k (NVIDIA Profile Inspector), NVIDIA (Streamline, DLSS).
