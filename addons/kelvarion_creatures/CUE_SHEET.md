# Cue sheet

Cue sheet for the 6 mono 48 kHz WAV and OGG sounds in version 2.1 of the free sample (all 6 cues reviewed for clarity, pitch and level before release).

Every cue is mono, 48 kHz: a 16-bit WAV in `audio/wav/` and the same as Ogg Vorbis in `audio/ogg/`. Mono, because an engine places a
mono sound in 3D. There is no added echo, so the reverb of your level can do that.

- **Level:** all cues are matched over their loudest tenth of a second. The true peak is at most -2.0 dBTP.
- **Tuning:** the notes in the cues are C, D, E, G or A, so two creatures heard together should not clash.
- **Contact** is the second inside the file at which the blow lands.
- **Start at** is for the attacks: start the sound that many seconds into the `attack` clip and the contact falls on the impact frame of
  `COMBAT_MANIFEST.json`. `hit` and `death` start together with their clips.

| Cue | Length | Contact | Start at | Sounds like |
|---|---|---|---|---|
| `mochi_attack` | 0.59 s | 0.10 s | 0.37 s | soft airy swoosh, then two bouncy felt thumps, the second one higher |
| `mochi_hit` | 0.46 s | 0.00 s | 0.00 s | one muffled bouncy bump whose note dips and springs back |
| `mochi_death` | 1.45 s | 0.00 s | 0.00 s | seven marimba notes tumbling down, a faint flute sigh, a felt bump and a soft puff |
| `mochi_happy` | 0.64 s | 0.00 s |  | two quick marimba and flute notes going up |
| `vfx_hit_soft` | 0.18 s | 0.00 s |  | crisp slap with a round little pop |
| `vfx_poof_death` | 0.89 s | 0.00 s |  | cloth puff of air, then a sparkle fading upwards |
