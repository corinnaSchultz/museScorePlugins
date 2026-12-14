# museScorePlugins
plugin files for museScore

## Scale Exercise Generator
A MuseScore 4 plugin that generates scale and interval drill exercises for
tenor saxophone, written out in the correct octave and spelling for the horn.
It assumes you have a score with a tenor sax. You could easily adapt it for other instruments.


## What it's for

Practicing scales is more useful when you work through them in patterns, not
just up and down. Writing those patterns out by hand is tedious, and transposing
them into every key even more so. This plugin writes them for you, ready to
print or practice from, in any key and over the full range of the instrument.

It generates three kinds of exercises for each selected scale:

- **Octave runs** – the scale up and down over one octave.
- **Full-range runs** – the scale from the lowest to the highest note of the
  horn's range and back.
- **Interval drills** – the scale played in scale-degree intervals (2nds
  through 7ths). Intervals count positions within the scale itself, so they
  work correctly for pentatonic and blues scales as well as seven-note modes.

Scales covered: major, dorian, mixolydian, major and minor pentatonic, and
major and minor blues.

## Technical Details

- **Correct spelling, automatically.** Notes are spelled diatonically for the
  key (e.g. F♯ major uses A♯ and E♯, not B♭ and F), not whatever accidental
  MuseScore happens to guess.
- **Written pitch, not concert pitch.** You pick the notes as you finger them
  on the tenor; the plugin handles the transposition to concert pitch in the
  score data.
- **Drills in every key in seconds.** Generating all the patterns for a new
  key is a dialog with a few checkboxes, not an evening of copying and
  transposing.
- **Readable printouts.** Each exercise gets a text label and optional scale-degree
  lyrics under the notes, so you can see the patterns as you play them, and
  sections are separated by double bar lines.
- **No cleanup risk.** Everything is written in a single undo step — one
  Ctrl+Z removes it all.

## Installation

Copy `ScaleExerciseGenerator.qml` into your MuseScore 4 plugins folder
(`~/Documents/MuseScore4/Plugins` on Linux) and enable it in
Plugins → Plugin Manager.
