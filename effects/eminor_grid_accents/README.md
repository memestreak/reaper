# Grid Accents

A JSFX MIDI effect that shapes drum velocities by where each note falls in
the beat. Curves that repeat with the bar, the half note, the quarter, the
8th and the 16th raise or lower each note's velocity, and a range control
squeezes the results into a velocity band. It is modelled on the Accents
and Range controls in Addictive Drums 2's Beat Transformer, but every
control is a normal REAPER parameter, so it can be automated and
MIDI-learned. It also keeps eight snapshots of its settings and can glide
between them.

![Grid Accents in REAPER](docs/grid_accents.png)

## Install

1. In REAPER, choose Options › Show REAPER resource path, and copy
   `grid_accents.jsfx` into the `Effects` folder there.
2. In the Add FX window, press F5 to rescan.
3. Add **JS: Grid Accents** to a drum track, before the drum instrument.

It changes the MIDI notes that reach the instrument. If the instrument
plays its own internal patterns (for example Addictive Drums' Beats page),
drag the pattern onto the track as a MIDI item first, so the notes pass
through the effect.

## How it works

Each accent knob adds a curve. At +100% a note on one of the curve's
peaks gets +64 velocity and a note in one of its troughs gets −64; in
between, the amount follows the curve. Negative settings swap peaks and
troughs. The curves add together, and the result is limited to 1–127.

| Knob | Peaks on | Dips on |
| --- | --- | --- |
| Bar | The downbeat of each bar | Around beat 3 |
| 1/2 | Beats 1 and 3 | Beats 2 and 4 (turn it negative to accent the backbeat) |
| 1/4 | Every quarter note | The off-beat 8ths |
| 1/8 | Every 8th note | The 16ths between them |
| 1/16 | The 16ths between the 8ths (only those notes change) | — |

- **Sharpness** narrows the peaks and flattens the valleys. At 0 the
  curves are smooth, and a 16th between two 8ths is left alone by the
  1/8 curve; higher values push notes away from the peaks toward the
  trough amount.
- **Phase** slides the combined curve, with all the accents added
  together, earlier (negative) or later (positive). 360° is one bar, the
  width of the graph, so ±180° moves it up to half a bar. In 4/4, 90° is
  one beat, 45° an 8th and 22.5° a 16th. The notes stay where they are.
- **Range** rescales velocities into Min–Max (it does not cut them off):
  with 40–100, 1 becomes 40, 64 becomes 70 and 127 becomes 100. Drag the
  left handle for Min and the right one for Max.

Because the effect adds and subtracts velocity rather than multiplying
it, notes pushed down keep their differences, and ghost notes stay
quieter than full hits. Checked against Addictive Drums renders of one
beat with the 1/4 knob at −100%, 0 and +100%, the same maths gives the
same velocities for every note.

Notes are only changed while REAPER is playing; with the transport
stopped there is no beat position, so only Range applies.

## The window

- **Graph**: one bar on a 16th-note grid. The line is the combined
  curve (the centre line is no change). Each note from the last bar is
  shown twice: a hollow circle at its original velocity and a green dot
  at its new one. A playhead follows playback.
- **Knobs**: drag up or down; hold Shift for fine steps. The scroll
  wheel moves 5 per notch (1 with Shift). Double-click resets a knob.
- **Snapshots**: eight slots of the accent, Sharpness, Phase and Range
  settings.
  - Click a slot to glide to it; click the current slot to return to it
    after changing knobs.
  - Shift-click saves the current settings into a slot.
  - Alt/Option-click clears a slot.
  - A filled slot has something saved; the green outline marks the
    current one.
  - **Morph** sets how long the glide takes (0–4 s; 0 jumps at once).
    Touching a knob during a glide stops it.

Snapshots are saved with the project, separately for each instance.

## Parameters

All controls are REAPER parameters, numbered as they appear in the
window. They are hidden from REAPER's slider panel, since the window
draws its own, but still appear in automation lanes and the Param menu.

| # | Parameter | Range |
| --- | --- | --- |
| 1 | Bar accent | −100 to +100% |
| 2 | 1/2 accent | −100 to +100% |
| 3 | 1/4 accent | −100 to +100% |
| 4 | 1/8 accent | −100 to +100% |
| 5 | 1/16 accent | −100 to +100% |
| 6 | Sharpness | 0–100% |
| 7 | Range min velocity | 1–127 |
| 8 | Range max velocity | 1–127 |
| 9 | Snapshot | 1–8 |
| 10 | Morph time | 0–4000 ms |
| 11 | Phase offset | −180 to +180°, in 0.5° steps |

Map a MIDI controller to any of them with Param › Learn. A CC mapped to
**Snapshot** switches slots, and automating it changes snapshots on the
timeline.

## Limits

- Bars are counted from the start of the project, assuming one time
  signature throughout. With time signature changes, the Bar and 1/2
  curves and the graph can be out of step with the bars.
- How Addictive Drums treats knob settings between the extremes, the 1/8
  knob, and 16th notes has not been measured; those parts follow the same
  curve model.
