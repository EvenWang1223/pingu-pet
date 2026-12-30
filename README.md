# Pingu Desktop

A tiny always-on-top companion for Windows 10/11 x64. Pingu reacts to taps and typing, keeps time and waddles after the pointer. The app uses transparent frames rendered from a custom Blender rig. All animations and controls run locally.

[Download PinguSetup.exe](https://github.com/EvenWang1223/pingu-pet/raw/refs/heads/main/PinguSetup.exe) · [SHA-256](SHA256SUMS)

![Menu, curious pose, flapping with a trumpet beak, and resting](Preview.png)

## Install

Open PinguSetup.exe and confirm installation for your account. It copies the app into `%LOCALAPPDATA%\PinguDesktop`, adds Desktop and Start menu shortcuts and starts Pingu. It does not add itself to Windows startup. The installer is unsigned. Verify the publisher and file checksum before running it. No administrator access or network connection is needed.

To remove it, open the head menu and choose Quit. Delete the installed Pingu.exe and its folder, then remove the Pingu Desktop shortcuts from the Desktop and Start menu (open `shell:programs` in File Explorer).

## Play

| Gesture | Response |
| --- | --- |
| Tap the body once | Flap |
| Tap twice | Stretch the beak |
| Tap three times | Flap and stretch together |
| Click the head or right-click | Toggle the radial menu |
| Drag the pet | Move across the desktop |
| Type in another app | Pingu leans forward to peek |
| Click the timer or choose Stop | End the active mode |
| Quit | Close Pingu |

Leave at most 320 ms between taps. Study runs for 25 minutes, Work for 50 minutes and Fitness for 5 minutes. Follow runs for 5 minutes of elapsed time, including stops. Pingu keeps a little space behind the pointer, then rests and says “I'm tired! Time to rest.” Select another mode to replace the current one.

The pet is a non-activating topmost window. Transparent areas pass mouse input through. Windows secure desktops and exclusive full-screen apps may cover the pet. Typing is estimated from changes to the system's last-input timestamp while the mouse is still. It can respond to other input such as scrolling. The app does not read keyboard characters, hook the keyboard, capture screen contents, log input or send data.

## Build and test

On x86-64 Linux with GCC, GNU binutils, Python 3, Pillow and libcairo.so.2, run

```sh
python3 build.py
sh test.sh
```

The build uses GCC's Microsoft x64 ABI and emits a PE32+ GUI application with standard Windows imports, icon resources and embedded premultiplied animation frames. The PNG files in frames/ are sufficient to rebuild. Optional render.py expects the original Pingu-v5.blend rig in Blender 4.3. The rig is separate from this repository.

The test driver runs the gesture, timer and rendering logic with mock system calls and a simulated clock. Preview text uses a substitute font. Windows installation, focus behavior, shortcuts, multiple monitors and display scaling still need live Windows testing.

Unofficial fan project. Pingu and related character rights belong to their respective owners.
