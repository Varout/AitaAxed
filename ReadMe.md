# AitaAxed

**Contents**

- [About](#about)
- [Installation](#installation)
- [Settings.xml](#settingsxml)
- [Commands](#commands)
- [GearSwap Integration](#gearswap-integration)
- [Known Issues](#known-issues)
- [Media](#media)
- [Links](#links)
- [Copyright](#copyright)

## About

Check out [releases](https://github.com/Varout/AitaAxed/releases) for the latest version. What changed in 0.6 is in the [change log](docs/change-log/0.6_changes.md).

AitaAxed came about as a more visual solution that doesn't rely on the chat log and React, when fighting specific bosses in Sortie. Someone suggested using React to print out to the log, however I'm either always looking at my party's HP numbers (while on WHM) or at my skillchains add-on (while on DRG).

The idea to put something up in big text so it's front and centre, along with colour-coded text came up, so I gave it a go based on what I've done for my GearSwap luas on different jobs. This was the result.


### Degei & Aita, Aminon

Shows the current direct elemental weakness and the associated skillchain that should be used.  Optionally, you can choose to display the name of the ability used.

### Leshonn & Gartell

When using an ability which causes hands to switch from Thunder to Wind or vice versa, the dialogue box appears on screen.

### Esurient Botulus

Shows the name of the ability when it uses Slimy Proposal.

[Top of Page](#aitaaxed)

## Installation

Just like other Windower add-ons, you need a folder in your Windower4/addons/ directory called "AitaAxed" with the main structure of the compressed archived kept the same.

You _should_ be able to just extract the archive to your addons directory directly.

    Note: This hasn't been tested with Ashita. It relies on the Windower API. So if you're trying to run this with Ashita, the results are unknown at this point.

To load AitaAxed, you can add it to your `scripts/init.txt` after everything else, add it to your plugins list if you're using the plugins add-on, or just type `lua l aitaaxed` in your Windower terminal (Or `//lua l aitaaxed` using the in-game chat)

## Settings.xml

| Setting       | Type     | Default | Description                                                                                                                                 |
| -------------|------ | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| `auto_centre`  | `Boolean`     | `true`  | Automatically finds the middle of your game window to display the text box. If true, ignores the value set for pos: `x`.                      |
| `display_in_chat` | `Boolean` | `true` | Also posts the ability and weakness to party chat (`/p`). If you multibox, turn this on for one character only. |
| `duration`     | `Integer`     | `8`     | The duration that the dialogue box stays on screen in seconds after the last ability. `0` keeps it up until the next ability or `aa clear`. |
| `padding`  | `Integer`         | `25`    | The space around the text box that has a background. The value applies to top, bottom, left, and right.                                      |
| `show_ability_name` | `Boolean` | `false` | For Degei & Aita, toggles whether or not the name of the ability used is also shown on screen.                                               |
| background: `opacity`  | `Integer`      | `75`    | The background opacity of the text box. A value of 75 seems to be the same as the default value for EquipViewer. Higher is less transparent |
| font: `size` | `Integer` | `50` | The font size. |
| font: `colour_mode` | `String` | `static` | `static`: elements use their own colour (Stone: yellow, Water: blue, etc.). `random`: same as static for the NMs, but stand-alone abilities (e.g. Slimy Proposal) get a random colour each time, never the same as the previous one. `white`: all text is white. |
| pos: `x`        | `Integer`     | `700`   | The x-position of the top left corner of the text box from the left-hand-side of the window. Ignored if `auto_centre` is set to `true`.      |
| pos: `y`       | `Integer`      | `100`   | The y-position of the top left corner of the text box from the top of the window.                                                            |
| `update_gearswap` | `Boolean` | `false` | Sends the current enemy's weakness to GearSwap. The weakness value is sent to the state: SortieWeakness |

[Top of Page](#aitaaxed)

## Commands

- `AitaAxed`
- `aa` - alias, because typing in 'AitaAxed' is tricky at the best of times

Commands marked **(0.6)** are new in version 0.6. Commands that change a setting save it to `settings.xml` straight away, so it stays after a reload. On/off commands also accept `true`/`false`.

| Option      | Alias |          Description                                                                                                              |
| -------------|------- | ------------------------------------------------------------------------------------------------------------------------ |
| `help`   | `h` | With no arguments (`aa h`), prints all commands as a table in the console, sorted by name. With an argument, shows help for that command.<br />Example: `aa help clear` or `aa h c` will show information on the `aa clear` command |
| `clear`  | `c` | Force clear the screen if the text panel gets stuck on the screen.<br />Example: `aa clear` |
| `test`   | n/a | Shows a dialogue box on the screen with the text "Hello World" with the settings from your `settings.xml` file. Unless `colour_mode` is `white`, "World" will appear in a random colour. |
| `reload` | `r` | Reloads the add-on as if you typed `lua r AitaAxed`.<br />Example: `aa r` |
| `unload` | `u` | Unloads the add-on as if you typed `lua u AitaAxed`.<br />Example: `aa u` |
| `pos x` / `pos y` **(0.6)** | n/a | Sets the x or y position of the box and shows a preview. x is ignored while `auto_centre` is on.<br/>Example: `aa pos x 800`, `aa pos y 50` |
| `auto_centre` **(0.6)** | `ac` | Turns `auto_centre` on or off. With no value it toggles.<br />Example: `aa ac off` |
| `party` **(0.6)** | `p` | Turns party chat output (`display_in_chat`) on or off. With no value it toggles.<br />Example: `aa party off` |
| `duration` **(0.6)** | `d` | Sets how many seconds the box stays up. `0` keeps it up until the next ability.<br />Example: `aa duration 5` |
| `colour` **(0.6)** | `col` | Sets `colour_mode` to `static`, `random` or `white`. With no value it shows the current mode.<br />Example: `aa col random` |
| `show_name` (soon) | `sn` | Sets the value for `show_ability_name`<br />Example: `aa sn true` |
| `padding` (soon) | n/a | Sets the value for the padding around the text in the dialogue box.<br />Example: `aa padding 30` |
| `opacity` (soon) | n/a | Sets the value for the background opacity of the dialogue box. Higher is less transparent.<br />Example: `aa opacity 80` |
| `size` (soon) | n/a | Sets the font size.<br />Example: `aa s 42` |

[Top of Page](#aitaaxed)

## GearSwap Integration

New with version 0.5 is the ability to update GearSwap (default: `false`) with the current enemy weakness based on the previous ability.  This relies on the enemy to use an ability so that AitaAxed knows what to use.  With Leshonn and Gartell this could be quite annoying because it's easy to go a full fight without them ever using an ability which makes them swap hands.

In your GearSwap lua under `user_setup()` add the following two lines:
```lua
state.SortieWeakness = M{['description'] = 'Elemental Weakness'}
state.SortieWeakness:options('Stone', 'Water', 'Fire', 'Aero', 'Blizzard', 'Thunder')
```

Then you could put together a custom command which casts a tier 1 spell based on the value of `SortieWeakness` so that you can just push one macro or shortcut the whole time.

You should see the state change in your chat log. If you use a UI in-game to track your current states, you could have this displayed here so you can see it or override it.

Example screenshots of the states here: https://github.com/Varout/GearSwapLibs
You could even colour-code things like in my SCH UI for the self-skillchains.

## Known Issues

When there is a tonne of lag, sometimes it doesn't pick up the TP move. Currently I have no idea how to resolve this or if it is able to be resolved.

[Top of Page](#aitaaxed)

## Media

### Degei & Aita

<img src="img/aero-light.png" alt="Aero/Light" style="height: 60px;">
<img src="img/fire-light.png" alt="Fire/Light" style="height: 60px;">
<img src="img/thunder-light.png" alt="Thunder/Light" style="height: 60px;">
<img src="img/stone-dark.png" alt="Stone/Dark" style="height: 60px;">
<img src="img/water-dark.png" alt="Water/Dark" style="height: 60px;">

### Leshonn & Gartell

<img src="img/hands-thunder.png" alt="Hands: Thunder" style="height: 60px;">
<img src="img/hands-wind.png" alt="Hands: Wind" style="height: 60px;">

[Top of Page](#aitaaxed)

## Links

Resources used in the making of this add-on.

### Sammeh

&nbsp;&nbsp;&nbsp;&nbsp;Sammeh's React add-on was used as a starting point.<br />
&nbsp;&nbsp;&nbsp;&nbsp;GitHub: https://github.com/SammehFFXI

### Kaiconure (ux/core)

&nbsp;&nbsp;&nbsp;&nbsp;Kaiconure developed the ux/core script.<br />
&nbsp;&nbsp;&nbsp;&nbsp;GitHub: https://github.com/Kaiconure/

### Windower Development

&nbsp;&nbsp;&nbsp;&nbsp;GitHub: https://github.com/Windower/Lua/wiki

## Copyright

Copyright is stated in each lua script based on the guidelines set out in the Windower Documentation

[Top of Page](#aitaaxed)
