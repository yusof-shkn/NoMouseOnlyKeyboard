# NoMouseOnlyKeyboard

My Arch Linux + Hyprland dotfiles. Everything is built to be driven from the
keyboard, with a dark "hacker" theme: near-black, one terminal-green accent,
monospace text, square corners.

This repo **is** `~/.config`. A strict `.gitignore` keeps everything else in
`~/.config` (browser profiles, login tokens, app caches) out of it.

| | |
|---|---|
| OS | Arch Linux |
| Base | [ML4W dotfiles](https://github.com/mylinuxforwork/dotfiles) 2.11, customised |
| Window manager | Hyprland **0.57+** (Lua config: `hypr/hyprland.lua` + `hypr/lua/`) |
| Bar | Waybar, theme `waybar/themes/hacker` |
| Launcher | Rofi (`rofi/config.rasi`) |
| Terminal | Kitty |
| Shell | Zsh + oh-my-zsh, Kali-style prompt |
| Notifications | SwayNC |
| Power menu / lock | wlogout / hyprlock |
| Font | JetBrains Mono |

## What's where

```
.config/
├── hypr/       Hyprland: hyprland.lua + lua/*.lua (the live config),
│               scripts/, hyprlock.conf, hypridle.conf. conf/*.conf = old
│               pre-0.57 config, kept only as reference (not loaded).
├── waybar/     Bar. themes/hacker = the theme in use
├── rofi/       App launcher
├── kitty/      Terminal (colors-matugen.conf = theme colors)
├── matugen/    Color generator. templates-hacker/ = the fixed theme palette
├── swaync/     Notifications (themes/hacker)
├── wlogout/    Power menu (themes/hacker)
├── zshrc/      Zsh settings. custom/20-customization = Kali prompt
├── ml4w/       ML4W settings + scripts; wallpapers/yusof-shokohyan.png
├── lan-mouse/  Share keyboard/mouse with the other laptop
├── plover/     Steno dictionaries
└── cava/ dunst/ ghostty/ git/ Kvantum/ wl-kbptr/
```

## Set up on another laptop

1. **Install Arch + ML4W dotfiles 2.11** first. It installs most of the tools
   and `~/.zshrc`, which loads the files in `~/.config/zshrc/`.

2. **Install the extra packages:**

   ```bash
   yay -S hyprland waybar rofi kitty swaync wlogout hyprlock hypridle \
          hyprpaper waypaper imagemagick jq socat grim \
          ttf-jetbrains-mono ttf-jetbrains-mono-nerd otf-font-awesome \
          wl-kbptr lan-mouse \
          grimblast-git slurp wl-clipboard hyprpicker tesseract tesseract-data-eng zbar wf-recorder
   ```

   The last line is for SUPER+P (screenshot menu) and SUPER+Shift+P (copy text from the
   screen, scan a QR code, pick a color, record the screen). On an Intel laptop also add
   `intel-media-driver`, so recordings are encoded by the GPU.

3. **Make `~/.config` this repo.** ML4W puts symlinks where this repo has real
   folders, so move those out of the way first (they go to `~/.config-backup`):

   ```bash
   cd ~/.config
   git init -b master
   git remote add origin https://github.com/yusof-shkn/NoMouseOnlyKeyboard.git
   git fetch origin
   mkdir -p ~/.config-backup
   for f in $(git ls-tree --name-only origin/master); do
       [ -e "$f" ] || [ -L "$f" ] && mv "$f" ~/.config-backup/
   done
   git reset --hard origin/master
   git branch -u origin/master
   ```

   Later, `git pull` in `~/.config` brings in new changes.

4. **Check the files that are different per laptop:**
   - `hypr/monitors.lua`, `hypr/workspaces.lua`: screens (re-save them with
     `nwg-displays`).
   - `hypr/lua/input.lua`: keyboard layout (`us`).
   - `lan-mouse/config.toml` and `hypr/scripts/remote-peer.conf`: the IP of
     the *other* laptop.

5. **Log out and back in.** With no wallpaper picked yet, the theme wallpaper
   (`ml4w/wallpapers/yusof-shokohyan.png`) is used and the colors are written.
   To apply it by hand:
   `waypaper --wallpaper ~/.config/ml4w/wallpapers/yusof-shokohyan.png`

6. **Keyboard-mouse daemon** (Alt+I/J/K/L) needs the `uinput` module:

   ```bash
   echo "uinput" | sudo tee /etc/modules-load.d/uinput.conf
   sudo modprobe uinput
   pip install --user --break-system-packages python-uinput
   ```

## The theme

- **Colors are fixed.** `matugen/config.toml` points at
  `matugen/templates-hacker/`, which contains literal colors, so changing the
  wallpaper does not recolor anything. Palette: background `#0a0d0c`, text
  `#c9d4ce`, accent `#3ddc84`, warning `#e5c07b`, error `#ff5f56`.
- **Change a color:** edit it in `matugen/templates-hacker/*`, then
  re-apply any wallpaper with `waypaper --wallpaper <file>`.
- **Back to wallpaper-based colors:**
  `cp ~/.config/matugen/config.toml.material ~/.config/matugen/config.toml`,
  then pick a wallpaper.
- **Prompt** (Kali style):

  ```
  ┌──(user㉿host)-[~/path]-[git-branch]
  └─$
  ```

  The git branch shows only inside a repo (`*` = uncommitted changes). A failed
  command shows its exit code and `⨯` on the right. Old oh-my-posh prompt:
  see the bottom of `zshrc/custom/20-customization`.

## Keybindings

### Apps

| Keys | Action |
|---|---|
| `SUPER+I` | App launcher / search (press again to close) |
| `SUPER+Return` | Terminal |
| `SUPER+K` | File manager |
| `SUPER+W` / `SUPER+B` | Browser |
| `SUPER+C` | VS Code |
| `SUPER+F1` / `F2` / `F3` | Separate Chrome instances |
| `SUPER+V` | Clipboard history |
| `SUPER+P` | Screenshot |
| `SUPER+L` | Lock screen |
| `SUPER+J` | Cast screen |
| `SUPER+SHIFT+O` | Phone OTG on/off |
| `SUPER+Z` | Plover steno on/off |
| `SUPER+N` | Download mode (no sleep) |
| `SUPER+SHIFT+W` | Change wallpaper |
| `SUPER+SHIFT+B` | Reload the bar |
| `SUPER+SHIFT+R` | Reload Hyprland config |

### Keyboard mouse

| Keys | Action |
|---|---|
| `SUPER+M` or `ALT+M` | Keyboard pointer: letters appear on clickable spots, type one to click there |
| `ALT+I` / `K` / `J` / `L` | Move cursor up / down / left / right (hold) |
| `ALT+W` | Hold left click (hold and move to drag) |
| `ALT+R` | Hold right click |
| `ALT+E` / `D` / `S` / `F` | Scroll up / down / left / right |

### Windows

| Keys | Action |
|---|---|
| `SUPER+Q` | Close window |
| `SUPER+arrows` | Move focus |
| `SUPER+SHIFT+arrows` | Resize |
| `SUPER+CTRL+←/→` | Move window left / right |
| `SUPER+F` | Fullscreen |
| `SUPER+T` | Float / tile |
| `ALT+Space` / `ALT+Tab` | Cycle windows |
| `ALT+H` | Swap with next window |
| `ALT+Y` | Pin window (show on all workspaces) |
| `ALT+-` / `ALT+=` | Smaller / bigger |

### Workspaces (keyboard only)

The workspace numbers in the bar only *show* workspaces; clicking or scrolling
on them does nothing (`hypr/scripts/waybar-workspaces.py`).

| Keys | Action |
|---|---|
| `SUPER+1` … `SUPER+0` | Go to workspace 1–10 |
| `SUPER+SHIFT+1` … `SUPER+SHIFT+0` | Move window to workspace 1–10 |
| `ALT+U` / `ALT+O` | Previous / next workspace |
| `SUPER+SHIFT+Tab` | Previous workspace |
| `ALT+SHIFT+U` / `ALT+SHIFT+O` | Move window to previous / next workspace |
| `SUPER+CTRL+↓` | Next empty workspace |

### Virtual desktops

Like Windows' virtual desktops: every desktop has its own workspaces 1–10, and
all the workspace keys above act inside the current desktop
(`hypr/lua/desktops.lua`). Desktop 1 is workspaces 1–10, desktop 2 is 11–20,
and so on up to desktop 9. Once more than one desktop is in use, the bar shows
`D1 D2 │` in front of the workspace numbers, with the current one in green.
Going back to a desktop takes you to the workspace you last used there.

| Keys | Action |
|---|---|
| `SUPER+CTRL+1` … `SUPER+CTRL+9` | Go to desktop 1–9 |
| `SUPER+U` / `SUPER+O` | Previous / next desktop |
| `SUPER+CTRL+SHIFT+1` … `9` | Send the window to desktop 1–9 (you stay here) |

### Two laptops

| Keys | Action |
|---|---|
| `SUPER+SHIFT+K` | Keyboard/mouse sharing (lan-mouse) on/off |
| `ALT+SHIFT+J` | Jump the cursor to the other laptop (left edge) |
| `SUPER+SHIFT+V` | Share this screen (VNC server) |
| `SUPER+SHIFT+C` | View the other laptop's screen (VNC viewer) |

## Notes

- **Hyprland 0.57+ only reads `hypr/hyprland.lua`.** Check before reloading:
  `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua`.
  `hyprctl dispatch` takes Lua now, e.g.
  `hyprctl dispatch 'hl.dsp.focus({ workspace = "2" })'`.
- **wl-kbptr (Alt+M / Super+M) breaks when OpenCV updates** (error about
  `libopencv_imgproc.so.5xx`, shown as a notification). The AUR package
  0.4.1-2 does not build with OpenCV 5.1, so build it by hand with two fixes
  (run in a normal terminal, without a leading `!`):

  ```bash
  rm -rf /tmp/wl-kbptr && git clone https://aur.archlinux.org/wl-kbptr.git /tmp/wl-kbptr && cd /tmp/wl-kbptr
  makepkg -o -C
  sed -i "s/dependency('opencv4')/dependency(['opencv5', 'opencv4'])/" src/wl-kbptr-0.4.1/meson.build
  sed -i 's|#include <opencv2/imgproc.hpp>|#include <opencv2/imgproc.hpp>\n#include <opencv2/geometry.hpp>|' src/wl-kbptr-0.4.1/src/target_detection.cpp
  makepkg -ei
  ```

  Once the AUR package is updated, `yay -S --rebuild wl-kbptr` is enough.
- The ML4W Settings app still edits the old `hypr/conf/*.conf` files, so its
  Hyprland options no longer apply. Edit `hypr/lua/` instead.

## Credits

Base setup by [ML4W](https://github.com/mylinuxforwork/dotfiles).
