# input: keys, mouse, fingers and pads

The part of [`app`](../app/README.md) that knows neither window nor graphics card: `Input`, `Event`, `Touch`, the keys and events by name, gamepads (`Pads`, `Feel`, `Look`, `Gyro`, `Shaker`, `Learn`),
`app.env`, `app.log`, `app.languages` and `app.load_now`. The README of `app` describes them.

**All names begin with `app.`** A game that depends on `app` has them. A package that reads input and draws nothing, as [`logic`](../logic/README.md) does, depends on `input` instead: a
change to the graphics then leaves it alone.

```blood
let i = app.Input.new()
i.apply(app.Event { kind: app.EV_KEY_DOWN, code: app.KEY_SPACE })
assert i.hit(app.KEY_SPACE)
```

**The keys**, by their place on a keyboard with American letters. In code each has a constant, in `--play "hold W+Shift 2s"` and `bones play` a word:

| Key | In code | In a script |
| --- | --- | --- |
| Letters | `app.KEY_A` to `app.KEY_Z` | `A` to `Z` |
| Digits above the letters | `app.KEY_0` to `app.KEY_9` | `0` to `9` |
| F1 to F12 | `app.KEY_F1` to `app.KEY_F12` | `F1` to `F12` |
| Space, Enter, Tab, Escape, Backspace | `KEY_SPACE` `KEY_ENTER` `KEY_TAB` `KEY_ESCAPE` `KEY_BACKSPACE` | `Space` `Enter` `Tab` `Escape` `Backspace` |
| Arrows | `KEY_LEFT` `KEY_RIGHT` `KEY_UP` `KEY_DOWN` | `Left` `Right` `Up` `Down` |
| Shift, left and right | `KEY_LSHIFT` `KEY_RSHIFT` | `Shift` `RShift` |
| Ctrl, left and right | `KEY_LCTRL` `KEY_RCTRL` | `Ctrl` `RCtrl` |
| Alt or Option, left and right | `KEY_LALT` `KEY_RALT` | `Alt` `RAlt` |
| Command or Windows, left and right | `KEY_LCOMMAND` `KEY_RCOMMAND` | `Command` `RCommand` |
| Insert, Delete, Home, End, page up, page down | `KEY_INSERT` `KEY_DELETE` `KEY_HOME` `KEY_END` `KEY_PAGE_UP` `KEY_PAGE_DOWN` | `Insert` `Delete` `Home` `End` `PageUp` `PageDown` |
| - = , . / | `KEY_MINUS` `KEY_EQUALS` `KEY_COMMA` `KEY_PERIOD` `KEY_SLASH` | `Minus` `Equals` `Comma` `Period` `Slash` |

`i.held(key)` while it is down, `i.hit(key)` in the frame of the press, `i.axis(minus, plus)` for a pair. For a player write `ui.key_name(key)`, or in a kit `k.keys("jump")`, which knows gamepads and fingers too. Leave
Ctrl and Command with a letter to the browser: Ctrl+W closes the page.

In `package.blood`: `Dep { name: "input" }`.
