# Aurora Rift engineering review

Game revision 0d6c9d4. This report separates automated evidence, visual observations and open acceptance work. The original targets and reference links are in [PLAN.md](../PLAN.md).

## Evidence

- [Four views per role](Studio.jpg) and [previous iteration](Studio-A.jpg). The final turntable uses a cooler background with selection rings disabled. Compare geometry directly. Changes in brightness include a lighting change.
- [Walking, stopping and firing](Commander.mp4). Godot Forward+ on Vulkan software rendering. 96 rendered frames at a fixed 24 Hz, 960 × 540. The Commander starts on an open section offset from the convoy. A single enemy is inserted after stopping. This controlled sequence is not a hardware performance sample.
- [Menu](menu.jpg), [Commander](commander.jpg), [Construction](build.jpg), [Production](production.jpg), [Overview](strategic.jpg), [Settings](settings1.jpg), [Keys](settings2.jpg), [Help](settings3.jpg). The production check inserts a second factory. The HUD is live.
- [Regression results](Results.txt) and [simulation-only timings](Simulation.csv). The scripts can run independently from the game directory.
- [Windows job](https://github.com/Justify87/IM/actions/runs/49344360138). The runner exports the application and launches the EXE headless. No claim about interactive Windows rendering follows from this test.

## Decisions and limits

| Step | Evidence | Still open |
|---|---|---|
| M00 | Original in-place motion sampled using probe.gd. The model rolled back only about 0.67 m during 4.8 m of nominal travel. Staged views and test scripts now live with the code. | A fully recorded human match with repeatable camera input. |
| M01 | Previous/current states interpolate independently of the 20 Hz simulation. Straight clear segments bypass intermediate grid centers. | Input-to-photon timing and formal native interpolation A/B. |
| M02 | World locks, terrain probes, swing trajectory, pelvis displacement and analytic leg solve replace locomotion clip playback. contact_test checks both feet on a scripted 30 s route at 30, 60 and 120 Hz. The largest measured support marker discrepancy was below 0.1 mm. | The marker measures solver accuracy. It does not certify full sole contact, joint clearances, all turns, edge cases or perceived mass. Dedicated impact and weight-transfer review remains. |
| M03 | Actual generated 1024² ORM and normal channels, triplanar mapping, mipmaps, anisotropic sampling and engine LOD. Two industrial model passes with inspection. | Hand-authored UVs, per-model high-to-low bakes, fine decals, controlled AA comparison and hand-tuned LODs. |
| M04 | Distinct hulls, suspension and wheel control, separate gun heads, factory shutter and operating indicators. Source generators and standalone GLBs included. | Independent running track motion, full vehicle steering and complete door-to-rally animation. The factory still relies on spawn clearance. |
| M05 | Two 12-vehicle convoys tested on each corridor in opposite directions, 8 m spacing and 6 m arrival tolerance. 48 of 48 reached their destinations. With tighter spacing earlier tests jammed. All free sites checked. Matched initial route distances. | Hard separation in extreme congestion, full playable ramp network and multi-match strategic balance. Terrain remains procedural. |
| M06 | Old drawn HUD removed. Native controls consume events before world orders. 105 combinations of logical resolution, scale and page checked for button bounds and radar overlap. layout_lab.gd offers a live placement comparison via F8. | Representative user study, keyboard-only navigation, localization, complete accessibility and extended queue and alert usability. Layout tests are geometry checks, not usability certification. |
| M07 | Flight target follows tracked enemies, arcs test height, localized score response and bounded voices. Repeated commands, refunds, simultaneous losses and AI duel tested. | More extensive audio mixing and hit tests, projectile interception, smarter adaptive AI and broader balance tuning. |
| M08 | Local export and PCK test, Windows workflow and an automated CPU simulation matrix. | Real RTX 4060 Ti results, GPU and VRAM tracing, prolonged play, restart soak and five-person acceptance. |

### Timing interpretation

The matrix runs 100 simulation steps per scenario and repetition. It excludes rendering, HUD and opponent decision time. At 300 initial actors in combat the end count was 201 and P95 step time ranged from 21.16 to 30.25 ms. One run had a P99 of 50.38 ms against a 50 ms tick interval. The tests ran on a shared Linux host. The results cannot be interpreted as FPS.

### Reproduction

Run Godot 4.8 Stable from the project root after import.

    godot --headless --path game --script contact_test.gd
    godot --headless --path game --script route_test.gd
    godot --headless --path game --script formation_test.gd
    godot --headless --path game --script layout_test.gd
    godot --headless --path game --script workflow.gd
    godot --headless --path game --script verify.gd
    godot --headless --path game --script duel.gd
    godot --headless --path game --script bench.gd
    godot --path game --script ../QA/layout_lab.gd

For the optional image sequences create empty frames and renders folders next to game first. Use a disposable checkout as workflow.gd writes captures in QA when a display is present.

    godot --path game --resolution 960x540 --script stride_capture.gd
    godot --path game --resolution 640x360 --script ../QA/turntable.gd
    ffmpeg -framerate 24 -i frames/%03d.jpg -c:v libx264 -pix_fmt yuv420p review.mp4
