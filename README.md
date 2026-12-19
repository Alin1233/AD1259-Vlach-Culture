# AD1259 - Vlach Culture

A submod for **[Anno Domini 1259 continued](https://www.nexusmods.com/mountandblade2bannerlord/mods/6723)**
(Mount & Blade II: Bannerlord) that adds a **playable Vlach culture** and gives the Romanian
lands of the AD1259 map Vlach notables, nobles and recruits.

The Vlach clans stay vassals of the Kingdom of Bulgaria and every settlement keeps its owner.

**Download on Nexus Mods: [AD1259 - Vlach Culture](https://www.nexusmods.com/mountandblade2bannerlord/mods/14624)**
(this repository holds the source code; releases are published only on Nexus).

| | |
|---|---|
| Module id | `AD1259_Vlach` (folder `Modules\AD1259_Vlach`) |
| Version | v1.3.1 |
| Requires | Anno Domini 1259 **v1.5.7** and its required mods |
| Built for | Bannerlord v1.5.7 |
| Save games | **New campaign required.** Do not add it to, or remove it from, an existing save. |

## Features

- **Playable at character creation.** "Vlach" appears in AD1259's culture list with its own
  description, custom medieval Vlach artwork (1358 *Chronicon Pictum* Battle of Posada banner
  and Cozia Monastery votive fresco card), Romanian parents' names, and full 1250s Vlach
  backstory texts across every character-creation stage (keeping AD1259's Empire-group skills
  and gear, and leaving other cultures untouched).
- **Custom Vlach cultural traits**
  - *Carpathian Guides* (`vlach_carpathian_guides`): 50% less speed penalty and 15% sight range
    bonus in forests
  - *Vlach Light Horse and Pass Guards* (`vlach_frontier_horsemen`): 10% cheaper recruiting and
    upgrading mounted and ranged troops
  - *Transhumant Shepherds* (`vlach_transhumant_flocks`): 25% production bonus to horse, mule,
    cow and sheep in villages owned by Vlach rulers
- **Vlach troop tree** (19 troops) with its own gear and skills, based on 13th-century Vlach
  warfare: peasant levies with fur caps and sheepskins, spearmen with javelins, axemen, archers
  and *plăieşi* (mountain-pass guards), Cuman-style horse archers, and a noble line of *viteji*,
  *curteni* and *boyars* in Byzantine and Rus-style mail and lamellar.
- **Six Vlach companions** with their own backstories: a Carpathian shepherd archer, a
  half-Cuman horse archer, an Orthodox monk and scribe, a kenez's daughter, *the Roman* (a Vlach
  veteran of the Latin Empire) and a highlander from the Dacian and Roman ruins of Haţeg.
- **Romanian names**: 45 male, 32 female and 18 clan names for every Vlach character generated
  in game (notables, children, new lords, companions), including names of 12th-13th century
  Vlachs from the sources.
- **Vlach lands**: 23 settlements take the Vlach culture (Vlach notables and volunteers):
  - Bulgarian-held towns north of the Danube: Bacău, Giurgiu, Piteşti, Bălţi, Kellia (Chilia),
    Mauricastro (Cetatea Albă) and their 12 Bulgarian villages;
  - Transylvania proper (villages only, Hungary keeps them): Hunyad, Doboka, Kolozsvár,
    Küküllővár, Prázsmár.
- **The four Vlach polities of the 1247 Diploma**: AD1259's clan *Vlachs of Muntenia and
  Oltenia* is split into the clans of Seneslau, Litovoi, Ioan and Farcaş, all vassals of
  Bulgaria. Ioan and Farcaş get a wife and a child each, so their houses can last. The eight
  nobles become Vlach and wear eastern noble gear (Rus and Byzantine
  helmets, lamellar, kite shields, long robes and fur caps) instead of crusader great helms.
  "Johannes" and "Eufrosynia" take their Romanian forms Ioan and Eufrosina.
- **Villages**: Colentina and Orhei produce fish and wine instead of olives and silk.

Full lists are in [docs/CONTENT.md](docs/CONTENT.md).

### Known trade-offs

- Piteşti, Bălţi, Kellia and Mauricastro are Vlach towns owned by Bulgaria's royal clan
  (Bulgarian culture), so they get Bannerlord's normal **"Owner Culture" loyalty penalty
  (-3/day)**. This was chosen on purpose over a code patch; see
  [docs/DESIGN.md](docs/DESIGN.md#loyalty).
- AD1259's Bulgarian troop tree still contains its own Vlach branch (Vlach Taran, Ostean, Pandas,
  Sulitas). Those are Bulgarian-culture troops, recruited in Bulgarian settlements; this
  submod's troops are recruited in the Vlach settlements.
- Village headmen and other notables keep the game's titles (Headman, Artisan, ...): the
  engine sets those by occupation, so *cneaz* or *jude* would need code.
- The POC colour mod built into AD1259 has no Vlach-specific palette; it uses its defaults.

## Installation

### Players

1. Install Anno Domini 1259 v1.5.7 and its requirements as described on its Nexus page.
2. Download the main file from the
   [Nexus Mods page](https://www.nexusmods.com/mountandblade2bannerlord/mods/14624?tab=files).
3. Extract it (7-Zip or Windows) into `...\Mount & Blade II Bannerlord\Modules\`, so that you get
   `Modules\AD1259_Vlach\SubModule.xml`.
4. Right-click `Modules\AD1259_Vlach\bin\Win64_Shipping_Client\AD1259.Vlach.dll` > Properties >
   tick *Unblock* > OK (only if Windows shows that checkbox).
5. In the launcher enable **AD1259 - Vlach Culture** and place it **directly after AD1259**.
6. Start a **new** sandbox campaign and pick *Vlach*.

Load order:

```
Harmony, UIExtenderEx, ButterLib, Mod Configuration Menu
Native, SandBox Core, Birth and Aging Options, CustomBattle, Sandbox, StoryMode
RBM, ExpandedArmouryBL, swadian armoury, Open Source Armory / Saddlery / Weaponry,
Templar Armor, Templar Equipment, Settlement Icons Redesign
AD1259
AD1259 - Vlach Culture      <- here
```

With Novus Launcher, use the preset **"AD1259 + Vlach"** (`NovusLauncher\Presets\AD1259_Vlach.xml`).
Keep the plain **"AD1259"** preset for campaigns started without the submod.

### Uninstalling

Disable the module in the launcher (or delete `Modules\AD1259_Vlach`). Campaigns started with
it need it to stay enabled.

## Troubleshooting

The module writes to Bannerlord's log (`C:\ProgramData\Mount and Blade II Bannerlord\logs\rgl_log_*.txt`)
with the prefix `[AD1259_Vlach]`. A healthy start shows:

```
[AD1259_Vlach] Registered culture 'vlach' with AD1259 (AllCultureIds, CulturesWithOwnEquipmentsIds, EmpireCultureIds).
[AD1259_Vlach] Applied 2 Harmony patch(es) for Vlach character-creation texts.
[AD1259_Vlach] Applied 6 Harmony patch(es) for Vlach cultural feats.
[AD1259_Vlach] Loaded 5 custom character-creation sprite(s) for 'vlach'.
[AD1259_Vlach] Added 4 character-creation art style(s) for 'vlach'.
```

If registration fails (usually a different AD1259 version), a red message appears on the main
menu and the culture is not offered at character creation; nothing else is affected.

## Building from source

Repository layout:

```
Module/                   exactly what is installed (SubModule.xml + ModuleData)
  ModuleData/vlach_generated_*.xml   generated, do not edit by hand
  ModuleData/vlach_*.xml / .xslt     hand-written
src/AD1259.Vlach/         C# entry point (culture registration + culture art)
tools/vlach.config.psd1   every design decision (bonuses, names, troops, settlements)
tools/Generate-ModuleData.ps1        builds the generated files from AD1259's data
tests/Test-Module.ps1     offline test suite
build.ps1                 compile + assemble + test (+ install)
docs/                     design notes and content reference
```

Requirements: Windows, Windows PowerShell 5.1, .NET Framework 4.7.2+, Bannerlord with AD1259
installed. A Roslyn `csc.exe` (Visual Studio / Build Tools) is used if present, otherwise the
.NET Framework `csc.exe` that ships with Windows (the code is kept at C# 5 for that reason).

```powershell
# after changing tools\vlach.config.psd1 (or updating AD1259):
powershell -ExecutionPolicy Bypass -File build.ps1 -Generate

# build + test:
powershell -ExecutionPolicy Bypass -File build.ps1

# build + test + install into the game:
powershell -ExecutionPolicy Bypass -File build.ps1 -Install

# build + test + archive for the Nexus upload (out\AD1259_Vlach-<version>.zip):
powershell -ExecutionPolicy Bypass -File build.ps1 -Package

# custom game folder:
powershell -ExecutionPolicy Bypass -File build.ps1 -GameDir "D:\Games\Mount & Blade II Bannerlord" -Install
```

`build.ps1 -Install` refuses to install if any test fails and only ever replaces a folder whose
`SubModule.xml` has the id `AD1259_Vlach`. `-Package` refuses to build an archive without
running the tests.

## Contributing

Feel free to contribute! Bug reports, ideas, historical corrections and pull requests are all
welcome: open an [issue](https://github.com/Alin1233/AD1259-Vlach-Culture/issues) or send a
pull request. Troops, gear, names, bonuses and settlements all live in
`tools/vlach.config.psd1`, so many changes need no programming: edit it, run
`build.ps1 -Generate`, and make sure the tests pass.

## Credits

- **Anno Domini 1259 continued**: Bubu, d&h, Almo and the original AD1259 team (Yannis and
  contributors). AD1259's files are open source with credit; this submod builds on its data and
  its Vlach clan and nobles.
- Equipment referenced by the Vlach troops comes from the mods AD1259 requires: Swadian Armoury
  (ADamnSexyName), Open Source Armory / Saddlery / Weaponry, Calradic / Expanded Bannerlord
  Armoury, Templar Armor / Equipment. No assets are redistributed; only their ids are used.
- Historical names follow the 1247 Diploma of the Knights Hospitaller (Seneslau, Litovoi,
  Ioan, Farcaş) and the later Wallachian and Moldavian dynasties.
- Character-creation culture artwork uses two public-domain medieval works from Wikimedia
  Commons: the 1358 *Chronicon Pictum* illumination of the Battle of Posada (1330), and the
  Cozia Monastery votive fresco of Voivode Mircea the Elder and Mihail.

## License

[MIT](LICENSE). The generated data files are derived from Anno Domini 1259, whose files are open
source on condition that its authors are credited; keep that credit when redistributing. No
game assets are included. See [NOTICE](NOTICE) for the third-party notice.
