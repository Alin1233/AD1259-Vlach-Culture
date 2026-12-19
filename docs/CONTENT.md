# Content reference

Everything the submod adds or changes. Source of truth: `tools/vlach.config.psd1` (design),
`Module/ModuleData/*.xslt` (patches) and the generated files.

## The Vlach culture (`vlach`)

| Property | Value |
|---|---|
| Name | Vlach |
| Playable | yes (`is_main_culture="true"`, registered with AD1259's character creation) |
| Colours | `#830808` dark red / `#F4CA14` gold (the AD1259 Vlach clan banner) |
| Culture banner | banner of the clan *Vlachs of Muntenia and Oltenia* |
| Start position | Giurgiu (747, 1011) |
| Backstory group | Empire-style narrative (same as Bulgaria in AD1259) |
| Character-creation art | Bulgaria's four parallax layers |
| Parents' names | Radu and Ana |
| Shared with Bulgaria | townsfolk, militia, villagers, caravans, tournament teams, mercenaries, clan banner icons, default policies |

### Bonuses

| Bonus | Feat id | Flavour |
|---|---|---|
| Faster party movement in forests | `battanian_forest_speed` | Carpathian forests |
| Cheaper mounted recruits | `khuzait_cheaper_recruits_mounted` | Vlach light horse |
| More animal production in villages | `khuzait_increased_animal_production` | Transhumant shepherds |

Only existing feat ids can be used; the exact percentages are those of the base game.

### Names

- **Male (40):** Basarab, Litovoi, Seneslau, Bărbat, Farcaş, Ioan, Mircea, Radu, Vlad, Dan,
  Mihail, Neagu, Stanciu, Dragoş, Bogdan, Iuga, Costea, Stefan, Petru, Roman, Alexandru, Iancu,
  Mihnea, Laiotă, Vlaicu, Negru, Stoica, Oprea, Dragomir, Stan, Dumitru, Andrei, Toma, Lupu,
  Ursu, Coman, Balc, Drag, Tihomir, Nan
- **Female (32):** Ana, Maria, Elena, Ioana, Despina, Stana, Rada, Neaga, Calea, Marina,
  Smaranda, Domnica, Ilinca, Velica, Anca, Bălaşa, Voica, Stanca, Caplea, Anastasia, Irina,
  Teodora, Margareta, Florica, Dobra, Neacşa, Floarea, Eufrosina, Vişa, Sora, Muşa, Zamfira
- **Clans (8):** Basarab, Dăneşti, Drăculeşti, Muşatini, Craioveşti, Bogdăneşti, Lupeşti, Bărbăteşti

Letters are limited to those AD1259's own texts already use (ă â î ş); ș/ț (comma below) are
avoided because the game fonts are not known to contain them. "Stefan" is written without
Ş for the same reason.

### Texts

`vlach_strings.xml`: culture description, adjectives, realm names (*Voivodeship of Wallachia*,
ruler *Voivode / Voivodess*), and how Vlach nobles introduce themselves.

## Troop tree

Designed in `tools/vlach.config.psd1` (v1.2.0); nothing is copied from AD1259's troops. Gear is
in `vlach_generated_troop_equipment.xml`: roster `<id>_bat` per troop (2-3 variants) and four
shared civilian sets (`vlach_civ_peasant`, `_soldier`, `_rider`, `_noble`).

| Troop | Id | Level | Role | Upgrades to | Gear |
|---|---|---|---|---|---|
| Vlach Peasant | `vlach_levy` | 6 | Infantry | Footman, Hunter, Rider | Pitchfork, hatchet or club, stones; sheepskin, fur cap, wrapped shoes |
| Vlach Footman | `vlach_footman` | 11 | Infantry | Spearman, Axeman | Spear, wicker or round shield, hatchet, stones; padded or leather |
| Vlach Spearman | `vlach_spearman` | 16 | Infantry | Veteran Spearman | Spear, javelins, round shield, axe or mace; padded coat, hide cap, wolf pelt |
| Vlach Veteran Spearman | `vlach_veteran_spearman` | 21 | Infantry | Kenez Guard | Spear, javelins, round or kite shield; fur over mail, conical or nasal helmet |
| Vlach Kenez Guard | `vlach_kenez_guard` | 26 | Infantry | | Spear, javelins, kite shield, mace; mail hauberk, Halych/Rus helmet with aventail |
| Vlach Axeman | `vlach_axeman` | 16 | Infantry | Veteran Axeman | Two-handed axe, hand axe, stones; leather or fur armour |
| Vlach Veteran Axeman | `vlach_veteran_axeman` | 21 | Infantry | | Two-handed axe, hand axe, round shield; mail, nasal or conical helmet |
| Vlach Hunter | `vlach_hunter` | 11 | Ranged | Archer | Hunting bow, hatchet or seax; sheepskin, hood or wolf pelt |
| Vlach Archer | `vlach_archer` | 16 | Ranged | Plăieş | Mountain bow, axe; leather tunic, leather cap |
| Vlach Plăieş | `vlach_plaies` | 21 | Ranged | Veteran Plăieş | Recurve bow, barbed arrows, axe or mace; studded leather, leather helmet |
| Vlach Veteran Plăieş | `vlach_veteran_plaies` | 26 | Ranged | | Heavy recurve bow, bodkin arrows; leather lamellar, steel helmet |
| Vlach Rider | `vlach_rider` | 11 | Horse archer | Horse Archer | Nomad bow, sabre, light spear; fur coat; steppe or Chernomor horse |
| Vlach Horse Archer | `vlach_horse_archer` | 16 | Horse archer | Veteran Horse Archer | Steppe bow, sabre, steppe shield; striped steppe coat, leather helmet |
| Vlach Veteran Horse Archer | `vlach_veteran_horse_archer` | 21 | Horse archer | | Composite steppe bow, mace or sabre; lamellar, nomad helmet |
| Vlach Boyar Son (noble root) | `vlach_noble_youth` | 16 | Cavalry | Viteaz | Spear, kite shield, sword or sabre; padded armour, nasal helmet; Galician or Chernomor horse |
| Vlach Viteaz | `vlach_viteaz` | 21 | Cavalry | Curtean, Dismounted Viteaz | Lance, kite shield, sabre; mail, lamellar shoulders, Halych/Rus helmet |
| Vlach Curtean | `vlach_curtean` | 26 | Cavalry | Boyar | Lance, kite shield, mace, sabre; lamellar or plated mail; half-barded horse |
| Vlach Boyar | `vlach_boyar` | 31 | Cavalry | | Lance, kite shield, noble sword, pernach; Byzantine noble lamellar or scale, decorated helmet; barded charger |
| Vlach Dismounted Viteaz | `vlach_dismounted_viteaz` | 26 | Infantry | | Spear, javelins, kite shield, mace; mail and lamellar |

Historical basis: lightly armoured mountain fighters relying on ambush and archery (at Posada,
1330, Basarab's men destroyed a royal Hungarian army in a pass with arrows and stones); the
"great host" of peasants and shepherds and the "small host" of boyars and their armed men;
local leaders called knezi (cnezi) and voivodes (Litovoi and Seneslau in 1247-1277); Cuman
influence on the light horse (Vlachs and Cumans fought together for the Asens from 1186);
Byzantine, Bulgarian and Rus-Halych influence on noble armour. Folk dress: sheepskin vest
(*cojoc*), fur cap (*căciulă*), wrapped shoes (*opinci*), wolf pelts, the axe (*bardă*).
*Plăieş* (mountain-pass guard), *viteaz* (warrior) and *curtean* (court warrior) are attested
from the 14th-15th century; they name the same social groups. Skill values follow AD1259's
scale for each level.

### Party templates (`vlach_party_templates.xml`)

| Template | Used for |
|---|---|
| `kingdom_hero_party_vlach_template` | starting / reinforcement troops of Vlach lords |
| `patrol_party_vlach_template_level_1..3` | patrols of Vlach towns |
| `rebels_vlach_template` | rebels raised in Vlach towns |
| `vassal_reward_troops_vlach` | troops granted by a Vlach ruler to a new vassal |

Villagers, caravans and militia use Bulgaria's templates.

## Map changes

### Settlements that become Vlach (23)

Owners are unchanged. Culture decides the notables (Vlach templates, Romanian names) and the
volunteers (Vlach troop tree).

| Settlement | Type | Owner (unchanged) |
|---|---|---|
| Bacău | town | Vlachs of Muntenia and Oltenia (Bulgaria) |
| Suceava, Huşi, Bârlad | villages of Bacău | same |
| Giurgiu | town | Vlachs of Muntenia and Oltenia (Bulgaria) |
| Colentina, Turnu | villages of Giurgiu | same |
| Piteşti | town | Bulgarian royal clan |
| Craiova, Corabla | villages of Piteşti | same |
| Bălţi | town | Bulgarian royal clan |
| Soroca | village of Bălţi | same (Lomachyntsi, a Ruthenian village, stays Halych) |
| Kellia (Chilia) | town | Bulgarian clan 2 |
| Oblucita, Palada | villages of Kellia | same |
| Mauricastro (Cetatea Albă) | town | Bulgarian royal clan |
| Orhei, Căuşeni | villages of Mauricastro | same |
| Hunyad (Hunedoara) | village of Soimos Castle | Hungary |
| Doboka (Dăbâca) | village of Kraszna Castle | Hungary |
| Kolozsvár (Cluj) | village of Gyulafehérvár | Hungary |
| Küküllővár (Cetatea de Baltă) | village of Gyulafehérvár | Hungary |
| Prázsmár (Prejmer) | village of Kronstadt Castle | Hungary |

The test suite checks that no Bulgarian-culture village of these six towns was left out.

### The Vlach clan and its nobles

`clan_bulgaria_3` *Vlachs of Muntenia and Oltenia* gets the Vlach culture and **stays in the
Kingdom of Bulgaria**. Its nobles:

| Id | Name | Change |
|---|---|---|
| `lord_bulgaria_3a` | Seneslau, Voivod of Muntenia (clan leader) | culture |
| `lord_bulgaria_3b` | Ioana | culture |
| `lord_bulgaria_3c` | **Ioan**, Kenez of South Oltenia (was "Johannes") | culture, name |
| `lord_bulgaria_3d` | Farcaş, Kenez of North Oltenia | culture |
| `lord_bulgaria_3e` | Litovoi, Voivod of North Oltenia | culture |
| `lord_bulgaria_3f` | **Eufrosina** (was "Eufrosynia") | culture, name |
| `lord_bulgaria_3g` | Bărbat, Voivod of North Oltenia | culture |
| `lord_bulgaria_3h` | Floarea | culture |

## Templates cloned from Bulgaria

Generated, retagged `Culture.vlach`, ids with `bulgaria` replaced by `vlach`:

- **200 equipment rosters**: character creation (all stages, parents, "show" outfits),
  coming-of-age and marriage cutscenes, lord / lady / ruler templates, child and teenager
  outfits, child-education outfits, wanderer/companion/gangster templates.
- **28 NPC templates**: 15 notables, 3 headmen, 4 lord templates (for lords generated in game
  and rebellions), 6 child-education templates.
