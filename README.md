<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Freddy in Space 3: Chica in Space</h1>

*Freddy in Space 3: Chica in Space* (2023) by Scott Cawthon came out just before the film of *Five
Nights at Freddy's*. This runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Freddy in Space 3.exe`. It is not in the git repository; the zip version of this
project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Freddy in Space 3.exe` | `ecdaf461ab368df01fd375600c683671ef054662a66dafe33a04b97aae25ab06` |

Also about 0.7 GB of disk space. The graphics card needs a driver with Vulkan 1.3; everything from
about the last ten years has one.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/freddy-in-space-3 -- install ~/Downloads/"Freddy in Space 3.exe"
nix run github:KaleniG/freddy-in-space-3
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.freddy-in-space-3 = {
  url = "github:KaleniG/freddy-in-space-3";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.freddy-in-space-3.nixosModules.default ];
programs.freddy-in-space-3.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.freddy-in-space-3.homeManagerModules.default ];
programs.freddy-in-space-3.enable = true;
```

Rebuild, then install the game itself once:

```sh
freddy-in-space-3 install ~/Downloads/"Freddy in Space 3.exe"
```

After that, *Freddy in Space 3: Chica in Space* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.freddy-in-space-3 = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/FreddyInSpace3"
                      # null: ~/.local/share/freddy-in-space-3
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.freddy-in-space-3`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 xdotool mesa-vulkan-drivers:i386 curl
```

Then, in the folder with this README:

```sh
./freddy-in-space-3 install    # with the file or a folder behind it, if it is somewhere else
./freddy-in-space-3 menu       # adds it to your app menu
./freddy-in-space-3            # starts it
```

## Fedora

```sh
sudo dnf install wine xdotool mesa-vulkan-drivers.i686 curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine xdotool lib32-vulkan-icd-loader curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `xdotool`, a 32-bit Vulkan driver.
Then use the same three commands as for [Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Just start `Freddy in Space 3.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

The game shows its keys at the start. Escape or Alt + F4 leaves the game.

All commands:

```
freddy-in-space-3                  start the game
freddy-in-space-3 install [FILE]   set everything up
freddy-in-space-3 menu             add the game to the app menu (not needed on NixOS)
freddy-in-space-3 status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/freddy-in-space-3`; to keep it somewhere else,
set `FREDDYINSPACE3_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove everything,
delete that folder and, if you used `menu`, also
`~/.local/share/applications/freddy-in-space-3.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/freddy-in-space-3.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**DXVK.** With Wine's own Direct3D 9, the lower half of the picture stays black in games made with
this engine. [DXVK](https://github.com/doitsujin/dxvk) draws it right. The Nix package brings it;
elsewhere, `install` downloads it.

**Full screen.** The game makes its window as large as the desktop, but GNOME's bar would stay above
it. The script tells the desktop that the window is meant to be full screen.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/freddy-in-space-3/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- DXVK: [zlib license](https://github.com/doitsujin/dxvk/blob/master/LICENSE), by its authors.

`./make-zip "Freddy in Space 3.exe"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
