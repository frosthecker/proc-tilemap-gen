# Procedural TileMapLayer Generator (Godot 4.3+)
<img width="1768" height="552" alt="image_36336545-ezremove" src="https://github.com/user-attachments/assets/2d754213-0792-423b-8f68-f925db8efe2c" />

A lightweight, `@tool`-enabled Godot 4.3+ editor addon (`ProcTileMap2D`) that generates multi-layered 2D islands, coasts, and biomes directly inside the Godot viewport or at runtime using `TileMapLayer` and `FastNoiseLite`.

👉 **[Download & Support on itch.io]([https://itch.io](https://frosthecker.itch.io/proc-tilemap-generator-godot4))**

## Features
<img width="468" height="351" alt="ezgif com-gif-maker" src="https://github.com/user-attachments/assets/e75764fc-7b4f-473a-84d3-b059db6e1873" />

* **Built for Godot 4.3+ `TileMapLayer`:** Uses modern `TileMapLayer` nodes (no deprecated `TileMap` APIs).
* **In-Editor Preview & Baking:** Click **Generate Map** or **Clear Map** directly inside the Inspector to preview seeds before running your game.
* **Multi-Layer Autotiling:** Fills base water tiles and blends sand and grass terrains cleanly using `set_cells_terrain_connect()`.
* **100% Pure GDScript & Static Typed:** Zero external dependencies, safe null/terrain warnings instead of editor crashes, and easy to extend.
* **1-Click Demo Included:** Open the included `project.godot` and press **F5** to test immediately with a built-in placeholder tileset.

## Installation & Quick Setup
1. Copy the `addons/proc_tilemap_gen/` folder into your project's `addons/` directory.
2. Open **Project → Project Settings → Plugins** and enable **ProceduralTileMapGenerator**.
3. Add a `ProcTileMap2D` node to your 2D scene.
4. Assign your Water, Sand, and Grass `TileMapLayer` nodes in the Inspector.
5. Click **Generate Map** in the Inspector (or enable `randomize_seed_on_ready` for runtime generation).

## License
Released under the [MIT License](LICENSE.txt) — free for commercial and non-commercial projects.

