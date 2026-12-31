# rayshud-icecold

A personal fork of [rayshud](https://github.com/raysfire/rayshud), a Team Fortress 2 HUD. This folder is the live install: TF2 loads these files directly from `tf/custom/rayshud`, so every edit is in the game after a reload.

`.github/README.md` lists what this fork changes, why, and its known quirks. Read it first, and update it when a change is visible to players.

## How we work

1. Research first, then propose a plan. Don't build until the user signs off.
2. Do one item at a time.
3. Run the checker, then tell the user exactly how to see the change in game. They test it, because only the game shows whether a HUD change really works.
4. After they sign off, commit, merge to `master` and push. Work on a branch until then.
5. Confirm the GitHub check passed.

`origin` is this fork, `upstream` is the original. Never push or open pull requests to `upstream` unless asked.

## Testing in game

- **Layout and text (`.res`):** HUD Options > Reload HUD, or `hud_reloadscheme` in the console.
- **Loadout screen:** Reload HUD doesn't refresh it, because the game builds it once and keeps it. Restart with `_restart`.
- **Colors, fonts and new images:** need a full restart. `_restart` in the console closes TF2 and opens it again.
- **Never suggest Ctrl+Shift+Alt+R.** It crashes the game.
- **MvM revive panel:** a bot Medic can revive you on a local server. Start a wave as Heavy and stay in spawn. Run `sv_cheats 1`, look at the floor ahead and run `bot -team red -class medic -name doc -frozen -teleport`. Look at its shins and run `bot_mimic_yaw_offset 180; bot_mimic 1; wait 20; bot_mimic 0`, then `bot_forcefireweapon tf_weapon_medigun`, then `kill`.

## Checking files

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\check-hud.ps1
```

Takes about 30 seconds. A pass is `0 new problem(s), 3 found in total`. The 3 come from the original rayshud and are listed in `.github/scripts/known-issues.txt`. The same check runs on GitHub for every push.

## Tools on this PC

- Node, Python, PowerShell 7 and jq aren't installed. The `python` command is only a Microsoft Store placeholder. Use Windows PowerShell 5.1, or Bash and Perl from Git Bash.
- If `git` or `gh` isn't found in Git Bash, run: `export PATH="$PATH:/c/Program Files/Git/cmd:/c/Program Files/GitHub CLI"`
- To read TF2's own HUD files, use `bin/x64/vpk.exe` in the Team Fortress 2 folder on `tf/tf2_misc_dir.vpk`.
- When a panel ignores its `.res` settings, look at how the game uses it in Valve's [source-sdk-2013](https://github.com/ValveSoftware/source-sdk-2013) (`src/game/client/tf` and `src/vgui2`). That's faster than guessing.

## How HUD files behave

- `#base`: when two files set the same key, the one loaded **first** wins. Subkeys merge. A missing `#base` file is ignored by the game.
- Scheme colors: an entry in `Colors` beats one in `BaseSettings` and must be a real color. Only `BaseSettings` can point at another color name, so the accent aliases live there.
- `pin_to_sibling` only works between panels with the same parent.
- The game overrides some text and visibility from code. For example, it sets the Back and Watch Movie button text on the map info screen, so `(Q)` and `(W)` are separate labels in `mapinfomenu.res`.
- On class selection, TF2's wall, floor, chalkboard and the boxes around the class pictures are one 3D model (`MenuBG`), so it's all or nothing. This fork hides it and draws its own tint and tips panel. Tip rows come from `classtipsitem.res` and have a fixed height that fits two lines, so a narrower tips list cuts long tips off. The tips scrollbar is set in `classtipslist.res`, because the game can leave it without a position at first.
- Panel tints look weaker in game than their alpha suggests: `0 0 0 185` still lets about half the brightness through, and `0 0 0 230` about a third.
- MvM uses `spectatortournament.res` while you are dead. A normal match (tested) uses `spectator.res`, even with `cl_use_tournament_specgui 1`. The respawn timer (`ReinforcementsLabel`) sometimes ignored its `if_mvm` position in the tournament file and covered the wave display. From the code, the likely reason is that the file loaded before the game knew it was MvM, but that was never reproduced. Set positions MvM needs there directly, without `if_mvm`.
- On the MvM revive panel (`revivedialog.res`), `ConfirmButton` is the game's Decline button and `CancelButton` is Hide, which only closes the panel. The game turns off keyboard input there, so neither can have a hotkey.
- The class selection bars are solid because MvM's wave display is behind them. The HUD can't hide it while that menu is open, and that menu has no MvM-only settings. The bottom one is tall enough to cover the control points and the bomb icon, which start about 62 units from the bottom.
- The Spy disguise panel shares its corner with the MvM credits, so `HudSpyDisguiseFadeIn` in `hudanimations_custom.txt` moves the credits above the canteen, and `HudCreditsToCorner` moves them back. If you change the credits' position, change it there too. The canteen can't be animated, because every item meter has the same panel name.
- Hotkeys are written `(E) Continue`: key first, round brackets, normal casing. An `&` before a letter makes it the hotkey. Where the label has no `&`, a hidden button such as `teambutton0SC` does the work. The page arrows and class number buttons are left as they were.
- Don't add `allcaps` to labels; this fork removed it everywhere. TF2's own wording is often in capitals too, which stock hides because its main fonts draw lowercase letters as capitals. The "Normal casing" block at the top of `resource/closecaption_english.txt` replaces those phrases, including ones the game sets from code. The game loads that file as text after its own. If a phrase is still in capitals, find it in `tf/resource/tf_english.txt`, add it to the block and restart TF2. The file is UTF-16 with Windows line endings, so keep it that way.
- A label must be at least as tall as its font (`tall` in `clientscheme_fonts.res`), or the bottoms of letters like g, p and y are cut off. Labels that only show numbers are fine shorter.
- `pin_to_sibling` offsets: when both corners are top left, a negative `ypos` moves the panel down. When it is pinned below another panel (top left to bottom left), a positive `ypos` moves it down.
- Play and Start Search can't have hotkeys. The game turns off keyboard input on the whole Play bar, the main menu behind it doesn't support hotkeys, and there is no console command that opens it.

## Accent and damage colors

HUD Options is the `SafeMode` panel in `resource/tools.res`.

- **Colors:** `resource/scheme/accents.res` has six shades per accent, and the default (cyan). `ColorCyan`, `DarkCyan` and similar names now mean "the accent", whatever its color.
- **Clicking a swatch** runs `cfg/rayshud/accent_<color>.cfg`, then `accent_save.cfg`. These save the choice to `tf/cfg/rayshud_accent.txt` and the marker's position to `rayshud_accent_menu.txt`. Both are outside the HUD, so updating it keeps the choice.
- **Saving** uses the Sixense commands to empty each file and the console log to write it. It looks odd, but the console has no normal way to write a file. Keep the steps in order.
- **Loading:** `clientscheme.res` and `sourcescheme.res` load the saved file before `accents.res`. `mainmenuoverride.res` does the same for the markers.
- **Damage colors** work the same way through `damage_<color>.cfg` and `damage_save.cfg`, except TF2 stores the color itself and it applies instantly. The marker only follows swatch clicks, not `hud_combattext_*` typed in the console.

To add an accent: add its six shades to `accents.res`, copy an `accent_<color>.cfg`, and add a swatch to `tools.res`.

Change `mainmenuoverride.res` in both places: `resource/ui/` and `resource/ui/#customizations/Classic Main Menu/`. The two are identical, so edit the first and copy it over the second.

## Main menu

- The positions come from TF2's own `mainmenuoverride.res`, so compare against that when something looks off.
- Icon buttons get their icon, command and tooltip from `resource/gamemenu.res`. The game matches them by name, including inside HUD Options, so names must be unique. That's why the minmode button is `MinmodeIconButton`.
- The loading screen is `statsummary.res`. The game picks the background and map photo, and fills them in by name. `Title` and `MapLeaderboardTitle` sit off screen because the game places its leaderboard under them.

## Things that look wrong but aren't

- **`BuyTint` and `SellTint` in `upgradebuypanel.res`:** hidden 1x1 images that make the + and - buttons take the accent color. The game applies the button's color to the wrong image without them.
- **`IgnoreScheme` on the MvM victory panels:** in `hudmannvsmachinestatus.res` and `mvmvictorycontainer.res`. It makes the game set these panels up before they open. Otherwise a screen size change can leave the Mission Complete screen empty. `BackupDoneButton` sits hidden behind the panels, and only shows if neither panel does. Done can't have a hotkey, because the game turns off keyboard input on this screen.
- **White and grey images in `materials/vgui/pve`:** the HUD tints them. To change them, edit and run `.github/scripts/make-upgrade-images.pl`, then restart TF2.
- **Text in the control point icons:** the A to E letters and Steel's point names are images in `materials/vgui/replay/thumbnails/cp_icons`, so font settings don't change them. To change them, edit and run `.github/scripts/make-control-point-images.ps1`, then restart TF2.

## Left for later

- MvM Mission Complete screen: works in a real Boot Camp match. The Mann Up loot version still needs checking. To test it locally, bind `tf_mvm_force_victory` to a key. Running it with the console open jams the mouse and console.
- README screenshots, in `.github/screenshots`, as before and after pairs. The user takes them. For the "before" shots, temporarily switch the HUD to an older commit, then switch back.
