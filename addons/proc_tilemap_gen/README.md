# ProceduralTileMapGenerator

A plug-and-play Godot 4.3+ editor addon that adds **ProcTileMap2D**, a `@tool` Node2D that generates a three-layer terrain map (water base, sand, grass) with `FastNoiseLite` and `TileMapLayer` terrain autotiling.

> Requires **Godot 4.3 or newer**. It uses `TileMapLayer` nodes (not the deprecated `TileMap` node). The **Generate Map** and **Clear Map** Inspector buttons are provided through an `EditorInspectorPlugin`, so the addon does not rely on `@export_tool_button` (which only exists in Godot 4.4+).

## Installation

1. Copy the `addons/proc_tilemap_gen` folder into your project's `addons/` folder.
2. Open **Project → Project Settings → Plugins** and enable **ProceduralTileMapGenerator**.
3. `ProcTileMap2D` now appears in the **Add Node** dialog (search "ProcTileMap2D"). It uses Godot's default Node2D icon.

## Run the included demo

1. Open the package root folder (the one containing `project.godot`) in **Godot 4.3+**. The addon is already enabled and `demo/demo.tscn` is set as the main scene.
2. Press **F5** to run the demo immediately with a random seed. While it is running, use the on-screen **Generate Map** and **Clear Map** buttons in the top-left toolbar: **Generate Map** picks a fresh random seed each click and builds a new map, while **Clear Map** empties all layers. In the editor, selecting **ProcTileMap2D** exposes the deterministic Inspector buttons that use `seed_value` directly.
3. The demo uses `demo/placeholder_tileset.png` (water + sand/grass terrain tiles) and needs no external art.

## Scene setup

1. Create three `TileMapLayer` nodes in your scene, in this draw order (bottom to top):
   - `WaterLayer` — water base tile
   - `SandLayer` — sand terrain
   - `GrassLayer` — grass terrain
2. Assign a `TileSet` to each layer:
   - **WaterLayer TileSet**: add a `TileSetAtlasSource` with at least one water tile. Note its source ID and atlas coordinates (defaults: source `0`, atlas `(0, 0)`).
   - **SandLayer / GrassLayer TileSet**: create a **Terrain Set** (default index `0`) containing at least two terrains:
     - terrain `0` = Sand
     - terrain `1` = Grass
     - Configure terrain peering bits on your sand and grass tiles (center, edges, corners) so `set_cells_terrain_connect()` can pick the matching border pieces. Both layers can share the same TileSet.
3. Add a `ProcTileMap2D` node to the scene.
4. In the Inspector, assign `water_layer`, `sand_layer`, and `grass_layer`.
5. Adjust the generation parameters and click **Generate Map** at the top of the Inspector to preview in the 2D viewport. Save the scene to bake the generated TileMapLayer cells into it. Use **Clear Map** to remove all generated cells.
   - Godot 4.3-compatible fallback: the **Editor Actions** group also exposes `generate_now` and `clear_now` boolean triggers. Ticking either box runs the action once and immediately resets the box to unchecked.

## Inspector parameters

| Parameter | Default | Meaning |
| --- | --- | --- |
| `map_size` | `(64, 64)` | Map width/height in cells. |
| `seed_value` | `0` | FastNoiseLite seed; same seed + settings gives the same map. |
| `randomize_seed_on_ready` | `true` | At runtime, pick a random seed in `_ready()` before generating. Disable to reuse `seed_value`. |
| `noise_frequency` | `0.04` | Noise sampling frequency; lower = larger landmasses. |
| `water_threshold` | `-0.1` | Height at or below this stays water; sand requires `height > water_threshold`. |
| `sand_threshold` | `0.05` | Grass requires `height > sand_threshold`; heights in between become sand. |
| `terrain_set_id` | `0` | Terrain set index used on the sand/grass TileSets. |
| `sand_terrain_id` | `0` | Terrain ID for sand cells. |
| `grass_terrain_id` | `1` | Terrain ID for grass cells. |
| `water_source_id` | `0` | TileSet source ID of the water tile. |
| `water_atlas_coords` | `(0, 0)` | Atlas coordinates of the water tile. |
| `generate_now` | `false` | Editor trigger (4.3-compatible fallback): set to `true` to run `generate()`; resets to `false`. |
| `clear_now` | `false` | Editor trigger (4.3-compatible fallback): set to `true` to run `clear_map()`; resets to `false`. |

## Runtime behaviour

- At runtime, `_ready()` randomizes `seed_value` when `randomize_seed_on_ready` is enabled, then calls `generate()`.
- In the editor, opening a scene does **not** auto-generate; use the Inspector buttons so scene data is only changed when you explicitly click.
- `generate()` first clears all three layers, then fills water across the entire map, collects sand cells (`height > water_threshold`) and grass cells (`height > sand_threshold`), and calls `set_cells_terrain_connect()` on the sand and grass layers.
- Missing layers, missing TileSets, or invalid terrain/water tile IDs are reported as `ProcTileMap2D:` warnings in the Output panel instead of throwing editor errors.

## Quick troubleshooting

- **Warning about missing layer/TileSet**: drag the three `TileMapLayer` nodes into the Inspector slots and make sure each has a TileSet.
- **Warning about terrain set or terrain ID**: open the TileSet editor and verify the terrain set index and terrain IDs match the Inspector values.
- **Water tile warning**: check `water_source_id` and `water_atlas_coords` against the water TileSet atlas.
- **Tiles look like random blobs**: configure terrain peering bits on your TileSet tiles so the sand/grass terrain has the needed center/edge/corner pieces.

## License

MIT License — see `LICENSE.txt` in the package root.
