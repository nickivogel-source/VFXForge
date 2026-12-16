# Changelog

## [0.1.0] – unreleased

Tested in Roblox Studio (Play Solo, client): all 6 presets run without errors, every effect cleans itself up, `Handle:destroy()` cancels immediately.

### Added
- Core: `Handle` cleanup object, global part limit (`Config.MaxActiveParts`), effect container folder.
- Effects: `Shockwave`, `Cracks` (procedural, branching, terrain-following, animated growth), `Debris`, `Flash`, `Burst`.
- `CameraShake` (client-only, noise-based, distance falloff).
- Presets: GroundSlam, HeavyImpact, RadialShockwave, DustExplosion, EnergyBurst, GlowingGroundCracks.
- Example script `examples/ClickToSlam.client.luau`.

### Not yet included
- Roblox Studio plugin UI, preview viewport, timeline/animation sync (planned).
