# VFXForge

Procedural impact effects for Roblox – ground cracks, shockwaves, debris, flashes, particle bursts and camera shake – in one small, dependency-free Luau module.

```lua
local VFXForge = require(ReplicatedStorage.VFXForge)
VFXForge.play("GroundSlam", hitPosition, { color = Color3.fromRGB(255, 140, 40) })
```

> Status: **0.1.0, early.** The runtime module works; a Studio plugin with a visual editor is planned, not included yet.

## Installation

**Wally**
```toml
VFXForge = "your-github-name/vfxforge@0.1.0"
```

**Rojo** – clone this repo and add `src` to your project tree, or run `rojo build -o VFXForge.rbxm`.

**Manual** – download `VFXForge.rbxm` from Releases and drop it into `ReplicatedStorage`.

## Quick start

Put this LocalScript in `StarterPlayerScripts`:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VFXForge = require(ReplicatedStorage.VFXForge)

local mouse = game.Players.LocalPlayer:GetMouse()
mouse.Button1Down:Connect(function()
	VFXForge.play("HeavyImpact", mouse.Hit.Position)
end)
```

See `examples/ClickToSlam.client.luau` for a version that cycles through all presets.

### Client or server?
- **Client (recommended):** smooth, no network cost, camera shake works. Fire a RemoteEvent and let each client play the effect.
- **Server:** parts replicate to everyone, but camera shake is skipped and physics debris may look less smooth.

## Presets

| Name | What it does |
|---|---|
| `GroundSlam` | Cracks, ring shockwave, rock debris, dust, flash, shake |
| `HeavyImpact` | Bigger slam with glowing cracks, double shockwave, sparks |
| `RadialShockwave` | Three staggered expanding rings |
| `DustExplosion` | Dust cloud with small debris |
| `EnergyBurst` | Spark burst, glow sphere, light ring (in the air) |
| `GlowingGroundCracks` | Slowly growing, branching glowing cracks |

Common options for every preset: `color` (Color3), `scale` (number, default 1), `shake` (bool, default true).

## API

### `VFXForge.play(name, at, options?) -> Handle`
`at` is a `CFrame` or `Vector3`. Errors with a list of valid names if the preset doesn't exist.

### `VFXForge.listPresets() -> {string}`

### `Handle`
Every effect returns one. `handle:destroy()` stops the effect and removes everything it created. Effects clean themselves up when they finish, so you only need this to cancel early.

### Building your own effects
All building blocks are in `VFXForge.Effects` and take `(cframe, options)`:

| Effect | Main options (defaults) |
|---|---|
| `Shockwave` | `radius` 20, `duration` 0.6, `segments` 24, `height` 0.4, `thickness` 0.6, `color`, `material` Neon |
| `Cracks` | `count` 8, `length` 14, `segments` 6, `jitter` 0.5, `branchChance` 0.3, `thickness` 0.45, `color`, `glowColor`, `growTime` 0.05, `lifetime` 3 |
| `Debris` | `count` 12, `size` 0.6–1.6, `speed` 25–45, `upward` 0.8, `lifetime` 2.5, `color`/`material` (default: ground), `collide` true |
| `Flash` | `color`, `brightness` 8, `range` 24, `duration` 0.35, `sphere` true, `sphereSize` 6 |
| `Burst` | `count` 40, `texture`, `color`, `size`, `lifetime`, `speed`, `spread` 180, `lightEmission` 1, `drag` 4, `acceleration` |

```lua
local E = VFXForge.Effects
local h = VFXForge.Handle.new()
h:add(E.Cracks(cf, { glowColor = Color3.fromRGB(120, 200, 255), length = 25 }))
h:add(E.Shockwave(cf, { radius = 30, color = Color3.fromRGB(120, 200, 255) }))
```

### `VFXForge.CameraShake(options?) -> stop()`
Client only. Options: `magnitude` 0.6, `rotation` 1.2, `frequency` 18, `duration` 0.5, `position` (optional source), `maxDistance` 80.

### `VFXForge.Config`
- `MaxActiveParts` (400) – global cap; effects spawn fewer pieces when reached.
- `ContainerName` – Workspace folder for temporary parts.
- `DefaultColor`.

## Troubleshooting
- **No camera shake:** you're calling from the server. Play the effect on the client.
- **Cracks float or disappear:** cracks follow the ground below the impact point; make sure there's a part or terrain within ~8 studs below.
- **Effects look thin:** the global part limit may be reached – check `VFXForge.activeParts()` or raise `Config.MaxActiveParts`.

## Roadmap
- Studio plugin with preset browser, parameter sliders and preview
- More presets (ice, lightning, meteor, crystals)
- Timeline for syncing effects with animations

## License
MIT – see [LICENSE](LICENSE). Contributions welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).
