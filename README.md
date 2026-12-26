# Mochi: a free animated low-poly bunny for Godot 4

One rigged and textured bunny with three loops, and a small shader that recolours it by region.

![Three Mochis in Godot](docs/mochi.png)

- 4,488 triangles, 24 bones, one mesh
- Three loops at 30 frames a second: `idle`, `move` (hops on the spot) and `happy`
- One 1024 texture set: albedo, normal, roughness and occlusion, all inside the GLB
- A region mask (body, belly, accents, eyes, mouth) and a script that uses it
- A `HeadTop` bone for hats

Tested on Godot 4.3, 4.7.2 and 4.8 (standard build, Windows).

## Try it

Open `project.godot` and press F5. `1`, `2` and `3` change the loop, Space gives the bunnies new coats.

## Add it to your game

Copy `addons/kelvarion_creatures/` into your project and drag `mochi.glb` into a scene.

```gdscript
@onready var player: AnimationPlayer = $Mochi/AnimationPlayer

func _ready() -> void:
	player.play("idle")
	RegionRecolor.apply($Mochi, preload("res://addons/kelvarion_creatures/mochi_regions.png"),
		{"body": Color("8a5a3c"), "accent": Color("c9483a")})
```

The three animations already loop: the import settings beside the file say so. The recolour changes only that one bunny.
Leave a region out and it keeps its paint. The face looks along +Z, so turn Mochi by 180 degrees inside a character node.
The loops have no root motion: your code moves the bunny.

## License

Mochi (`mochi.glb` and `mochi_regions.png`): [CC BY 4.0](LICENSE). Credit: "Mochi by Kelvarion, https://kelvarion.itch.io".
The scripts, the shader and the demo: MIT, see the second part of [LICENSE](LICENSE).

## The other seven

Mochi comes from a pack of eight creatures built the same way: a fox, a frog, a bee, a mouse, an axolotl, a tortoise and
a dinosaur, with GLB, FBX and masks. It costs $4.99: <https://kelvarion.itch.io/low-poly-creatures-fbx-glb>
