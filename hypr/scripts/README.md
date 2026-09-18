# Game streaming

Named Sunshine applications share the temporary `STREAM` output and workspace 9,
with one gaming session at a time. Each application selects a fixed profile in
`game-stream-start.sh`. Client-provided resolution and FPS variables are ignored.

| Profile | Resolution | Refresh rate | Scale |
| --- | --- | --- | --- |
| `ipad` | 2560 × 1600 (16:10) | 120 Hz | 1 |
| `iphone` | 2560 × 1440 (16:9) | 120 Hz | 1 |
| `living_room` | 3840 × 2160 (4K) | 60 Hz | 1 |

The iPad profile trades some screen coverage for a conventional gaming aspect
ratio. The TV profile starts at 60 Hz until the device running Moonlight is known;
its streaming capabilities must be checked before raising this to 120 Hz.
Edit a profile's `STREAM_MODE` and `STREAM_SCALE` to tune it. The monitor position
remains `3840x0`, to the right of the physical desktop monitor.

Running the start script without an argument defaults to `ipad`, preserving the
original 2560×1600/120 Hz mode. Unknown profiles and extra arguments fail before
changing the desktop. No `bedroom` profile is configured yet.

## Sunshine setup

Duplicate the existing working streaming application in Sunshine's Applications
UI for each profile. Set Application Name and Command Preparations as follows:

| Application Name | Do |
| --- | --- |
| `ipad` | `sh -c '"$HOME/.config/hypr/scripts/game-stream-start.sh" ipad'` |
| `iphone` | `sh -c '"$HOME/.config/hypr/scripts/game-stream-start.sh" iphone'` |
| `living_room` | `sh -c '"$HOME/.config/hypr/scripts/game-stream-start.sh" living_room'` |

Use the same Undo command for all three:

```sh
sh -c '"$HOME/.config/hypr/scripts/game-stream-stop.sh"'
```

These paths assume `hypr/` is deployed at `~/.config/hypr/`. Keep Command and
Detached Commands empty: the start script already launches Steam Big Picture.
Keep the existing working capture-output configuration. The live Sunshine
configuration is not stored in this repository.

Configure Moonlight's resolution and FPS to match the selected profile. Selecting
a Sunshine entry configures the host display; it does not change Moonlight's
client settings.

## Lifecycle and verification

Start creates or reconfigures `STREAM`, assigns workspace 9, launches Big Picture,
and moves it there. Stop closes Big Picture, focuses local workspace 5, and removes
`STREAM`. It does not explicitly terminate a running game.

End the application using Moonlight's Quit action before switching profiles.
Merely disconnecting can leave the Sunshine application running; preparation
hooks belong to the application lifecycle.

Script edits take effect on the next application start without a desktop restart.
After deploying, start each named application and use `hyprctl monitors` to check
its mode. Quit the application and check that `STREAM` disappears and focus returns
to workspace 5. Live capture and teardown must be verified on the host.
