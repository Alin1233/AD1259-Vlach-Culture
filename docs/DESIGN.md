# Design notes

How the submod works and why it is built this way. Facts below were checked against
AD1259 v1.5.7 and Bannerlord v1.5.7 (first written for AD1259 v1.4.6 on v1.4.8; assemblies inspected by reflection, data parsed directly).

## Principles

1. **Never modify AD1259.** All changes are made from a separate module that loads after it.
   Uninstalling the submod restores AD1259 exactly.
2. **Data over code.** Culture, troops, texts, templates and map changes are module XML. The DLL
   only does what data cannot do.
3. **Patch, do not copy.** Changes to AD1259 objects (settlements, villages, the clan, nobles
   and their heroes) are XSLT patches that touch single attributes or, for the nobles' gear,
   the `<Equipments>` element. They are not copies of AD1259 files.
4. **Generate what is mechanical.** The 228 culture-tagged templates are produced from Bulgaria's
   by a deterministic script, and the generated files are checked in and tested for being in
   sync with the config.
5. **Fail soft.** If AD1259 changes, the DLL reports the problem on the main menu and the
   rest of the game is unaffected.

## How Bannerlord loads module data

For each `XmlName id` (e.g. `Settlements`), the game walks the modules in load order and the
`XmlNode`s of each module in order. For every file it:

1. applies `<path>.xslt` from the same folder, **if it exists**, to the data merged so far
   (all earlier modules), and
2. merges `<path>.xml` into the result.

AD1259 itself relies on this: its `settlements.xslt` removes every vanilla `Settlement` before
its own `settlements.xml` adds the AD1259 map. Because the transform runs *before* the module's
own file, an `.xslt` needs a (here empty) `.xml` partner to be triggered at all. That is why
the submod ships `vlach_settlements.xml`, `vlach_clans.xml`, `vlach_lords.xml` and
`vlach_heroes.xml` with only a root element. The test suite (check 2) fails if an `.xslt` has no declared partner.

Each patch is an identity transform plus templates for the attributes that change, for example:

```xml
<xsl:template match="Faction[@id='clan_bulgaria_3']/@culture">
    <xsl:attribute name="culture">Culture.vlach</xsl:attribute>
</xsl:template>
```

## Why so many templates are cloned

A culture is more than its `<Culture>` element. The game looks things up **by culture id** or
**by culture tag**, and a missing entry means a crash, an empty outfit or a skipped feature:

| Looked up by | Examples | Where it matters |
|---|---|---|
| id pattern `..._<culture>...` | `player_char_creation_vlach_retainer_m`, `mother_char_creation_farmer_vlach`, `player_char_creation_childhood_age_vlach_hunter_f`, `comingofage_kid_vlach_cutscene_template` | character creation, cutscenes |
| id pattern | `child_education_equipments_stage_1_page_0_branch_0_vlach`, `child_education_templates_stage_2_page_0_branch_0_vlach` | child education (Birth and Aging) |
| `culture` + `Flags` | `vlach_bat_template_*` (IsLordTemplate), `vlach_king_template_*` (IsKingdomRulerTemplate), `child_template_vlach_*` (IsChildEquipmentTemplate) | outfits of lords, ladies, rulers and children generated during the game |
| culture lists | `notable_templates`, `lord_templates`, `rebellion_hero_templates` | notables of Vlach settlements, new lords, rebels |
| text id `<string>.<culture>` | `str_culture_description.vlach`, `str_faction_ruler.vlach` | UI and dialogue |

`tools/Generate-ModuleData.ps1` clones every roster of Bulgaria's three culture-specific
equipment files whose id contains `bulgaria`, except two groups that are only referenced
explicitly by Bulgarian NPCs (`spc_notab*`, `npc_*_equipment_bulgaria`). It retags them
`Culture.vlach` and replaces `bulgaria` with `vlach` in the id. Check 8 verifies that every such
Bulgarian roster has a Vlach twin with identical `Flags`.

The cloned notables keep pointing at Bulgaria's equipment rosters, which keeps their outfits
identical. Three AD1259 notable templates reference rosters that do not exist
(`spc_notable_bulgaria_3`, `_3b`, and `_3c`, which is spelled `spc_notabble_bulgaria_3c` in
AD1259). The clones drop those dangling references (a comment marks the spot) and keep their
other, valid equipment sets.

## The DLL

`src/AD1259.Vlach` uses Harmony (`Bannerlord.Harmony`, already required by AD1259) only for
things Bannerlord's XML data layer cannot express.

### 1. Registering the culture with AD1259's character creation

AD1259 does not read its playable cultures from data. `AD1259.Patches.CustomCultureDefinitions`
holds static `HashSet<string>` fields, and AD1259's own Harmony patches of
`CharacterCreationCampaignBehavior` consult them:

| Set | Effect of containing `vlach` |
|---|---|
| `AllCultureIds` | the culture is offered on the selection screen (`InitializeCharacterCreationCultures` prefix) |
| `CulturesWithOwnEquipmentsIds` | equipment ids such as `player_char_creation_vlach_...` are used as-is instead of being remapped to a vanilla culture |
| `EmpireCultureIds` | family, childhood, youth and adulthood options of the Empire narrative are shown (same group as Bulgaria) |

`CultureRegistration.Register` finds the loaded `AD1259` assembly, resolves all three fields
**before** changing any of them (no partial registration), and adds the id. It is idempotent
and uses only base-library types, so check 10 can run it against the real `AD1259.dll`
outside the game. It runs in `OnSubModuleLoad`, which is safe because `DependedModules` makes
AD1259 load first, and character creation reads the sets much later.

### 2. Why the DLL uses Harmony: character-creation texts

Bannerlord v1.5.7 constructs every `NarrativeMenu`, `NarrativeMenuOption` and
`ReviewPageDescription` inline in C# (`CharacterCreationCampaignBehavior` and
`StoryModeCharacterCreationCampaignBehavior`) via `new TextObject("{=id}...")`, not via
culture-keyed `GameText` lookups. In addition, `LocalizedTextManager.LoadLanguage` skips XML
translation files when the active language is English, and replacing a vanilla `{=id}` globally
would change the text for every Empire-group culture (`bulgaria`, `greek`, `italian`, ...).

Menus and options are built once inside `CharacterCreationManager`'s constructor (before a
culture is picked) and are never rebuilt when the player goes back and changes culture.
`CharacterCreationTexts` therefore hooks two methods with Harmony id `AD1259.Vlach`:

- **Postfix** on `CharacterCreationContent.SetSelectedCulture` (fires whenever the player picks
  or changes culture);
- **Prefix** on `CharacterCreationManager.StartNarrativeStage` (fires on entering the narrative
  stage after FaceGen, so male/female youth descriptions match the chosen sex).

On first sight of any `NarrativeMenu`, `NarrativeMenuOption` or `CharacterCreationContent`, it
snapshots the original `TextObject` references in a `ConditionalWeakTable` (preserving AD1259's
own `FixYouthMenuTextsPatch` edits for other cultures). When `SelectedCulture.StringId == "vlach"`,
it resolves each mapped `str_ad1259vlach_cc_*` id from `vlach_charcreation_strings.xml` via
`GameTexts.TryGetText` and writes the fields by stable `StringId`. For any other culture it
restores the snapshotted originals verbatim. Missing string ids log `[AD1259_Vlach]` and keep
the original text.

### 3. Why the DLL uses Harmony: custom Vlach cultural traits

Vanilla cultural feats are hardcoded in `DefaultCulturalFeats.InitializeAll()` and checked by
reference in the default campaign models. Using vanilla feat ids meant Vlach still displayed
text like "in villages owned by Khuzait rulers".

`VlachCulturalFeats` adds a Harmony postfix to `DefaultCulturalFeats.InitializeAll()` (which
runs before `SPCultures` XML loads on both new campaigns and save loads) to register three
Vlach `FeatObject`s in `MBObjectManager` (`vlach_carpathian_guides`, `vlach_transhumant_flocks`,
`vlach_frontier_horsemen`), and postfixes the five default campaign models that enforce them:
`DefaultPartySpeedCalculatingModel.CalculateFinalSpeed`, `DefaultMapVisibilityModel.GetPartySpottingRange`,
`DefaultVillageProductionCalculatorModel.CalculateDailyProductionAmount`,
`DefaultPartyWageModel.GetTroopRecruitmentCost`, and
`DefaultPartyTroopUpgradeModel.GetGoldCostForUpgrade`. All speed/spotting hooks check
`PartyBaseHelper.HasFeat` and `CurrentNavigationFace.IsValid()` before touching the map scene.

### 4. Character-creation art

AD1259's `GUI/Brushes/ui_CharacterCreation.xml` defines `Culture.Banner.Layer.1..4` with one
style per culture id, and the culture cards look up `CharacterCreation\Culture\<id>` in
`UIResourceManager.SpriteData`.

`CultureArtStyles` packs the Vlach artwork into a single 2048x1024 RGBA PNG atlas
(`Module/GUI/Textures/vlach_culture_art.png`) loaded at startup via
`Texture.LoadTextureFromPath` (falling back to `Texture.CreateFromMemory`, verifying
`Texture.IsValid`), wrapped in `EngineTexture` -> `TwoDimension.Texture`, and registered under
a custom `SpriteCategory` (`ui_ad1259vlach_cc`) as `CharacterCreation\Culture\vlach` (card),
`vlach_4` (banner painting) and transparent `vlach_1..3` (so Bulgarian parallax figures do not
appear over the painting). It then copies the `bulgaria` style on `Culture.Banner.Layer.1..4`
as `vlach` and binds each style's `Default` layer to the matching `vlach_1..4` sprite. If the
PNG fails to load, `CultureArtStyles.ApplySprites` falls back cleanly to Bulgaria's sprite
aliases.

### Failure behaviour

Problems are written to the rgl log with the prefix `[AD1259_Vlach]` and shown once on the
main menu in red. Every patch, field lookup, string lookup and texture load fails soft: a
broken patch leaves vanilla/AD1259 behaviour untouched instead of crashing character creation.

## Loyalty

Bannerlord's `DefaultSettlementLoyaltyModel` applies **-3 loyalty per day** ("Owner Culture")
when a town's culture differs from its owner clan's culture, and ±1 for the governor's culture
(read from the v1.4.8 assembly: `SettlementOwnerDifferentCultureLoyaltyEffect = -3`).

- Bacău and Giurgiu: owner clan and town are both Vlach, so there is no penalty.
- Villages have no loyalty, so the Transylvanian and other villages are unaffected.
- Piteşti, Bălţi, Kellia and Mauricastro: Vlach towns owned by Bulgarian-culture clans, so the
  penalty applies.

Three options were considered: (a) a Harmony patch treating Vlach and Bulgarian as compatible,
(b) the vanilla penalty, (c) keeping those four towns Bulgarian. **(b) was chosen.** To change
it later, a prefix on `DefaultSettlementLoyaltyModel.GetSettlementLoyaltyChangeDueToOwnerCulture`
could skip the penalty for the vlach/bulgaria pair. Alternatively, remove the four towns from
`vlach_settlements.xslt` and the config.

## Compatibility

- **AD1259 version.** Pinned to v1.5.7 (`DependentVersion`, generator check, DLL checks).
  After an AD1259 update, run `build.ps1 -Generate` and the tests. The tests compare the
  patches with the new data and report renamed or removed ids.
- **Other submods** that change the same settlements, `clan_bulgaria_3`, the
  `lord_bulgaria_3*` nobles or their heroes: XSLT patches compose, so whichever loads later wins
  for the same attribute. A submod that adds heroes to `clan_bulgaria_3` is not affected by the
  clan split; only the six moved heroes change clan.
- **Translations.** New texts use localisation ids prefixed `ad1259vlach_`; the three renamed
  nobles and the renamed clan get new ids, so translation mods show the English names for
  those.
- **Saves.** The culture, troops and settlement cultures are part of the campaign. Start a new
  campaign; do not add or remove the module mid-campaign.

## What the tests cannot cover

`tests/Test-Module.ps1` checks data, patches, references and the DLL logic offline. It cannot
start a campaign. These must be confirmed in game:

- the culture list, art and backstory screens
- the starting equipment of a Vlach character
- Vlach notables in Bacău and Piteşti, and Vlach volunteers there
- the culture of the Vlach nobles in the encyclopedia
