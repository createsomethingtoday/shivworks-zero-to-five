# Drawn Worlds

One small world in twenty-four hands: the light of the engine and 23 of the 24 looks of [`engine/style`](../../engine/style/README.md#the-drawn-looks), all but `early-console`.

**Play.** W A S D or the left stick walk, Shift runs; left alone, the hero walks a circle. Q and E change the look, 1 to 3 the place: a yard with a pond, a valley with a lake, a hall with lamps.

| | |
| --- | --- |
| `BONES_STYLE="pencil line=3"` | begins with a look, and with other numbers; in a browser `?BONES_STYLE=…` |
| `SHOW_PLACE=0` | begins in the yard, 1 in the valley, 2 in the hall |

## How it is made

The three places are scene files in `assets/`, and none of them knows of looks. `show_styles.blood` calls `k.draw_as(name)` when a key is pressed, and that is all. A game that keeps one look needs a line in its scene instead: `style art=pencil`.

## Limits

- A change of look makes all shaders anew: natively a short halt.
- What looks poor in which look stands in [the README of `engine/style`](../../engine/style/README.md#the-drawn-looks).
