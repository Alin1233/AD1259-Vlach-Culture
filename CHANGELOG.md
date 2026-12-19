# Changelog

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
