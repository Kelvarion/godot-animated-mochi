# Mochi: a free animated low-poly enemy for Godot 4

One rigged and textured bunny with six clips, four sounds of its own, and an enemy script that ties them together: a hitbox
that is on only while the strike can land, health, a hit flash, sparks and a puff at the end.

![Mochi, the free bunny: its idle, move and happy clips](docs/mochi.gif)

**Try it in your browser:** [turn Mochi, play the attack, hit and death clips and pick a coat](https://kelvarionworks.com/assets/creatures-preview/?utm_source=github).

If this saved you an hour, a quick star rating or 1-line comment on our itch.io page helps a tiny indie studio show up in search.
[Rate or comment on itch.io](https://kelvarion.itch.io/low-poly-creatures-fbx-glb)

![Mochi claps both ears on a second Mochi](docs/enemy.png)

- 4,488 triangles, 24 bones, one mesh, one 1024 texture set inside the GLB. An FBX with its textures lies beside it
- Six clips at 30 frames a second: `idle`, `move`, `happy`, `attack`, `hit` and `death`
- Six mono sounds as OGG and WAV, layered from real CC0 recordings
- `COMBAT_MANIFEST.json`: impact frame, active frames, strike bones and floor contact, for any engine
- A region mask (body, belly, accents, eyes, mouth) and a script that recolours one bunny at a time

Tested on Godot 4.3, 4.7.2 and 4.8 (standard build, Windows).

## Try it

Open `project.godot` and press F5. `1` to `6` play the clips, `C` changes the coat, `H` shows the hitbox, `S` is slow motion.
Attack three times and the other bunny falls. `demo/demo.tscn` is the older scene with three bunnies and their coats.

## Add it to your game

Copy `addons/kelvarion_creatures/` into your project.

```gdscript
extends Node3D

var foe: CreatureEnemy

func _ready() -> void:
	foe = preload("res://addons/kelvarion_creatures/enemy/creature_enemy.tscn").instantiate()
	add_child(foe)

func _on_player_in_reach() -> void:
	foe.attack()
```

To let Mochi hit your player, give the player an `Area3D` on collision layer 8 and put this method on the node above it:

```gdscript
func take_hit(damage: int, point: Vector3, heavy: bool) -> void:
```

The other way round, `foe.take_hit(1, point)` hurts Mochi. `foe.set_moving(true)` plays the hop and
`foe.recolour({"body": Color("8a5a3c"), "accent": Color("c9483a")})` changes the coat. The clips have no root motion: your code
moves the bunny. The face looks along +Z, so turn Mochi by 180 degrees inside a character node. The script does not look for
the player or find a path.

Only want the model? Drag `mochi.glb` into a scene and play a clip on its `AnimationPlayer`.

## License

Mochi (GLB, FBX, textures and mask) and the six sounds: [CC BY 4.0](LICENSE). Credit: "Mochi by Kelvarion, https://kelvarion.itch.io".
The recordings inside the sounds are CC0, see [the list](addons/kelvarion_creatures/AUDIO_LICENSES_CC0.md).
The scripts, the shaders and the demos: MIT, see the second part of [LICENSE](LICENSE).

## The other seven

Mochi comes from a pack of eight creatures built the same way: a fox, a frog, a bee, a mouse, an axolotl, a tortoise and
a dinosaur, with 48 clips, 36 sounds and this demo for all of them. The pack and its current price: <https://kelvarion.itch.io/low-poly-creatures-fbx-glb>
