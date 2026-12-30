# Board puzzle · Three lamps

Light all three lamps in three moves. The outer switches flip two lamps each. The middle one flips only itself. Try Q, E, F.

```sh
node skills/bones/game.mjs board my_board
tools/bones check my_board
tools/bones test my_board
tools/bones screenshot my_board --play "press Q, press E"
tools/bones playtest my_board --strategy scripted --play "press Q, press E, press F" --web
```

Or use `tools/bones new my_board --kind third --empty`. Keep the manifest and start.blood, remove my_board_tests.blood and replace my_board.blood with this.

```blood
namespace my_board

const MASK: [u32; 3] = [3, 2, 6]
const KEYS: [str; 3] = ["west", "middle", "east"]
pub struct Game { pub k: kit.Kit, lights: u32 = 0, turns: u32 = 0, next: u64 = 3 }

pub fn init() -> Game needs { rhi.Host, plat.Plat } {
    let k = kit.Kit.open(kit.KitDesc {
        title: "Three lamps", tagline: "Light all three in three turns"
        theme: "Midnight", sun: 16.0, mouse_look: false, touch_controls: false
    })
    for key in ["left", "right", "forward", "back"] { k.unbind(key) }
    k.bind("west", "West", app.KEY_Q, kit.PAD_X)
    k.bind("middle", "Middle", app.KEY_E, kit.PAD_Y)
    k.bind("east", "East", app.KEY_F, kit.PAD_B)
    k.ready()
    k.sound("flip", "short wooden click")
    Game { k }
}

fn flip(lights: u32, i: u64) -> u32 { lights ^ MASK[i] }
test "one solution" { assert flip(flip(flip(0, 0), 1), 2) == 7 }

pub fn frame(mut g: Game) needs { rhi.Host, plat.Plat } {
    if !g.k.begin() { return }
    while g.k.tick() {
        if g.k.ticks == 1 {
            g.lights = 0
            g.turns = 0
            g.next = 3
        }
        for i in 0..3u64 { if g.k.actions.pressed(KEYS[i]) { g.next = i } }
        if g.next < 3 {
            g.lights = flip(g.lights, g.next)
            g.next = 3
            g.turns += 1
            g.k.hear("flip")
        }
        g.k.agent.probe("lights", g.lights.to_f32())
        let won = g.lights == 7
        g.k.agent.goal("all lit", won)
        if won || g.turns == 3 {
            g.k.ended(if won { "All lit" } else { "Out of turns" }, "Try another order", won, [])
        }
    }
    if !g.k.drawing() { return }
    if g.k.playing() {
        g.k.ui.dialog("board", ui.Area { gap: 14.0 })
        g.k.ui.heading("Turn ${g.turns + 1} of 3")
        g.k.ui.text("Edges flip pairs. Centre flips itself.")
        g.k.ui.row(8.0)
        for i in 0..3u64 {
            let on = g.lights & (1u32 << i.to_u32()) != 0
            let label = "${g.k.keys(KEYS[i])}  ${if on { "ON" } else { "off" }}"
            if g.k.ui.button_as(label, ui.Button { tone: if on { .Accent } else { .Normal }, size: 1.2, w: .Px(106.0) }) { g.next = i }
        }
        g.k.ui.close()
        g.k.ui.close()
    }
    g.k.show()
}
```

- **Hero** The active switch is `g.next`. 3 means none.
- **Place** Change MASK for another wiring. Each bit stands for a lamp.
- **Light** Lower sun to 8 for dusk. Accent and Normal colour the switches.
- **Camera** The board stays centred. Set `w: .Px(420.0)` in Area for a fixed width.
- **Goal** Change 7 in the test and win rule to the target pattern.
- **Foes** The turn limit plays against you. Raise 3 in the turns check for more tries.
- **Words** Edit the heading, hint and tagline together.
- **End** The sentence in ended is shown with the result.
- **Sound** Change the words after "flip".
- **Keys** Change the three binds. The buttons show the current bindings.

More controls and layout in `tools/bones guide interface`.
