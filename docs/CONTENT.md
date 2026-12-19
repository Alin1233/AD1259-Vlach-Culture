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
| Backstory group | Empire-style narrative mechanics (same as Bulgaria), with full Vlach texts (`vlach_charcreation_strings.xml`) |
| Character-creation art | Custom atlas (`GUI/Textures/vlach_culture_art.png`): 1358 *Chronicon Pictum* Battle of Posada banner + Cozia Monastery votive fresco card |
| Parents' names | Radu and Ana |
| Shared with Bulgaria | townsfolk, militia, villagers, caravans, tournament teams, mercenaries, clan banner icons, default policies |

### Cultural traits

Custom Vlach `FeatObject`s registered by `VlachCulturalFeats` (three positive traits, matching AD1259's balance across all playable cultures):

| Trait | Feat id | Effect |
|---|---|---|
| Carpathian Guides | `vlach_carpathian_guides` | 50% less speed penalty and 15% sight range bonus in forests |
| Vlach Light Horse and Pass Guards | `vlach_frontier_horsemen` | 10% cheaper recruiting and upgrading mounted and ranged troops |
| Transhumant Shepherds | `vlach_transhumant_flocks` | 25% production bonus to horse, mule, cow and sheep in villages owned by Vlach rulers |

### Character-creation artwork

Packed into `Module/GUI/Textures/vlach_culture_art.png` (2048x1024 RGBA) from two public-domain Wikimedia Commons works:

- **Culture banner (`vlach_4`):** *Battle of Posada (1330)* from the *Chronicon Pictum* (*Képes Krónika*, compiled c. 1358 by Mark of Kalt; illuminated c. 1358–1370 in a Hungarian royal workshop). Caveats: the battle took place 71 years after 1259, the knights' armour reflects 1350s–1360s Angevin-Hungarian fashion, and the Vlach mountain fighters in sheepskins and tall fur caps are drawn from the Hungarian court's perspective.
- **Culture card (`vlach`):** Votive fresco of Voivode Mircea the Elder and his son Mihail in the nave of Cozia Monastery (original church built 1387–1388 and painted c. 1390–1391). Caveat: the nave wall bearing the votive portrait was repainted in 1707 under Constantin Brâncoveanu (Preda Zugravul's workshop), so while the composition follows the late-14th-century prototype, the visible paint layer is early-18th-century Brâncovenesc work.

### Character-creation texts

`Module/ModuleData/vlach_charcreation_strings.xml`, applied only when `vlach` is selected (mechanics, skills, attributes, traits, focus points and gear are unchanged):

| Stage | Vanilla id | Vanilla option | Vlach replacement |
|---|---|---|---|
| Family | `empire_lanlord_option` | A landlord's retainers | A boyar's retainers |
| Family | `empire_merchant_option` | Urban merchants | Danube market traders |
| Family | `empire_farmer_option` | Freeholders | Free village ploughmen |
| Family | `empire_artisan_option` | Urban artisans | Market-town craftsmen |
| Family | `empire_hunter_option` | Foresters | Carpathian foresters |
| Family | `empire_vagabond_option` | Urban vagabonds | River-town drifters |
| Childhood | `childhood_leadership_option` | your leadership skills. | your lead among the children. |
| Childhood | `childhood_brawn_option` | your brawn. | your brawn. |
| Childhood | `childhood_detail_option` | your attention to detail. | your sharp eye and quick feet. |
| Childhood | `childhood_smart_option` | your aptitude for numbers. | your head for figures. |
| Childhood | `childhood_leader_option` | your way with people. | your way with people. |
| Childhood | `childhood_horse_option` | your skill with horses. | your skill with horses. |
| Adolescence (rural) | `education_herder_option` | herded the sheep. | drove flocks to the summer pastures. |
| Adolescence (rural) | `education_smith_option` | worked in the village smithy. | worked at the valley smithy. |
| Adolescence (rural) | `education_engineer_option` | repaired projects. | mended timber and ditches. |
| Adolescence (rural) | `education_doctor_option` | gathered herbs in the wild. | gathered herbs in the hills. |
| Adolescence (rural) | `education_hunter_option` | hunted small game. | tracked game in the woods. |
| Adolescence (rural) | `education_merchant_option` | sold product at the market. | hauled goods to the fair. |
| Adolescence (urban) | `education_watcher_option` | watched the militia training. | watched the town garrison drill. |
| Adolescence (urban) | `education_ganger_option` | hung out with the gangs in the alleys. | ran with rough crowds by the wharves. |
| Adolescence (urban) | `education_docker_option` | helped at building sites. | worked at the wharves and yards. |
| Adolescence (urban) | `education_marketer_option` | worked in the markets and caravanserais. | worked at the market stalls and inns. |
| Adolescence (urban) | `education_tutor_option` | studied with your private tutor. | studied with a monastery scribe. |
| Adolescence (urban) | `education_horser_option` | cared for the horses. | tended the town stables. |
| Youth | `youth_staff_first_option` | joined a commander's staff. | served in a voivode's household. |
| Youth | `youth_guard_empire_register_option` | stood guard with the garrisons. | stood watch in a border fortress. |
| Youth | `youth_rider_high_register_option` | rode with the scouts. | rode with the light horse. |
| Youth | `youth_infantry_option` | trained with the infantry. | mustered with the spearmen. |
| Youth | `youth_skirmisher_option` | joined the skirmishers. | fought with the mountain skirmishers. |
| Youth | `youth_envoys_guard_first_option` | served in an envoy's entourage | rode in an envoy's escort. |
| Adulthood (both) | `adulthood_defeated_enemy_option` | you defeated an enemy in battle. | you cut down an enemy champion. |
| Adulthood (rural) | `adulthood_manhunt_option` | you led a successful manhunt. | you tracked down livestock raiders. |
| Adulthood (urban) | `adulthood_caravan_leader_option` | you led a caravan. | you led a trade train over the passes. |
| Adulthood (urban) | `adulthood_workshop_option` | you invested some money in a workshop. | you set up a town workshop. |
| Adulthood (rural) | `adulthood_investor_option` | you invested some money in land. | you cleared and sold valley land. |
| Adulthood (rural) | `adulthood_hunter_option` | you hunted a dangerous animal. | you slew a great Carpathian bear. |
| Adulthood (urban) | `adulthood_siege_survivor_option` | you survived a siege. | you held the ramparts in a raid. |
| Adulthood (rural) | `adulthood_escapade_high_register_option` | you had a famous escapade in town. | you survived a notorious brawl in town. |
| Adulthood (urban) | `adulthood_escapade_low_register_option` | you had a famous escapade. | you escaped a famous scrape. |
| Adulthood (both) | `adulthood_nice_person_option` | you treated people well. | you earned your neighbours' trust. |
| Starting Age | `age_selection_*_option` (20 / 30 / 40 / 50) | Vanilla age descriptions | Vlach age descriptions (numeric labels unchanged) |
| StoryMode Escape | `escape_*_option` (6 options) | Vanilla Calradia escape options | Danube / Tatar raid escape options (if Campaign mode is started) |
| Review | `ReviewPageDescription` | Calradia adventure summary | Carpathians and lower Danube summary |

### Names

- **Male (45):** Basarab, Litovoi, Seneslau, Bărbat, Farcaş, Ioan, Gelu, Asan, Ioniţă,
  Dobromir, Ivanco, Mircea, Radu, Vlad, Dan, Mihail, Neagu, Stanciu, Dragoş, Bogdan, Iuga,
  Costea, Ştefan, Petru, Roman, Alexandru, Iancu, Mihnea, Laiotă, Vlaicu, Negru, Stoica, Oprea,
  Dragomir, Stan, Dumitru, Andrei, Toma, Lupu, Ursu, Coman, Balc, Drag, Tihomir, Nan
- **Female (32):** Ana, Maria, Elena, Ioana, Despina, Stana, Rada, Neaga, Calea, Marina,
  Smaranda, Domnica, Ilinca, Velica, Anca, Bălaşa, Voica, Stanca, Caplea, Anastasia, Irina,
  Teodora, Margareta, Florica, Dobra, Neacşa, Floarea, Eufrosina, Vişa, Sora, Muşa, Zamfira
- **Clans (18):** Basarab, Dăneşti, Drăculeşti, Muşatini, Craioveşti, Bogdăneşti, Lupeşti,
  Bărbăteşti, Fărcăşeşti, Litoveşti, Seneslăveşti, Ioneşti, Haţegani, Argeşeni, Amlăşeni,
  Bârseni, Jieni, Lotreni

v1.3.0 added names of 12th-13th century Vlachs from the sources: Gelu (*Gelou quidam Blacus*
in the Gesta Hungarorum, c. 1200), and Asan, Ioniţă (Kaloyan, *Ioannitzes* in Niketas
Choniates), Dobromir and Ivanco from the Asen rising of 1185 and its aftermath. Names of later
rulers (Basarab, Mircea, Mihnea, ...) stay in the pool for variety. The clan names, which the
game uses for clans it creates later, add "-eşti" patronymics built on the lords of 1247 and
1279 and names for the people of a land (Haţegani: the people of Haţeg) to the later
dynasties.

Romanian letters use the cedilla forms ş ţ: the game's text fonts (Galahad, Fira Sans) contain
ă â î ş ţ but not the comma-below ș ț. Check 8 tests every non-ASCII letter of the module's
names and texts against both fonts.

### Texts

`vlach_strings.xml`: culture description, adjectives, realm names (*Voivodeship of Wallachia*,
ruler *Voivode*, or *Doamna* for a woman, the title of a ruler's lady), the title clan leaders
are addressed with (*Cneaz* / *Cneajna*), and how Vlach nobles introduce themselves. The game
picks that title by the culture of the clan leader's kingdom, so it shows only in a Vlach
kingdom (one the player founds). The four Vlach clans serve Bulgaria, for which AD1259 defines
no title, so Seneslau, Litovoi, Ioan and Farcaş appear under their plain names. Calling every
noble *Cneaz* is a simplification: voivodes such as Seneslau ranked above the kenezes, and
*cneajnă* properly means a prince's daughter (a kenez's wife was a *cneaghină*).

The culture description and one introduction (for calculating nobles) carry the Roman
identity: the Vlachs speak a Romance language and probably already call themselves *rumâni*,
from *Romanus*, while they follow the Slavonic rite of the Bulgarian and Greek churches. No
charter of theirs survives before the 1360s (Vladislav Vlaicu's). The self-name is first written down in the
16th century (Italian travellers, the Neacşu letter of 1521). That it was used in 1259 is an
inference, but a common one.

Village headmen and other notables keep the game's titles (Headman, Artisan, ...). The engine
sets those by occupation, so *cneaz* or *jude* for headmen would need code.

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
local leaders called knezi (cnezi) and voivodes (Litovoi and Seneslau in 1247; a Litovoi fell around 1277-1280); Cuman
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

### The Vlach clans and their nobles

AD1259 puts all eight Vlach nobles in one clan, *Vlachs of Muntenia and Oltenia*
(`clan_bulgaria_3`). The 1247 Diploma of the Knights Hospitaller, issued by Béla IV of Hungary,
names four separate Vlach lords: the kenezates of Ioan and Farcaş, which the king gave to the
knights; the land of the voivode Litovoi (*terra Lytua*), left to the Vlachs; and the land of
the voivode Seneslau east of the Olt. The knights kept half of the royal revenues from
Litovoi's land, and Haţeg (*terra Harszoc*), named beside it, stayed with the king. A voivode
Litovoi fell fighting the Hungarian king's men around 1277-1280 and his brother Bărbat was
captured and ransomed; I. A. Pop argues he may not be the Litovoi of 1247. Since v1.3.0 the nobles are split
into these four clans. All of them **stay in the Kingdom of Bulgaria**, as before, and no
settlement changes owner.

| Clan | Id | Tier | Home | Banner | Members |
|---|---|---|---|---|---|
| Seneslau | `clan_bulgaria_3` (renamed, patched by `vlach_clans.xslt`) | 4 | Giurgiu (was Bacău) | AD1259's Vlach banner | Seneslau, Ioana |
| Litovoi | `vlach_clan_litovoi` | 3 | Piteşti | the same, blue | Litovoi, Eufrosina, Bărbat, Floarea |
| Ioan | `vlach_clan_ioan` | 2 | Piteşti | the same, green | Ioan, Velica (26), Stan (6) |
| Farcaş | `vlach_clan_farcas` | 2 | Piteşti | the same, brown | Farcaş, Neaga (20), Rada (2) |

The new clans are generated into `vlach_generated_clans.xml`, and `vlach_heroes.xslt` moves the
heroes. Seneslau keeps Bacău and Giurgiu. The others start without fiefs, at Piteşti (Craiova,
one of its villages, is in Oltenia). Their historical lands (north Oltenia, Haţeg) are not held
by Bulgaria on the AD1259 map.

The Diploma names only the kenezes, so their families are invented: Ioan's wife Velica and son
Stan, Farcaş's wife Neaga and daughter Rada (`vlach_generated_nobles.xml`,
`vlach_generated_heroes.xml`). They give each clan an heir, and married lords have more
children in game. Their faces are AD1259 face keys with a few facial features changed.

| Id | Name | Clan | Change |
|---|---|---|---|
| `lord_bulgaria_3a` | Seneslau, Voivod of Muntenia (leader) | Seneslau | culture, gear |
| `lord_bulgaria_3b` | Ioana | Seneslau | culture, gear |
| `lord_bulgaria_3c` | **Ioan**, Kenez of South Oltenia (was "Johannes") | Ioan (leader) | culture, gear, name |
| `lord_bulgaria_3d` | Farcaş, Kenez of North Oltenia | Farcaş (leader) | culture, gear |
| `lord_bulgaria_3e` | Litovoi, Voivod of North Oltenia | Litovoi (leader) | culture, gear |
| `lord_bulgaria_3f` | **Eufrosina** (was "Eufrosynia") | Litovoi | culture, gear, name |
| `lord_bulgaria_3g` | **Bărbat, Brother of Litovoi** (was a second "Voivod of North Oltenia") | Litovoi | culture, gear, name |
| `lord_bulgaria_3h` | Floarea | Litovoi | culture, gear |

### Noble gear

AD1259 dresses the Vlach and Bulgarian nobles as Western crusaders: great helms, surcoats and
heater shields. The cloned culture templates even included kilts and tartan dresses. Vlach
boyars of the 13th century probably fought as eastern heavy cavalry, as in Bulgaria and Rus, with
Byzantine, Rus-Halych and Cuman influences; those under Hungary also used Western gear. No
direct evidence of their equipment survives. At court the Bulgarian nobles of 1259 wore
Byzantine-style long robes, as the donor portraits of the Boyana church show. The noble sets in the config:

| Set | Used by | Gear |
|---|---|---|
| `lord_battle` (3 variants) | the eight nobles (`vlach_lord_combat`), lord and lady battle templates | Rus noble helmet, Bukvitza helmet or Byzantine officer's kettle; Byzantine lamellar over mail or scale; lamellar shoulders or fur cloak; kite shield, lance, sword or sabre, mace; charger or noble horse with half barding |
| `lord_civilian` (3) | noblemen (`vlach_lord_noncombat`), lord civilian templates | fur hats, decorated tunic, luxury coat or Byzantine noble robes, fur cloak, sword or sabre |
| `lady_civilian` (3) | noblewomen (`vlach_noble_lady`), lady templates | rich dresses with a head scarf or veil, fur cloak |
| `ruler_battle`, `ruler_civilian`, `ruler_lady_civilian` | a Vlach kingdom's ruler (player-founded) | as the lords, with an imperial spatha, a decorated hat or a tiara |

### Village productions

| Village | AD1259 | Now | Why |
|---|---|---|---|
| Colentina (Giurgiu) | olive groves | fisheries | the Colentina is a marshy river with ponds on the Wallachian plain (today a chain of lakes made by 1930s dams); olives do not grow there |
| Orhei (Mauricastro) | silk | vineyards | no silk production there; the Codri hills are old wine country |

## Companions

Six wanderer templates (`vlach_generated_wanderers.xml`), with skills in
`vlach_generated_skills.xml` and backstories in `vlach_wanderer_strings.xml`. They appear in the
taverns of Vlach-culture towns. `{FIRSTNAME}` is drawn from the Vlach name lists.

| Companion | Role | Main skills | Historical basis | Fiction or legend |
|---|---|---|---|---|
| {FIRSTNAME} the Shepherd | archer, scout | Bow 150, Scouting 130 | transhumance between the mountains south of the Olt and the Danube; *terra Blacorum* (1222) and *silva Blacorum et Bissenorum* (1224), usually placed in what was later Făgăraş; the Tatar invasion of 1241 | his family |
| {FIRSTNAME} Coman | horse archer | Riding 150, Bow 130 | Coman, a Romanian name from "Cuman"; the Cuman bishopric of Milcov (1227-1228); the Vlach-Cuman alliance of the Asen rising; Khan Köten's Cumans in Hungary, his murder at Pest (1241) and their flight to Bulgaria | his parents and employers |
| {FIRSTNAME} the Grămătic | healer, steward | Medicine 140, Steward 90 | *grămătic* (scribe; the Romanian word is later, in Tarnovo it was *gramatik*); Slavonic as church language; Kinnamos (12th c.): the Vlachs "are said to be colonists from Italy"; Innocent III's letter of 1199 telling Kaloyan (Ioniţă) that his forefathers came from Rome; the rival tsars after the last Asens were killed (1256-1257): Constantine Tikh in Tarnovo, Rostislav in Vidin, Mitso | the monastery, and the Greek monk who told him of Kinnamos |
| {FIRSTNAME} Cneajna | captain | Riding 120, Leadership 110 | *cneajnă*, a prince's or kenez's daughter; the 1247 Diploma giving the kenezates of Ioan and Farcaş to the Hospitallers, whose presence was short-lived (no document mentions them in Severin after 1251) | the king's man reading the grant, the burned hall and her year in the forest |
| {FIRSTNAME} the Roman | infantry officer | One-handed 140, Tactics 110 | the Latin Empire of Constantinople (1204-1261) and its pay troubles; the Byzantines calling themselves *Romaioi*; Romanian and Italian everyday words (*pâine*, *apă*; Venetian *pan*, *aqua*) | his service and the Venice anecdote; the self-name *rumâni* is attested from the 16th century |
| {FIRSTNAME} of Grădişte | two-handed fighter | Two-handed 150, Athletics 140 | Grădişte, the medieval village on the ruins of Ulpia Traiana Sarmizegetusa (Haţeg); Roman stones reused in the valley (the church of Densuş, built from them, is dated between the late 13th and the 14th century); the Dacian fortresses and circular sanctuaries of the Orăştie mountains, about 40 km north-east (Grădiştea de Munte), known today from excavation | the buried blade (a falx-like sword in game). He does not call himself a Dacian. A Dacian identity is a modern idea, so he only wonders whether the builders were his forefathers |

## Templates cloned from Bulgaria

Generated, retagged `Culture.vlach`, ids with `bulgaria` replaced by `vlach`:

- **200 equipment rosters**: character creation (all stages, parents, "show" outfits),
  coming-of-age and marriage cutscenes, lord / lady / ruler templates, child and teenager
  outfits, child-education outfits, wanderer/companion/gangster templates.
- **28 NPC templates**: 15 notables, 3 headmen, 4 lord templates (for lords generated in game
  and rebellions), 6 child-education templates.
