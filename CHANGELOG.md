# Changelog

## v1.3.1 (2026-12-19)

Vlach character creation, custom artwork and custom cultural traits.

- **Vlach character-creation texts.** Every menu header, backstory option and review summary
  shown for a Vlach character now belongs to the 1250s Carpathians and lower Danube instead of
  Calradia and the Empire: family, early childhood, adolescence (both rural and urban branches),
  youth, young adulthood, starting age, review page, and the StoryMode escape stage if Campaign
  is started. All skills, attributes, traits, focus points and gear stay unchanged. Switching
  back to another culture restores the vanilla/AD1259 texts verbatim. All texts live in
  `Module/ModuleData/vlach_charcreation_strings.xml` with `{=ad1259vlach_cc_...}` ids.
- **Custom Vlach culture artwork.** Replaced the copied Bulgarian art on the culture selection
  screen with two public-domain medieval Vlach artworks packed in
  `Module/GUI/Textures/vlach_culture_art.png`:
  - culture banner: the 1358 *Chronicon Pictum* illumination of the Battle of Posada (1330);
  - culture card: the Cozia Monastery votive fresco of Voivode Mircea the Elder and Mihail.
  Falls back to Bulgaria's art if texture loading ever fails.
- **Custom Vlach cultural traits.** Replaced the three copied vanilla traits (which still
  referred to "Khuzait rulers") with three Vlach-specific `FeatObject`s registered at campaign
  load:
  - *Carpathian Guides* (`vlach_carpathian_guides`): 50% less speed penalty and +15% sight range
    in forests;
  - *Vlach Light Horse and Pass Guards* (`vlach_frontier_horsemen`): 10% cheaper recruiting and
    upgrading mounted and ranged troops;
  - *Transhumant Shepherds* (`vlach_transhumant_flocks`): +25% livestock production (horses,
    mules, cows, sheep) in villages owned by Vlach rulers.
- **Harmony dependency.** `AD1259.Vlach.dll` now depends on `Bannerlord.Harmony` (already
  required by AD1259) to patch character-creation texts and cultural feats cleanly.
- **Tests.** Added checks 13–15 verifying character-creation strings against the real v1.5.7
  assemblies and runtime patch/restore behavior (`vlach` vs `bulgaria`), custom artwork atlas
  and sprite wiring, and custom cultural feat registration and Harmony hooks.

## v1.3.0 (2026-12-19)

Closer to the Vlach lands of 1259. Start a new campaign.

- **Six Vlach companions** with their own backstories, skills and gear. They appear in the
  taverns of Vlach towns:
  - a Carpathian shepherd archer
  - a half-Cuman horse archer
  - an Orthodox monk and scribe (*grămătic*)
  - a kenez's daughter whose land was given to the Hospitallers in 1247
  - *the Roman*, a Vlach who served the Latin emperor and found that Italians understood him
  - a highlander from Grădişte, among the Dacian and Roman ruins of Haţeg.

  See [docs/CONTENT.md](docs/CONTENT.md#companions) for the history behind each one.
- **The four polities of the 1247 Diploma.** AD1259's single Vlach clan is split into four
  clans, all still vassals of Bulgaria:
  - **Seneslau** (`clan_bulgaria_3`, now based in Giurgiu): Seneslau and Ioana. It keeps
    Bacău and Giurgiu.
  - **Litovoi** (`vlach_clan_litovoi`): Litovoi, Eufrosina, Bărbat and Floarea.
  - **Ioan** (`vlach_clan_ioan`): Ioan, with a new wife (Velica) and son (Stan).
  - **Farcaş** (`vlach_clan_farcas`): Farcaş, with a new wife (Neaga) and daughter (Rada).

  The wives and children are invented (the Diploma names only the kenezes). Without them, a
  clan of one lord would die out with him; married lords have more children in game.

  No settlement changes owner. Bărbat is now "Brother of Litovoi" (AD1259 made him a second
  "Voivod of North Oltenia").
- **Noble gear.** The eight Vlach nobles, and the lord, lady and ruler templates used for nobles
  created during the game, wore AD1259's Western crusader outfits (great helms, surcoats,
  heater shields; the cloned civilian templates even had kilts and tartan dresses). They now
  wear eastern noble gear: Rus and Byzantine helmets, lamellar over mail, kite shields, lances,
  sabres and maces. At court they wear long Byzantine-style robes or coats, fur caps and
  cloaks, and the ladies long dresses with a veil.
- **Names.** Added names from 12th-13th century sources (Gelu, Asan, Ioniţă, Dobromir,
  Ivanco): 45 male names, 32 female. The clan-name list keeps the later dynasties and adds
  names built on the 1247 lords and on the lands (Fărcăşeşti, Litoveşti, Haţegani,
  Argeşeni, ...): 18 in all.
- **Villages.** Colentina produced olives and Orhei silk; they now have fisheries and
  vineyards.
- **Texts.** The culture description now covers the Roman self-name (*rumâni*), the Slavonic
  church, and the overlords of 1259: the king of Hungary and the Tatars of the Golden Horde
  north of the Danube, the Bulgarian tsars south of it. In a Vlach kingdom, clan leaders are
  addressed as *Cneaz* / *Cneajna* (the game picks the title by the kingdom's culture, so the
  vassals of Bulgaria keep their plain names), and a female ruler is *Doamna* instead of
  "Voivodess". There is a new noble introduction for calculating characters.
- Tests and build:
  - checks 5a-5c cover the village, clan, gear and name changes
  - new check 5d: the clan split, spouses (two-way, opposite sex, same clan), parents (sex, age
    gap, child in the father's clan), kingdom, banners, no one-man clans
  - check 7 also reads the references inside the XSLT patches, and checks village types,
    voices, troop groups, trait ids and banner colours against what the game data uses
  - check 8 tests every non-ASCII letter of names and texts against the game's fonts
  - new check 12 (every companion has all eight texts, a skill set and sensible gear)
  - the generator refuses a battle gear set in a civilian roster (or the reverse), and a
    template roster that mixes both
  - the build scripts are ASCII-only: Windows PowerShell 5.1 reads a `.ps1` without a BOM as
    ANSI and garbled "Farcaş" in a generated file header.

## v1.2.0 (2026-12-19)

New Vlach troop tree: the troops no longer copy Bulgarian troops. Each has its own level,
skills and 2-3 gear variants, designed in `tools/vlach.config.psd1` from 13th-century Vlach
warfare (light troops, ambushes and archery; the great host of peasants and the small host of
boyars; Cuman influence on the light horse; Byzantine and Rus-Halych influence on the nobles).

- 19 troops (was 16). New: Kenez Guard (26), Veteran Axeman (21), Archer (16), Plăieş (21),
  Veteran Plăieş (26). Removed: Serf, Bowman (`vlach_serf`, `vlach_bowman`); the Axeman's id is
  now `vlach_axeman` (was `vlach_maceman`). Start a new campaign.
- The Vlach Levy is now the **Vlach Peasant** and upgrades to Footman, Hunter or Rider.
- The Dismounted Viteaz now upgrades from the Viteaz (21 -> 26) instead of the Boyar Son.
- Gear is in a new file, `vlach_generated_troop_equipment.xml` (rosters `vlach_<troop>_bat`
  and four shared civilian sets `vlach_civ_*`). Every item is one AD1259 already uses.
- Party templates use the new troops.
- Tests: check 9 also checks the new rosters (horses only for mounted troops, a bow and arrows
  in every set of a ranged troop).

## v1.1.0 (2026-12-19)

Ported to Anno Domini 1259 **v1.5.7** on Bannerlord **v1.5.7**. Not compatible with AD1259 1.4.6.

- Regenerated all data from AD1259 1.5.7 (200 equipment rosters, 28 NPC templates, culture).
- AD1259 1.5.7 reworked the Bulgarian troop tree, so three Vlach troops get new sources
  (troop ids unchanged):
  - *Vlach Maceman* becomes **Vlach Axeman** (the Vlach maceman `bulgaria_basic_root2001` is gone;
    skills and gear now from the Bulgarian elite axeman `bulgaria_basic_root00100`).
  - *Vlach Horse Archer* / *Veteran Horse Archer*: gear from the Bulgarian horse archers
    `bulgaria_basic_root301` / `bulgaria_basic_root3010` (the noble horse-archer line is gone).
  - *Vlach Dismounted Viteaz*: from the Bulgarian shield-bearer `bulgaria_basic_root0000`
    (the dismounted noble `bulgaria_elite_root2` is gone).
  - The noble line now uses `bulgaria_elite_root0` / `01` / `00` / `000`, keeping levels 16/21/26/31.
- Hunter and Bowman follow AD1259's new levels (16 / 21) and Ranged group.

## v1.0.1 (2026-11-10)

- Fixed: the Vlach culture showed placeholder art on the character-creation culture screen
  (copying Bulgaria's art styles threw a NullReferenceException at startup).
- Fixed: the Vlach card in the culture list showed the blank placeholder icon. The card looks
  up the sprite `CharacterCreation\Culture\vlach` by name; Bulgaria's sprites are now
  registered under the Vlach names at startup.
- Tests: check 10 now also copies a culture-art style on a real Gauntlet brush, checks the
  sprite aliases in a real SpriteData, and checks that AD1259 ships the sprites being aliased.

## v1.0.0 (2026-11-10)

First release, for Anno Domini 1259 v1.4.6 on Bannerlord v1.4.8.

- Playable Vlach culture: character creation, description, art, Empire-style backstory group.
- Bonuses: faster in forests, cheaper mounted recruits, more animal production in villages.
- Vlach troop tree: 16 troops (AD1259's Vlach infantry, new light cavalry, noble line).
- Romanian name lists (40 male, 32 female, 8 clans).
- 23 settlements take the Vlach culture (6 Bulgarian-held towns north of the Danube, their 12
  villages, 5 Transylvanian villages). Owners unchanged.
- Clan *Vlachs of Muntenia and Oltenia* and its 8 nobles become Vlach and stay in Bulgaria;
  Johannes → Ioan, Eufrosynia → Eufrosina.
- 200 equipment rosters and 28 NPC templates cloned from Bulgaria for the new culture.
