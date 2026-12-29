# GameTiger emulator

An emulator of the [GameTiger](https://github.com/codetiger/GameTiger) V3 handheld console, built on QEMU. It runs the real firmware with the display, buttons, sound, microSD card and battery, at the speed of the console.

This repository is not a fork of QEMU. It holds:

| Path | What it is |
| --- | --- |
| `qemu/` | A submodule: [2xs/qemu-rp2040-pico](https://github.com/2xs/qemu-rp2040-pico), which is QEMU with the RP2040 chip, pinned to one commit and never changed |
| `patches/` | The changes for the console, one file for each commit: the `gametiger-v3` machine, the ST7789 display, PIO, PWM, SPI, ADC, DMA, the speaker and the SD card |
| `scripts/` | Scripts that apply the patches, build the emulator and write the patches back |

The patches never go upstream, and this repository never has to merge QEMU. To move to a newer QEMU, change the pinned commit and fix only the patches that conflict.

## Building

You need Git, Python 3, Ninja, pkg-config, GLib and Pixman. SDL2 is optional and gives a window on Linux. macOS has its own window.

```bash
brew install ninja pkgconf glib pixman                                      # macOS
sudo apt install git python3-venv ninja-build pkg-config libglib2.0-dev libpixman-1-dev libsdl2-dev   # Debian, Ubuntu
```

Then:

```bash
git clone https://github.com/GameTiger-console/emulator
cd emulator
scripts/setup.sh    # Fetches QEMU at the pinned commit (a shallow clone) and applies patches/
scripts/build.sh    # Configures and builds build/qemu-system-arm
```

The first build takes a few minutes. Later runs of `scripts/build.sh` only rebuild what changed. Arguments to `scripts/build.sh` go to QEMU's `configure`, for example `scripts/build.sh --enable-sdl`. If `ninja` is not in your `PATH`, set `NINJA=/path/to/ninja`.

After `git pull`, run `scripts/setup.sh` again and then `scripts/build.sh`.

## Running

```bash
build/qemu-system-arm -M gametiger-v3 -kernel GameTiger.uf2 \
    -drive if=sd,format=raw,file=card.img
```

| Option | What it does |
| --- | --- |
| `-kernel file.uf2` | The firmware, as a UF2 file, an ELF file or a raw image of the flash |
| `-drive if=sd,format=raw,file=card.img` | An image of the microSD card |
| `-M gametiger-v3,flash-file=flash.bin` | A raw image of the 8 MB flash. Changes are written back to it, so settings, scores and saves are kept |
| `-M gametiger-v3,usb-power=on` | USB supplies the console |
| `-M gametiger-v3,battery-mv=3700` | The voltage of the battery, 3930 mV by default |
| `-display cocoa,zoom-to-fit=on` | A window on macOS. Use `-display sdl` on Linux, `-display none` for none |
| `-audio driver=wav,path=out.wav` | Records the sound. `-audio none` turns it off |

`usb-power` and `battery-mv` can also change while the console runs, through QMP with `qom-set`.

The keys are the arrows (or WASD) for the pad, X or Space for A, Z or C for B, Return or P for Start, and Backspace or Escape for Select.

### With the GameTiger tools

The scripts in `tools/qemu` of the GameTiger repository make cards, run the firmware and compare its screens. Give them this emulator with the variable `GAMETIGER_QEMU`, or with `--qemu`:

```bash
export GAMETIGER_QEMU=/path/to/emulator/build/qemu-system-arm
python tools/qemu/console.py --card card.img --flash flash.bin
python tools/qemu/test.py
```

## Tests

The tests of the machine are QEMU qtests, in `qemu/tests/qtest/gametiger-v3-test.c`:

```bash
build/pyvenv/bin/meson test -C build qtest-arm/gametiger-v3-test
```

## Changing the emulator

`scripts/setup.sh` makes the branch `gametiger` in `qemu/`, with one commit for each patch. Work there like in any Git repository:

```bash
cd qemu
# Edit, then add a commit, or fold the change into the commit it belongs to
git commit -a -m "Add ..."              # A new patch
git commit -a --fixup <commit>          # Or a fix of an existing one
git rebase -i --autosquash <base>       # base: git -C .. ls-files -s qemu
cd ..
scripts/build.sh
scripts/export-patches.sh               # Writes patches/ again from the branch
git add patches && git commit
```

Only `patches/` holds your work. A commit in `qemu/` that you do not export is lost the next time `scripts/setup.sh` runs. The script keeps the branch it replaces as `gametiger-previous`, and the reflog of `qemu/` keeps the rest.

The submodule has `ignore = all` in `.gitmodules`. So `git status`, `git add -A` and `git commit -a` here do not see the patched commits in `qemu/`, and never record them as the pinned commit. Those commits exist only on your computer, and nobody else could fetch them.

## Moving to a newer base

```bash
scripts/update-base.sh            # The tip of the branch in .gitmodules
scripts/update-base.sh <commit>   # Or a branch, tag or commit of 2xs/qemu-rp2040-pico
```

It fetches the new base, stages it as the pinned commit, rebases the branch `gametiger` onto it and exports the patches. If a patch conflicts, resolve it in `qemu/`, run `git rebase --continue` there, and then `scripts/export-patches.sh`. Then build, run the tests, and commit with `git add patches && git commit`. The new pinned commit is already staged, though `ignore = all` hides it from `git status`. `git diff --cached --submodule=log --ignore-submodules=none` shows it.

The base is a branch where 2xs prepares patches for QEMU, so it may be rewritten. If its pinned commit ever disappears from GitHub, point `url` in `.gitmodules` to a copy that keeps it, and run `git submodule sync`.

## License

QEMU and these patches are under the GNU General Public License, version 2 or later. See `LICENSE`.
