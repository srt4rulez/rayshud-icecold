# rayshud-icecold

My personal version of [rayshud](https://github.com/raysfire/rayshud), a Team Fortress 2 HUD by raysfire. All credit for the HUD goes to them and the contributors listed below. This fork just adds a few changes I wanted.

**[Download this version](https://github.com/srt4rulez/rayshud-icecold/archive/refs/heads/master.zip)**, then follow the [installation steps](#installation) from step 2. The other download links on this page are for the original rayshud.

## What's different

- **Main menu:** uses TF2's own backgrounds, character art and layout, with rayshud's fonts, icons and colors. Buttons that rayshud adds, like the console and Reload HUD, are in a small row above the bottom right icons.
- **Loading screen:** uses TF2's own background and map photo, with rayshud's large map name.
- **Medic heal target:** now sits just below the crosshair. It used to be low on the screen, where it was hard to see while healing.
- **Class selection:** shows the class models, like TF2's own menu, but with the map behind them instead of the beige room and chalkboard. The top and bottom bars are solid, so the MvM wave display and control points don't show through them. I think it looks better and is easier to read than rayshud's version. The class tips sit in a dark panel that's wide enough to stop long ones being cut off. It still uses rayshud's font and has hotkeys.
- **MvM scoreboard:** shows the mission's difficulty above its name, which rayshud left out.
- **MvM upgrade station:** uses deep teal cards to match the HUD, instead of TF2's brown and orange. The upgrade names and prices are also slightly smaller.
- **MvM credits box:** says "Remaining" instead of "Missed", because it counts credits you can still pick up. During a wave, red means some are gone for good.
- **MvM Spy disguise:** the credits move up while you're disguised, so the disguise panel no longer covers them. The disguise panel is also slightly taller, to match the credits boxes.
- **MvM respawn timer:** always sits below the wave display. Sometimes it used to cover it.
- **MvM revive panel:** shows **Decline** and **Hide** side by side. Hide used to cover Decline, so you could not read it.
- **MvM Mission Complete screen:** no longer opens as an empty backdrop with no way to close it. There is always a **Done** button.
- **Control points:** the A to E letters, and the point names on Steel, use rayshud's font instead of TF2's.
- **Hotkeys:** are all shown the same way, like **(E) Continue**. That includes the welcome, map info and movie screens, team and class selection, round info, the loadout and the store. Most of these keys already worked, but some screens never told you, and the others each showed it differently.
- **Normal casing:** menus, buttons, meters and titles use normal casing, like "Community Market", instead of a mix of capitals and normal text. Names like BLU, RED and KDR stay in capitals. If you play in another language, some of these may show in English.
- **Cut-off text:** titles and names no longer lose the bottoms of letters like g, p and y. This includes the map info and welcome titles, offline practice, voting, trading and team names.
- **Accent color:** can be changed in HUD Options, for anyone who'd like something other than cyan. The MvM upgrade station follows it too. Pick one, then click **Restart to apply**, which closes TF2 and opens it again. If you're in a match, you'll leave it.
- **Damage color:** HUD Options now marks the one you picked.

| Key | Action |
| --- | --- |
| <kbd>E</kbd> | Continue, close, skip the movie or edit your loadout |
| <kbd>Q</kbd> | Back, cancel or exit the store |
| <kbd>W</kbd> | Watch the movie |
| <kbd>R</kbd> | Replay the movie (training only) or pick a random class |
| <kbd>1</kbd> to <kbd>4</kbd> | Join BLU, RED, a random team or spectate |

## Known quirks

- If you open map info after joining a team, `(Q)` still shows but does nothing. TF2 hides the Back button there, and the HUD can't hide the label with it.
- `(W)` can also show without its button, on maps with no movie or one you haven't watched yet.
- After **Restart to apply**, TF2 can say the coordinator isn't available and not show your rank for a few seconds, until it reconnects.

## Checking for mistakes

Every push is checked for broken HUD files, such as missing brackets or unknown colors and fonts. To run the same check on Windows, from the HUD's folder:

```powershell
powershell -ExecutionPolicy Bypass -File .github\scripts\check-hud.ps1
```

---

*Everything below is the original rayshud README.*

<div align="center">

  <img width="836" height="417" alt="image" src="https://github.com/user-attachments/assets/3caba8b7-185e-49b9-b5e1-dee541741e6f" />
  
  A simplistic yet bold hud for TF2 made to cut out a lot of clutter included that of the stock hud. Comes with a range of various vivid colors associated with both low health as well as ammo to make important information easily accessible and noticeable.
  
  [![Download](https://img.shields.io/badge/-Download-1B2838?logo=github&logoColor=white)](https://github.com/raysfire/rayshud/archive/refs/heads/master.zip)
  [![Discord](https://img.shields.io/badge/-Discord-5865F2?logo=discord&logoColor=white)](https://discord.gg/hTdtK9vBhE)
  [![comfig huds](https://img.shields.io/badge/-comfig%20huds-009688)](https://comfig.app/huds/page/rayshud/)
  [![tf2huds.dev](https://img.shields.io/badge/-tf2huds.dev-FE5500)](https://tf2huds.dev/hud/rayshud)
  
</div>

Installation
--------

Be sure to back up your old hud folder first! You never know when something might break, and it's always best to be prepared.

1. [Click here to download the latest version](https://github.com/raysfire/rayshud/archive/master.zip). This will download `rayshud-master.zip`
2. Navigate to `C:\Program Files (x86)\Steam\steamapps\common\Team Fortress 2\tf\custom`
3. Extract .zip file contents into the `custom` folder.
4. Ensure that the final file structure resembles the following:
```
tf
└── custom
    └── rayshud
        ├── cfg
        ├── materials
        ├── resource
        ├── scripts
        ├── sound
        └── info.vdf
```

Help/Support
--------
If you find a bug, need help or have a suggestion, [open a support ticket on GitHub](https://github.com/raysfire/rayshud/issues/new) or [join the support Discord server](https://discord.gg/hTdtK9vBhE).

Credits
--------

* omp - For motivating me to start making my own hud, occasional reference, and inspiration.
* m0re - Inspiration, occasional reference.
* Whoever makes PVHUD - Inspiration, occasional reference.
* My team - For dealing with me and giving me constructive feedback all the time.
* Flame - If it weren't for your guide, I couldn't have made this at all. Thanks a million, man.
* clovervidia - For the updated closed captions. Check his Steam Guide [here](https://steamcommunity.com/sharedfiles/filedetails/?id=167785751).
* and YOU, for giving raysfire's HUD a shot. <3

<a href="https://github.com/raysfire/rayshud/graphs/contributors">
<img src="https://contrib.rocks/image?repo=raysfire/rayshud" />
</a>
