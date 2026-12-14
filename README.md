# Iron Meridian · Aurora Rift

An original local 3D strategy skirmish for Windows x64, built with Godot 4.8 Stable and Forward+. Open game/project.godot and press F5. The first import generates local caches.

The western force wins by destroying the opposing Commander. Protect your own Commander, send Scouts to gold deposits, build Extractors and add Reactors to sustain the automatic pulse. Use Longbows behind ridges and protect them with Vanguards.

## Controls

Select by click or drag. Double click selects visible peers. Shift adds to selection or appends orders. Right click moves, attacks an enemy or sets a factory rally point. Ctrl + digit assigns a group. Tap the digit twice to center. Scroll to zoom, hold Alt while moving the mouse to orbit, use arrows or middle drag to pan. Escape cancels an order or opens settings.

The Command, Build and Production tabs expose orders and costs. Shift orders five units. Click a queued job to cancel. A paid job refunds its cost. Select multiple factories for load balancing. The factory arrows inspect individual lines. Choose Keys in the menu to change bindings.

## Build

Install the matching 4.8 stable export templates. From the repository root run

    mkdir win
    godot --headless --path game --editor --quit
    godot --headless --path game --export-release "Windows Desktop" ../win/IronMeridian.exe

Ship the EXE, PCK and both Godot notices together. No Blender or Python dependencies at runtime. Tools/models.py regenerates the industrial structures and vehicles using Blender 4.3.2 background mode. Tools/surfaces.py uses NumPy and Pillow. Tools/music.py uses NumPy. Run generators from the repository root only if regenerating those assets.

## Art direction and provenance

The five supplied Iron Meridian concept images define the shapes and the Martian palette. Other RTS games inform mechanics only. Commander and Scout are the owner's previously authored project GLBs. Other meshes, procedural surface channels, terrain and music are generated specifically for the project. No third-party game assets are included. Godot notices are in LICENSE-Godot.txt and COPYRIGHT-Godot.txt.

See PLAN.md for scope. A plan item is not evidence that a test passed.

## Gameplay and inspection

![Operations console](QA/production.jpg)

- [Engineering review, reproducible tests and remaining gaps](QA/Review.md)
- [Commander walk and firing clip](QA/Commander.mp4)
- [All eight roles in four views](QA/Studio.jpg)
- [Windows builds](https://github.com/Justify87/IM/actions/workflows/windows.yml)

Windows artifacts expire after two days. The workflow can also be started manually. It uses one Windows runner and validates the exported application headlessly.
