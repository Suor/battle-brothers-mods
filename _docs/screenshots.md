# Screenshots for mod pages

Made with bbtales (`~/projects/bbm/bbtales`) in the engine's window: the real game frame (world map, portraits, the
UI page on top), set up by a probe script. Fun Facts' `fun_facts/tales/probe_shots.nut` is the worked example;
finished shots go to `_screenshots/`.

## Running

```sh
cd ~/projects/bbm/bbtales
nice -n 10 ./intel_gpu.sh ./bbtales.py --env ui --show --config video.width=1920,video.height=1080 \
    ../mods/<mod>/tales/probe_shots.nut
```

- A probe is not a `tale_*` file, so suites skip it; it runs when named.
- `--show` keeps the window open after the tests: close it (kill the `target/release/bb` process) once the PNGs
  are in `work/runs/<run>/1/logs/`. The window takes the real mouse: keep yours off it, or it moves the cursor.
- `--config` sets the engine's `settings.txt` keys. 1920x1080 at UI scale 1.0 (the default) is what a vanilla
  player sees at 1080p; `video.ui_scale=1.3` matches 130% in the game's options. `--env game` writes the same keys
  into the game's `config.cfg`.
- `--env game` (the original under Proton) is no reference for text: it mounts every `.dat` of the Steam install,
  a Russian translation's `data_014.dat` included, whose FreeUniversal (a 2017 edit with Cyrillic, also copied
  loose to `data/gfx/fonts/`) has narrower capitals. The engine leaves
  `data_014` out (`BBTALES_SKIP_DATS`), so its text is vanilla's.
- Headless `--env ui` runs the same script without a window: check it there first, shots there are the page only.

## Making the scene believable

- A full company (12), each with background, level (`updateLevel` + `setAttributeLevelUpValues` per level, three
  attributes by role), perks fitting the weapon, equipment by role, a formation: shields and one-handers in the
  front row (slots 0-8), two-tile weapons, bows and crossbows in the second (9-17).
- Gear fits the level, and a ranged bro carries a spare melee weapon and extra ammo in his bag.
- Worn gear in the stash (`item.setCondition(max * k)`), not on the bro the shot is of: his doesn't look half-broken.
  Legends' layered armor takes the whole of it: max is `getArmorMax()`, `getConditionMax()` is its base's alone.
- The stash as players have it (see the user's own shots in `~/Pictures`): cheap grain in stacks of 25, used
  quivers (`setAmmo`), nets, bandages, beast trophies, and the last enemy's gear to sell: armor and helmets at
  25-100% (vanilla drops loot armor only above 30 and 25% of its max), its weapons and painted shields
  (`setFaction(banner)`). No expensive food, no trade goods, no odd potions.
- Every number agrees with the rest: days with the company, lifetime battles and kills, "the most powerful opponent"
  (the highest-XP kill, XP from vanilla's `Const.Tactical.Actor`), wages by daily pay times days, the obituary row
  with the fallen's history. A companion is "with the company from the very beginning", so not hired for money.
- No made-up text unless the user asks: a string the scene fills in (an obituary's cause of death, a name with a
  title) is what the game or a mod would write, so look up its source (the cause is the skill's `KilledString` +
  " by " + the killer, `player.nut` `getObituaryInfo`: an aimed shot gives "Shot by Torkel").
- Fun first, no joke twice across the shots: give each shot its own facts, and let the jokes connect (the archer
  shot two bros in the back, the obituary lists both as "Shot by" him).

## Tricks

- Hover a bro by his portrait: slots keep the bro's id, `$('.is-brother-slot .brother').map(... $(this).data('ID'))`;
  select him first (mousedown, mouseup, click) so the left panel shows him.
- Hide the tooltip before hovering again (`.tooltip-module` `display-none`), or the wait sees the old one.
- Wait some 60 frames before `t.shot`: screens and tooltips fade in.
- The drawn cursor goes where `::UI.setCursorPosition(x, y)` puts it, in window pixels: put it on what's hovered.
- The engine measures the obituary tooltip before its text wraps and places it off-screen; place it as vanilla's
  `setupUITooltip` would (centered over the row, above or below) before the shot.
- A world map entity's tooltip: no mouse moves over the engine's window, and `::Cursor` stays apart from
  `::UI.setCursorPosition`. Center the camera on it, swap `::Cursor` for a table answering the window's center
  (`getX`/`getY`, `isOverUI`/`wasOverUI` false) delegating to the real one, restore it after the shot
  (`translations/tales/probe_shots.nut`).
- `yield` takes only a wait (`t.frames`, `t.until...`): no helper generators.

## Banner

A banner is the Nexus page header: a thin wide strip with no text, the page lays the title over it (Accessory
Companions' is 1300x372), its source kept as `_images/<mod>-header.png`. The first gallery image, 1536x1024, shows in
search results and may carry the title and the mod's points: `_images/<mod>-banner.png`.

The user makes them in the ChatGPT web chat, which keeps BB style best. Codex does it too, from a prompt naming the mod,
what to show (looked up in BB, not made up) and what not, the style spelled out, the size, and the mod's README pasted
in with its link refs at the bottom left out:

```sh
cd ~/projects/bbm/mods  # codex refuses to run outside a git repo
codex exec --sandbox workspace-write "$(cat prompt.txt)" < /dev/null
```

```
Create a banner for a Battle Brothers mod named Accessory Companions, a 3.5:1 strip with no text, at the image tool's
native size. Do not show dogs, start with Direwolves, Webknechts and Serpents (look up how they look in BB) continue to
Lindwurms. Style: Battle Brothers' own key art (its loading screens): a clean detailed digital painting, low camera,
big figures in front cropped by the frame, a crowd and fog behind, strong backlight, muted palette with a few
saturated accents. Save it as a PNG to <absolute path>, do not modify any other files.
Here is its README:

<README>
```

- Codex's image tool draws a wide strip at 2172x724 (3:1), whatever is asked; codex crops or upscales it to the size asked.
- A reference image (`-i ref.png`) only to fix an existing banner, a new one comes out copying it.
- `codex exec resume --last --sandbox workspace-write "<fix>" < /dev/null` iterates on the same picture.
