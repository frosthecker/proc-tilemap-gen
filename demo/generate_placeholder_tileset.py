#!/usr/bin/env python3
"""Generate a tiny 3-tile placeholder atlas for demo.tscn.

Atlas layout (16x16 tiles, left to right):
  (0, 0) water tile
  (1, 0) sand terrain tile  (terrain_set 0, terrain 0)
  (2, 0) grass terrain tile (terrain_set 0, terrain 1)
"""

from pathlib import Path

from PIL import Image

TILE_SIZE = 16
OUTPUT_PATH = Path(__file__).with_name("placeholder_tileset.png")

# name, fill, border, top-left highlight, bottom-right shadow
TILES = [
    ("water", (47, 127, 196), (22, 74, 122), (90, 167, 224), (29, 96, 154)),
    ("sand", (227, 199, 128), (156, 123, 63), (245, 224, 167), (198, 167, 95)),
    ("grass", (92, 174, 81), (50, 107, 53), (132, 207, 112), (65, 139, 64)),
]


def main() -> None:
    image = Image.new("RGBA", (TILE_SIZE * len(TILES), TILE_SIZE), (0, 0, 0, 0))
    pixels = image.load()

    for tile_index, (_name, fill, border, highlight, shadow) in enumerate(TILES):
        offset_x = tile_index * TILE_SIZE
        for y in range(TILE_SIZE):
            for x in range(TILE_SIZE):
                if x == 0 or y == 0 or x == TILE_SIZE - 1 or y == TILE_SIZE - 1:
                    color = border
                elif x == 1 or y == 1:
                    color = highlight
                elif x == TILE_SIZE - 2 or y == TILE_SIZE - 2:
                    color = shadow
                else:
                    color = fill
                pixels[offset_x + x, y] = (*color, 255)

    image.save(OUTPUT_PATH)
    print(f"Wrote {OUTPUT_PATH} ({image.width}x{image.height})")


if __name__ == "__main__":
    main()
