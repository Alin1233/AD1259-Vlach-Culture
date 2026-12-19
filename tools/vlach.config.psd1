# =============================================================================
#  AD1259 - Vlach Culture : design configuration
# -----------------------------------------------------------------------------
#  Every design decision of the submod lives in this file. The generator
#  (tools/Generate-ModuleData.ps1) combines it with Bulgaria's data from an
#  installed copy of Anno Domini 1259 and writes the vlach_generated_*.xml
#  files into Module/ModuleData. The hand-written files (strings, party
#  templates, XSLT patches) reference the ids defined here.
#
#  Encoding: UTF-8. The generator reads this file as UTF-8 explicitly, so
#  Romanian letters (ă â î ş) are safe. Avoid ș/ț (comma below): none of
#  AD1259's own texts use them, so the game fonts are not known to have them.
# =============================================================================
@{
    # AD1259 version the generated data was taken from (checked by the generator).
    Ad1259Version = 'v1.5.7'

    # Culture that the Vlachs are modelled on. Its templates (notables, lord
    # templates, equipment rosters, character-creation art) are cloned.
    TemplateCulture = 'bulgaria'

    Culture = @{
        Id   = 'vlach'
        Name = '{=ad1259vlach_culture_name}Vlach'

        # Red and gold of the AD1259 Vlach clan banner (banner palette ids 145 / 143).
        Color  = '0xff830808'
        Color2 = '0xfff4ca14'

        # Where a new Vlach character starts on the campaign map (Giurgiu).
        StartX = '747'
        StartY = '1011'

        # Custom Vlach cultural traits registered by AD1259Vlach.VlachCulturalFeats
        # (three positive feats, matching AD1259's balance across all playable cultures).
        Feats = @(
            'vlach_carpathian_guides'    # Carpathian Guides: 50% less forest speed penalty, +15% forest sight range
            'vlach_frontier_horsemen'    # Vlach Light Horse & Pass Guards: 10% cheaper mounted & ranged recruit/upgrade
            'vlach_transhumant_flocks'   # Transhumant Shepherds: +25% livestock production in Vlach-ruled villages
        )

        # Attributes that differ from the template culture. Everything not
        # listed (townsfolk, militia, caravans, villagers, meshes...) is shared
        # with Bulgaria on purpose: AD1259 itself models Bulgaria and the
        # Vlachs as one realm ("2 in 1").
        Attributes = @{
            elite_basic_troop                   = 'NPCCharacter.vlach_noble_youth'
            basic_troop                         = 'NPCCharacter.vlach_levy'
            default_party_template              = 'PartyTemplate.kingdom_hero_party_vlach_template'
            settlement_patrol_template_level_1  = 'PartyTemplate.patrol_party_vlach_template_level_1'
            settlement_patrol_template_level_2  = 'PartyTemplate.patrol_party_vlach_template_level_2'
            settlement_patrol_template_level_3  = 'PartyTemplate.patrol_party_vlach_template_level_3'
            rebels_party_template               = 'PartyTemplate.rebels_vlach_template'
            vassal_reward_party_template        = 'PartyTemplate.vassal_reward_troops_vlach'
            text                                = '{=ad1259vlach_culture_text}Unused in the game.'
            default_battle_equipment_roster     = 'EquipmentRoster.vlach_bat_template_medium'
            default_civilian_equipment_roster   = 'EquipmentRoster.vlach_civ_template_default'
            marriage_bride_equipment_roster     = 'EquipmentRoster.marriage_female_vlach_cutscene_template'
        }

        # The culture banner is the AD1259 Vlach clan banner (read from this clan).
        BannerFromClan = 'clan_bulgaria_3'

        # Names (v1.3.0): the pool keeps the names of later Wallachian and
        # Moldavian rulers (Basarab, Mircea, Mihnea, Laiotă, Iancu) and clans
        # (Dăneşti, Drăculeşti, Muşatini...) for variety, and adds names of
        # 12th-13th century Vlachs in the sources: Gelu (Gesta Hungarorum); Asan,
        # Ioniţă (Kaloyan), Dobromir and Ivanco (the Asen rising and after).
        MaleNames = @(
            'Basarab', 'Litovoi', 'Seneslau', 'Bărbat', 'Farcaş', 'Ioan', 'Gelu', 'Asan',
            'Ioniţă', 'Dobromir', 'Ivanco', 'Mircea', 'Radu', 'Vlad', 'Dan', 'Mihail',
            'Neagu', 'Stanciu', 'Dragoş', 'Bogdan', 'Iuga', 'Costea', 'Ştefan', 'Petru',
            'Roman', 'Alexandru', 'Iancu', 'Mihnea', 'Laiotă', 'Vlaicu', 'Negru', 'Stoica',
            'Oprea', 'Dragomir', 'Stan', 'Dumitru', 'Andrei', 'Toma', 'Lupu', 'Ursu',
            'Coman', 'Balc', 'Drag', 'Tihomir', 'Nan'
        )
        FemaleNames = @(
            'Ana', 'Maria', 'Elena', 'Ioana', 'Despina', 'Stana', 'Rada', 'Neaga',
            'Calea', 'Marina', 'Smaranda', 'Domnica', 'Ilinca', 'Velica', 'Anca', 'Bălaşa',
            'Voica', 'Stanca', 'Caplea', 'Anastasia', 'Irina', 'Teodora', 'Margareta', 'Florica',
            'Dobra', 'Neacşa', 'Floarea', 'Eufrosina', 'Vişa', 'Sora', 'Muşa', 'Zamfira'
        )
        # Names for clans the game creates later: the dynasties of later
        # centuries, "-eşti" patronymics built on the lords of the 1247 Diploma
        # and of 1279 (Bărbat), and names for the people of a land (Haţegani =
        # the people of Haţeg).
        ClanNames = @(
            'Basarab', 'Dăneşti', 'Drăculeşti', 'Muşatini', 'Craioveşti', 'Bogdăneşti',
            'Lupeşti', 'Bărbăteşti', 'Fărcăşeşti', 'Litoveşti', 'Seneslăveşti', 'Ioneşti',
            'Haţegani', 'Argeşeni', 'Amlăşeni', 'Bârseni', 'Jieni', 'Lotreni'
        )
    }

    # -------------------------------------------------------------------------
    # Troop tree (v1.2.0): the Vlachs' own troops, gear and skills.
    #   Level / Group / Skills : the troop itself (skills follow AD1259's scale:
    #                            a level-21 Bulgarian spearman has Polearm 130).
    #   Battle   : 2-3 gear variants; each is slot = item id (items AD1259 uses).
    #   Civilian : one of the CivilianSets below.
    # The generator writes the gear into vlach_generated_troop_equipment.xml as
    # rosters vlach_<troop>_bat / vlach_civ_<set>. AD1259's Bulgarian tree is untouched.
    #
    # Historical basis (see docs/DESIGN.md): lightly armoured mountain fighters,
    # ambushes and archery (Posada 1330: arrows and stones from the heights);
    # the "great host" of peasants and shepherds and the "small host" of boyars
    # and their retinues; Cuman influence on the light horse (Vlach-Cuman
    # alliance under the Asens from 1186), Byzantine and Rus-Halych influence on
    # the nobles' lamellar, mail and helmets. Folk dress: sheepskin vest
    # (cojoc), fur cap (caciula), wrapped shoes (opinci), wolf pelts, the axe.
    # Plaies, viteaz and curtean are attested from the 14th-15th century.
    # -------------------------------------------------------------------------
    Face = 'BodyProperty.fighter_bulgaria'

    CivilianSets = @{
        peasant = @{ Item0 = 'peasant_hatchet_1_t1'; Head = 'northern_fur_cap'; Body = 'long_woolen_tunic'; Cape = 'battania_civil_cape'; Leg = 'wrapped_shoes' }
        soldier = @{ Item0 = 'sturgia_axe_3_t3'; Head = 'northern_fur_cap'; Body = 'fur_trimmed_tunic'; Cape = 'battania_civil_cape'; Leg = 'rough_tied_boots' }
        rider   = @{ Item0 = 'seax'; Head = 'nordic_fur_cap'; Body = 'northern_leather_vest'; Leg = 'turndown_leather_boots' }
        noble   = @{ Item0 = 'sturgia_sword_3_t3'; Head = 'AR_roman_hat_b'; Body = 'nordic_tunic'; Cape = 'TV_vlandia_shoulders_h'; Gloves = 'TV_vlandia_gloves_d'; Leg = 'leather_cavalier_boots' }
    }

    Troops = @(
        # --- Village recruits: the great host -------------------------------
        @{ Id = 'vlach_levy'; Name = 'Vlach Peasant'; Level = 6; Group = 'Infantry'; Basic = $true; Civilian = 'peasant'
           Skills = @{ Athletics = 30; Riding = 15; OneHanded = 20; TwoHanded = 15; Polearm = 25; Bow = 15; Crossbow = 5; Throwing = 25 }
           Upgrades = @('vlach_footman', 'vlach_hunter', 'vlach_rider')
           Battle = @(
               @{ Item0 = 'peasant_pitchfork_1_t1'; Item1 = 'throwing_stone'; Head = 'northern_fur_cap'; Body = 'fur_waistcoat_over_tunic'; Leg = 'wrapped_shoes' }
               @{ Item0 = 'peasant_hatchet_1_t1'; Item1 = 'throwing_stone'; Head = 'upturned_fur_cap'; Body = 'long_woolen_tunic'; Cape = 'battania_civil_cape'; Leg = 'highland_leg_wrappings' }
               @{ Item0 = 'battania_mace_1_t2'; Item1 = 'throwing_stone'; Head = 'fur_hat'; Body = 'fur_skirt_with_tunic'; Leg = 'wrapped_shoes' }
           ) }

        # --- Infantry ----------------------------------------------------------
        @{ Id = 'vlach_footman'; Name = 'Vlach Footman'; Level = 11; Group = 'Infantry'; Civilian = 'soldier'
           Skills = @{ Athletics = 50; Riding = 15; OneHanded = 40; TwoHanded = 20; Polearm = 45; Bow = 20; Crossbow = 10; Throwing = 40 }
           Upgrades = @('vlach_spearman', 'vlach_axeman')
           Battle = @(
               @{ Item0 = 'eastern_spear_1_t2'; Item1 = 'AR_shield_infantry_zs'; Item2 = 'peasant_hatchet_1_t1'; Item3 = 'throwing_stone'; Head = 'northern_fur_cap'; Body = 'padded_leather_shirt'; Leg = 'wrapped_shoes' }
               @{ Item0 = 'western_spear_1_t2'; Item1 = 'AR_shield_infantry_zs'; Item2 = 'battania_axe_1_t2'; Item3 = 'throwing_stone'; Head = 'leather_cap'; Body = 'fur_waistcoat_over_tunic'; Gloves = 'leather_gloves'; Leg = 'highland_leg_wrappings' }
               @{ Item0 = 'imperial_spear_t2'; Item1 = 'northern_round_shield'; Item2 = 'small_spurred_axe_t2'; Item3 = 'throwing_stone'; Head = 'upturned_fur_cap'; Body = 'crude_leather_armor'; Leg = 'strapped_shoes' }
           ) }
        @{ Id = 'vlach_spearman'; Name = 'Vlach Spearman'; Level = 16; Group = 'Infantry'; Civilian = 'soldier'
           Skills = @{ Athletics = 80; Riding = 25; OneHanded = 60; TwoHanded = 30; Polearm = 85; Bow = 30; Crossbow = 10; Throwing = 70 }
           Upgrades = @('vlach_veteran_spearman')
           Battle = @(
               @{ Item0 = 'eastern_spear_2_t3'; Item1 = 'northern_round_shield'; Item2 = 'eastern_javelin_2_t3'; Item3 = 'battania_axe_1_t2'; Head = 'vlandia_bandit_cape_b'; Body = 'sleeveless_padded_short_coat'; Gloves = 'leather_gloves'; Leg = 'rough_tied_boots' }
               @{ Item0 = 'western_spear_2_t2'; Item1 = 'northern_round_shield'; Item2 = 'eastern_javelin_2_t3'; Item3 = 'khuzait_mace_1_t2'; Head = 'roughhide_cap'; Body = 'leather_coat'; Cape = 'TV_wolf_pelt_d'; Leg = 'sturgia_boots_c' }
               @{ Item0 = 'eastern_spear_2_t3'; Item1 = 'AR_shield_infantry_zs'; Item2 = 'eastern_javelin_2_t3'; Item3 = 'small_spurred_axe_t2'; Head = 'leather_studdedhelm_over_thinhide'; Body = 'padded_leather_shirt'; Cape = 'battania_civil_cape'; Leg = 'wrapped_shoes' }
           ) }
        @{ Id = 'vlach_veteran_spearman'; Name = 'Vlach Veteran Spearman'; Level = 21; Group = 'Infantry'; Civilian = 'soldier'
           Skills = @{ Athletics = 115; Riding = 30; OneHanded = 90; TwoHanded = 40; Polearm = 125; Bow = 40; Crossbow = 15; Throwing = 100 }
           Upgrades = @('vlach_kenez_guard')
           Battle = @(
               @{ Item0 = 'eastern_spear_4_t4'; Item1 = 'northern_round_shield'; Item2 = 'western_javelin_3_t4'; Item3 = 'northern_axe_t3'; Head = 'sloven_helmet'; Body = 'rough_fur_over_chain'; Gloves = 'padded_vambrace'; Leg = 'sturgia_boots_b' }
               @{ Item0 = 'wide_leaf_spear_t4'; Item1 = 'leather_bound_kite_shield'; Item2 = 'western_javelin_3_t4'; Item3 = 'khuzait_mace_2_t4'; Head = 'nasal_helmet'; Body = 'mail_shirt'; Cape = 'TV_wolf_pelt_d'; Gloves = 'leather_gloves'; Leg = 'rough_tied_boots' }
               @{ Item0 = 'eastern_spear_4_t4'; Item1 = 'northern_round_shield'; Item2 = 'western_javelin_3_t4'; Item3 = 'woodland_axe_t3'; Head = 'AR_khuzait_helmet_h'; Body = 'nordic_sloven_over_mail'; Gloves = 'padded_vambrace'; Leg = 'strapped_leather_boots' }
           ) }
        # The armed men of a kenez (cneaz), the local Vlach leader.
        @{ Id = 'vlach_kenez_guard'; Name = 'Vlach Kenez Guard'; Level = 26; Group = 'Infantry'; Civilian = 'soldier'
           Skills = @{ Athletics = 150; Riding = 40; OneHanded = 150; TwoHanded = 50; Polearm = 170; Bow = 50; Crossbow = 20; Throwing = 120 }
           Battle = @(
               @{ Item0 = 'eastern_spear_5_t5'; Item1 = 'stronger_reinforced_kite_shield'; Item2 = 'western_javelin_3_t4'; Item3 = 'empire_mace_2_t4'; Head = 'osp_ukraina'; Body = 'xiii_maa_hauberk01'; Cape = 'padded_leather_shoulders'; Gloves = 'mail_mitten'; Leg = 'strapped_mail_chausses' }
               @{ Item0 = 'eastern_spear_5_t5'; Item1 = 'reinforced_kite_shield'; Item2 = 'western_javelin_3_t4'; Item3 = 'khuzait_mace_2_t4'; Head = 'osp_kamenetz_podolsky'; Body = 'banded_leather_over_mail'; Gloves = 'mail_mitten'; Leg = 'mail_cavalier_boots' }
               @{ Item0 = 'wide_leaf_spear_t4'; Item1 = 'fortified_kite_shield'; Item2 = 'western_javelin_3_t4'; Item3 = 'sturgia_axe_3_t3'; Head = 'Rus_helm_regular'; Body = 'vlandia_chainmail'; Cape = 'TV_wolf_pelt_d'; Gloves = 'TV_vlandia_gloves_g'; Leg = 'xiii_mail_chausses02' }
           ) }
        # Axemen: the broad axe (barda) and the shepherd's axe.
        @{ Id = 'vlach_axeman'; Name = 'Vlach Axeman'; Level = 16; Group = 'Infantry'; Civilian = 'soldier'
           Skills = @{ Athletics = 90; Riding = 25; OneHanded = 75; TwoHanded = 85; Polearm = 30; Bow = 30; Crossbow = 10; Throwing = 55 }
           Upgrades = @('vlach_veteran_axeman')
           Battle = @(
               @{ Item0 = 'sturgia_2haxe_1_t4'; Item1 = 'battania_axe_1_t2'; Item2 = 'throwing_stone'; Head = 'northern_fur_cap'; Body = 'leather_coat'; Cape = 'TV_wolf_pelt_d'; Leg = 'wrapped_shoes' }
               @{ Item0 = 'ad1259_2hd_axe'; Item1 = 'small_spurred_axe_t2'; Item2 = 'throwing_stone'; Head = 'vlandia_bandit_cape_b'; Body = 'rough_fur_armor'; Gloves = 'leather_gloves'; Leg = 'rough_tied_boots' }
           ) }
        @{ Id = 'vlach_veteran_axeman'; Name = 'Vlach Veteran Axeman'; Level = 21; Group = 'Infantry'; Civilian = 'soldier'
           Skills = @{ Athletics = 125; Riding = 30; OneHanded = 110; TwoHanded = 125; Polearm = 40; Bow = 40; Crossbow = 15; Throwing = 80 }
           Battle = @(
               @{ Item0 = 'ad1259_2hd_axe'; Item1 = 'sturgia_axe_3_t3'; Item2 = 'northern_round_shield'; Head = 'nasal_helmet'; Body = 'rough_fur_over_chain'; Gloves = 'padded_vambrace'; Leg = 'sturgia_boots_b' }
               @{ Item0 = 'sturgia_2haxe_2_t5'; Item1 = 'battania_axe_1_t2'; Item2 = 'northern_round_shield'; Head = 'sloven_helmet'; Body = 'mail_shirt'; Cape = 'battania_civil_cape'; Gloves = 'leather_gloves'; Leg = 'strapped_leather_boots' }
           ) }

        # --- Archers: hunters and the guards of the mountain passes ------------
        @{ Id = 'vlach_hunter'; Name = 'Vlach Hunter'; Level = 11; Group = 'Ranged'; Civilian = 'peasant'
           Skills = @{ Athletics = 55; Riding = 15; OneHanded = 35; TwoHanded = 15; Polearm = 20; Bow = 50; Crossbow = 5; Throwing = 30 }
           Upgrades = @('vlach_archer')
           Battle = @(
               @{ Item0 = 'hunting_bow'; Item1 = 'default_arrows'; Item2 = 'peasant_hatchet_1_t1'; Head = 'northern_fur_cap'; Body = 'fur_waistcoat_over_tunic'; Cape = 'hood'; Leg = 'wrapped_shoes' }
               @{ Item0 = 'hunting_bow'; Item1 = 'default_arrows'; Item2 = 'seax'; Head = 'upturned_fur_cap'; Body = 'long_woolen_tunic'; Cape = 'TV_wolf_pelt_d'; Leg = 'highland_leg_wrappings' }
           ) }
        @{ Id = 'vlach_archer'; Name = 'Vlach Archer'; Level = 16; Group = 'Ranged'; Civilian = 'soldier'
           Skills = @{ Athletics = 85; Riding = 25; OneHanded = 60; TwoHanded = 25; Polearm = 30; Bow = 90; Crossbow = 10; Throwing = 40 }
           Upgrades = @('vlach_plaies')
           Battle = @(
               @{ Item0 = 'mountain_hunting_bow'; Item1 = 'default_arrows'; Item2 = 'default_arrows'; Item3 = 'battania_axe_1_t2'; Head = 'leather_cap'; Body = 'leather_tunic'; Cape = 'hood'; Gloves = 'leather_gloves'; Leg = 'rough_tied_boots' }
               @{ Item0 = 'mountain_hunting_bow'; Item1 = 'barbed_arrows'; Item2 = 'default_arrows'; Item3 = 'small_spurred_axe_t2'; Head = 'roughhide_cap'; Body = 'northern_leather_vest'; Cape = 'battania_civil_cape'; Leg = 'wrapped_shoes' }
           ) }
        @{ Id = 'vlach_plaies'; Name = 'Vlach Plăieş'; Level = 21; Group = 'Ranged'; Civilian = 'soldier'
           Skills = @{ Athletics = 120; Riding = 30; OneHanded = 90; TwoHanded = 35; Polearm = 40; Bow = 130; Crossbow = 15; Throwing = 50 }
           Upgrades = @('vlach_veteran_plaies')
           Battle = @(
               @{ Item0 = 'composite_bow'; Item1 = 'barbed_arrows'; Item2 = 'barbed_arrows'; Item3 = 'sturgia_axe_3_t3'; Head = 'osp_leatherhelmet_eastern'; Body = 'studded_leather_coat'; Cape = 'TV_wolf_pelt_d'; Gloves = 'strapped_leather_bracers'; Leg = 'sturgia_boots_b' }
               @{ Item0 = 'composite_bow'; Item1 = 'barbed_arrows'; Item2 = 'barbed_arrows'; Item3 = 'khuzait_mace_1_t2'; Head = 'battania_skull_cap'; Body = 'nordic_sloven_leather'; Cape = 'hood'; Gloves = 'leather_gloves'; Leg = 'strapped_leather_boots' }
           ) }
        @{ Id = 'vlach_veteran_plaies'; Name = 'Vlach Veteran Plăieş'; Level = 26; Group = 'Ranged'; Civilian = 'soldier'
           Skills = @{ Athletics = 150; Riding = 40; OneHanded = 120; TwoHanded = 45; Polearm = 50; Bow = 175; Crossbow = 20; Throwing = 60 }
           Battle = @(
               @{ Item0 = 'steppe_heavy_bow'; Item1 = 'bodkin_arrows_b'; Item2 = 'barbed_arrows'; Item3 = 'northern_axe_t3'; Head = 'nasal_helmet'; Body = 'ao_durkhan_leather_lamellar'; Cape = 'TV_wolf_pelt_d'; Gloves = 'studded_leather_vambraces'; Leg = 'steppe_leather_boots' }
               @{ Item0 = 'steppe_heavy_bow'; Item1 = 'bodkin_arrows_b'; Item2 = 'bodkin_arrows_c'; Item3 = 'khuzait_mace_2_t4'; Head = 'AR_khuzait_helmet_h'; Body = 'nordic_sloven'; Cape = 'battania_civil_cape'; Gloves = 'woven_leather_bracers'; Leg = 'sturgia_boots_b' }
           ) }

        # --- Light cavalry (Cuman-influenced) ---------------------------------
        @{ Id = 'vlach_rider'; Name = 'Vlach Rider'; Level = 11; Group = 'HorseArcher'; Civilian = 'rider'
           Skills = @{ Athletics = 40; Riding = 70; OneHanded = 40; TwoHanded = 15; Polearm = 35; Bow = 50; Crossbow = 5; Throwing = 30 }
           Upgrades = @('vlach_horse_archer')
           Battle = @(
               @{ Item0 = 'nomad_bow'; Item1 = 'steppe_arrows'; Item2 = 'khuzait_sword_1_t2'; Item3 = 'western_spear_2_t2'; Head = 'fur_hat'; Body = 'fur_trimmed_tunic'; Leg = 'steppe_leather_boots'; Horse = 'khuzait_horse'; HorseHarness = 'steppe_fur_harness' }
               @{ Item0 = 'nomad_bow'; Item1 = 'steppe_arrows'; Item2 = 'simple_sabre_sword_t2'; Head = 'upturned_fur_cap'; Body = 'fur_waistcoat_over_tunic'; Leg = 'eastern_leather_boots'; Horse = 'sturgia_horse'; HorseHarness = 'steppe_harness' }
           ) }
        @{ Id = 'vlach_horse_archer'; Name = 'Vlach Horse Archer'; Level = 16; Group = 'HorseArcher'; Civilian = 'rider'
           Skills = @{ Athletics = 60; Riding = 110; OneHanded = 70; TwoHanded = 25; Polearm = 40; Bow = 90; Crossbow = 10; Throwing = 35 }
           Upgrades = @('vlach_veteran_horse_archer')
           Battle = @(
               @{ Item0 = 'steppe_bow'; Item1 = 'steppe_arrows'; Item2 = 'steppe_arrows'; Item3 = 'khuzait_sword_2_t3'; Head = 'AR_khuzait_helmet_d2'; Body = 'steppe_armor'; Gloves = 'steppe_leather_vambraces'; Leg = 'khuzait_curved_boots'; Horse = 'khuzait_horse'; HorseHarness = 'steppe_harness' }
               @{ Item0 = 'steppe_bow'; Item1 = 'steppe_arrows'; Item2 = 'tribal_steppe_shield'; Item3 = 'khuzait_sword_1_t2'; Head = 'AR_khuzait_helmet_e'; Body = 'khuzait_civil_coat_b'; Gloves = 'leather_gloves'; Leg = 'steppe_leather_boots'; Horse = 'sturgia_horse'; HorseHarness = 'steppe_fur_harness' }
           ) }
        @{ Id = 'vlach_veteran_horse_archer'; Name = 'Vlach Veteran Horse Archer'; Level = 21; Group = 'HorseArcher'; Civilian = 'rider'
           Skills = @{ Athletics = 80; Riding = 150; OneHanded = 100; TwoHanded = 35; Polearm = 45; Bow = 130; Crossbow = 15; Throwing = 40 }
           Battle = @(
               @{ Item0 = 'composite_steppe_bow'; Item1 = 'heavy_steppe_arrows'; Item2 = 'steppe_arrows'; Item3 = 'khuzait_mace_2_t4'; Head = 'nomad_helmet'; Body = 'ao_durkhan_leather_lamellar'; Gloves = 'steppe_leather_vambraces'; Leg = 'khuzait_curved_boots'; Horse = 't2_khuzait_horse'; HorseHarness = 'light_harness' }
               @{ Item0 = 'composite_steppe_bow'; Item1 = 'steppe_arrows'; Item2 = 'decorated_steppe_shield'; Item3 = 'khuzait_sword_3_t3'; Head = 'plumed_nomad_helmet'; Body = 'ao_durkhan_lamellar'; Gloves = 'eastern_plated_leather_vambraces'; Leg = 'eastern_leather_boots'; Horse = 'sturgia_horse'; HorseHarness = 'light_harness' }
           ) }

        # --- Noble recruits: the small host of boyars and their retinues --------
        @{ Id = 'vlach_noble_youth'; Name = 'Vlach Boyar Son'; Level = 16; Group = 'Cavalry'; Basic = $true; Civilian = 'noble'
           Skills = @{ Athletics = 55; Riding = 90; OneHanded = 85; TwoHanded = 30; Polearm = 90; Bow = 30; Crossbow = 10; Throwing = 30 }
           Upgrades = @('vlach_viteaz')
           Battle = @(
               @{ Item0 = 'eastern_spear_2_t3'; Item1 = 'old_horsemans_kite_shield'; Item2 = 'sturgia_sword_2_t3'; Head = 'nasal_helmet'; Body = 'imperial_padded_cloth'; Cape = 'padded_leather_shoulders'; Gloves = 'leather_gloves'; Leg = 'eastern_leather_boots'; Horse = 't2_empire_horse'; HorseHarness = 'northern_noble_harness' }
               @{ Item0 = 'eastern_spear_2_t3'; Item1 = 'bound_horsemans_kite_shield'; Item2 = 'khuzait_sword_2_t3'; Head = 'AR_sturgia_helmet_base_b'; Body = 'nordic_sloven'; Gloves = 'leather_gloves'; Leg = 'leather_cavalier_boots'; Horse = 'sturgia_horse'; HorseHarness = 'northern_noble_harness' }
           ) }
        @{ Id = 'vlach_viteaz'; Name = 'Vlach Viteaz'; Level = 21; Group = 'Cavalry'; Civilian = 'noble'
           Skills = @{ Athletics = 75; Riding = 130; OneHanded = 115; TwoHanded = 40; Polearm = 135; Bow = 40; Crossbow = 15; Throwing = 40 }
           Upgrades = @('vlach_curtean', 'vlach_dismounted_viteaz')
           Battle = @(
               @{ Item0 = 'khuzait_lance_1_t3'; Item1 = 'heavy_horsemans_kite_shield'; Item2 = 'khuzait_sword_3_t3'; Head = 'osp_ukraina'; Body = 'mail_shirt'; Cape = 'lamellar_shoulders'; Gloves = 'mail_mitten_e'; Leg = 'mail_cavalier_boots'; Horse = 't2_empire_horse'; HorseHarness = 'northern_light_harness' }
               @{ Item0 = 'empire_lance_1_t3'; Item1 = 'northern_horsemans_shield'; Item2 = 'khuzait_sword_4_t4'; Head = 'Rus_helm_regular'; Body = 'nordic_sloven_over_mail'; Cape = 'scale_shoulder_armor'; Gloves = 'mail_mitten_e'; Leg = 'mail_cavalier_boots'; Horse = 'sturgia_horse'; HorseHarness = 'northern_light_harness' }
           ) }
        @{ Id = 'vlach_curtean'; Name = 'Vlach Curtean'; Level = 26; Group = 'Cavalry'; Civilian = 'noble'
           Skills = @{ Athletics = 100; Riding = 175; OneHanded = 155; TwoHanded = 50; Polearm = 185; Bow = 50; Crossbow = 20; Throwing = 50 }
           Upgrades = @('vlach_boyar')
           Battle = @(
               @{ Item0 = 'khuzait_lance_2_t4'; Item1 = 'stronger_reinforced_kite_shield'; Item2 = 'ad1259_1hd_mace'; Item3 = 'khuzait_sword_4_t4'; Head = 'osp_kamenetz_podolsky'; Body = 'banded_leather_over_mail'; Cape = 'TV_khuzait_shoulder_e'; Gloves = 'mail_mitten'; Leg = 'strapped_mail_chausses'; Horse = 't3_empire_horse'; HorseHarness = 'steppe_half_barding' }
               @{ Item0 = 'khuzait_lance_2_t4'; Item1 = 'heavy_horsemans_kite_shield'; Item2 = 'empire_mace_2_t4'; Item3 = 'ridged_sabre_sword_t4'; Head = 'osp_tagancha'; Body = 'AR_vlandia_armor_e'; Cape = 'lamellar_shoulders'; Gloves = 'mail_mitten'; Leg = 'xiii_mail_chausses01'; Horse = 't3_empire_horse'; HorseHarness = 'halfchain_barding' }
           ) }
        @{ Id = 'vlach_boyar'; Name = 'Vlach Boyar'; Level = 31; Group = 'Cavalry'; Civilian = 'noble'
           Skills = @{ Athletics = 130; Riding = 240; OneHanded = 220; TwoHanded = 60; Polearm = 255; Bow = 60; Crossbow = 25; Throwing = 60 }
           Battle = @(
               @{ Item0 = 'khuzait_lance_3_t5'; Item1 = 'stronger_reinforced_kite_shield'; Item2 = 'sturgia_noble_sword_1_t5'; Item3 = 'vlandia_mace_3_t5'; Head = 'Rus_helm_noble_icon'; Body = 'byz_noble_armor1'; Cape = 'eastern_heavy_lamellar_shoulders'; Gloves = 'AR_empire_gloves_b'; Leg = 'eastern_splint_boots'; Horse = 'charger'; HorseHarness = 'steppe_half_barding' }
               @{ Item0 = 'khuzait_lance_3_t5'; Item1 = 'heavy_horsemans_kite_shield'; Item2 = 'ridged_sabre_sword_t4'; Item3 = 'ad1259_1hd_mace'; Head = 'osp_bukvitza'; Body = 'ao_imperial_southern_scale_armor_over_mail'; Cape = 'TV_khuzait_shoulder_g'; Gloves = 'hmj_plated_mail_mittens'; Leg = 'eastern_splint_boots'; Horse = 't3_empire_horse'; HorseHarness = 'AR_horse_armor_y3' }
           ) }
        @{ Id = 'vlach_dismounted_viteaz'; Name = 'Vlach Dismounted Viteaz'; Level = 26; Group = 'Infantry'; Civilian = 'noble'
           Skills = @{ Athletics = 150; Riding = 100; OneHanded = 160; TwoHanded = 60; Polearm = 170; Bow = 40; Crossbow = 20; Throwing = 80 }
           Battle = @(
               @{ Item0 = 'eastern_spear_4_t4'; Item1 = 'stronger_reinforced_kite_shield'; Item2 = 'ad1259_1hd_mace'; Item3 = 'western_javelin_3_t4'; Head = 'osp_ukraina'; Body = 'banded_leather_over_mail'; Cape = 'lamellar_shoulders'; Gloves = 'mail_mitten'; Leg = 'strapped_mail_chausses' }
               @{ Item0 = 'wide_leaf_spear_t4'; Item1 = 'fortified_kite_shield'; Item2 = 'empire_mace_2_t4'; Item3 = 'western_javelin_3_t4'; Head = 'Rus_helm_regular2'; Body = 'AR_vlandia_armor_e'; Cape = 'scale_shoulder_armor'; Gloves = 'mail_mitten'; Leg = 'mail_cavalier_boots' }
           ) }
    )

    # -------------------------------------------------------------------------
    # Templates cloned from the template culture (id 'bulgaria' -> 'vlach').
    # -------------------------------------------------------------------------
    # NPC templates that the culture references (notables, headmen, lord
    # templates) and the child-education templates the game finds by culture id.
    CharacterSources = @(
        'spspecialcharacters\spspecialcharacters_bulgaria.xml'
        'education_character_templates\education_character_templates_bulgaria.xml'
    )
    # Only these NPC templates are cloned (regex on the id). Wanderers are not
    # cloned: they need hand-written backstories.
    CharacterIdPattern = '^(spc_notable_bulgaria_|spc_bulgaria_headman_|bulgaria_autogenerated_lord|child_education_templates_)'

    # Equipment rosters the game finds by culture id or by culture tag
    # (character creation, lords, ladies, rulers, children, education...).
    EquipmentSources = @(
        'sandbox_core_equipment_sets\sandboxcore_equipment_sets_bulgaria.xml'
        'sandbox_equipment_sets\sandbox_equipment_sets_bulgaria.xml'
        'education_equipment_templates\education_equipment_templates_bulgaria.xml'
    )
    # Rosters that are only referenced by explicit id from Bulgarian NPCs are
    # not needed (the cloned notables keep pointing at the Bulgarian ones).
    EquipmentIdExcludePattern = '^(spc_notab|npc_[a-z_]+_equipment_bulgaria$)'

    # -------------------------------------------------------------------------
    # Map changes (applied by the hand-written XSLT patches; listed here for
    # the test suite, which checks the patches against this list).
    # -------------------------------------------------------------------------
    VlachClan  = 'clan_bulgaria_3'
    VlachLords = @('lord_bulgaria_3a', 'lord_bulgaria_3b', 'lord_bulgaria_3c', 'lord_bulgaria_3d',
                   'lord_bulgaria_3e', 'lord_bulgaria_3f', 'lord_bulgaria_3g', 'lord_bulgaria_3h')
    RenamedLords = @{
        lord_bulgaria_3c = 'Ioan, Kenez of South Oltenia'   # was "Johannes" (Latin form in the 1247 Diploma)
        lord_bulgaria_3f = 'Eufrosina'                      # was "Eufrosynia"
        lord_bulgaria_3g = 'Bărbat, Brother of Litovoi'     # was a second "Voivod of North Oltenia"
    }

    # The eight nobles wear the Vlach noble rosters (vlach_lords.xslt).
    FemaleLords = @('lord_bulgaria_3b', 'lord_bulgaria_3f', 'lord_bulgaria_3h')

    # -------------------------------------------------------------------------
    # The four Vlach polities of the 1247 Diploma of the Knights Hospitaller
    # (v1.3.0). AD1259 puts all eight Vlach nobles in one clan; the Diploma
    # names four separate lords: the voivodes Seneslau (east of the Olt) and
    # Litovoi ("terra Lytua", north Oltenia; Haţeg, named beside it, keeps its
    # revenues for the king) and the kenezes Ioan and Farcaş. Bărbat is the
    # brother of a Litovoi who fell fighting Hungary around 1277-1280 (perhaps
    # not the same man as in 1247). All four clans stay vassals of
    # Bulgaria, as before; no settlement changes hands.
    #   Banner  : the AD1259 Vlach banner, recoloured (palette id replaces 145).
    #   Members : heroes moved into the clan by vlach_heroes.xslt.
    # clan_bulgaria_3 itself is kept (renamed) so AD1259's references stay valid.
    # -------------------------------------------------------------------------
    Clans = @(
        @{ Id = 'clan_bulgaria_3'; Name = 'Seneslau'; Members = @('lord_bulgaria_3a', 'lord_bulgaria_3b'); Home = 'town_giurgiu' }
        @{ Id = 'vlach_clan_litovoi'; Name = 'Litovoi'; Tier = 3; Owner = 'lord_bulgaria_3e'; BannerColor = '141'; Home = 'town_pitesti'
           Members = @('lord_bulgaria_3e', 'lord_bulgaria_3f', 'lord_bulgaria_3g', 'lord_bulgaria_3h') }
        @{ Id = 'vlach_clan_ioan'; Name = 'Ioan'; Tier = 2; Owner = 'lord_bulgaria_3c'; BannerColor = '129'; Home = 'town_pitesti'
           Members = @('lord_bulgaria_3c') }
        @{ Id = 'vlach_clan_farcas'; Name = 'Farcaş'; Tier = 2; Owner = 'lord_bulgaria_3d'; BannerColor = '124'; Home = 'town_pitesti'
           Members = @('lord_bulgaria_3d') }
    )

    # Wives and children for the kenezes Ioan and Farcaş (v1.3.0), so that their
    # one-man clans have heirs and keep growing in game (married lords have
    # children). The 1247 Diploma names only the kenezes: these are invented.
    #   Face: AD1259 face keys with a few facial-feature bytes changed (AD1259
    #         itself reuses keys, e.g. all three Vlach ladies share one).
    #   Gear: the Vlach noble rosters. Heroes go into vlach_generated_heroes.xml;
    #         the kenezes' own hero entries get the spouse in vlach_heroes.xslt.
    NewNobles = @(
        @{ Id = 'vlach_lord_ioan_wife'; Name = 'Velica'; Female = $true; Age = 26; Voice = 'softspoken'; Skills = 'spc_healer_scholar_skills'
           Clan = 'vlach_clan_ioan'; Spouse = 'lord_bulgaria_3c'; Traits = @{ Mercy = 1; Generosity = 1 }
           Face = '000500000000100FA9B3315A688A88BBA32E8662B7A0967774414A498C8336860089760308A7B7A500000000000000000000000000000000000000004B0C2003' }
        @{ Id = 'vlach_lord_ioan_son'; Name = 'Stan'; Female = $false; Age = 6; Voice = 'curt'; Skills = 'spc_quartermaster_skills'
           Clan = 'vlach_clan_ioan'; Father = 'lord_bulgaria_3c'; Mother = 'vlach_lord_ioan_wife'; Traits = @{}
           Face = '00000000000010019E7A4B54B33EECBAA35E863895A0967774414A498C8336860077760307A7B7A500000000000000000000000000000000000000003CFC2003' }
        @{ Id = 'vlach_lord_farcas_wife'; Name = 'Neaga'; Female = $true; Age = 20; Voice = 'earnest'; Skills = 'spc_tactician_skills'
           Clan = 'vlach_clan_farcas'; Spouse = 'lord_bulgaria_3d'; Traits = @{ Honor = 1; Calculating = 1 }
           Face = '000500000000100F797E595A944A887BA35EBE6295A0707774414A498C8336860089760308A7B7A500000000000000000000000000000000000000004B0C2003' }
        @{ Id = 'vlach_lord_farcas_daughter'; Name = 'Rada'; Female = $true; Age = 2; Voice = 'earnest'; Skills = 'spc_tactician_skills'
           Clan = 'vlach_clan_farcas'; Father = 'lord_bulgaria_3d'; Mother = 'vlach_lord_farcas_wife'; Traits = @{}
           Face = '000000000000100179AD4B84913EB6BACB5E866295D0967774414A498C8336860077760307A7B7A500000000000000000000000000000000000000003CFC2003' }
    )

    # Village productions that did not exist there (vlach_settlements.xslt).
    VillageTypes = @{
        town_giurgiu_colentina  = 'fisherman'   # was olive_trees; the Colentina is a marshy river with ponds on the plain
        town_mauricastro_orhei  = 'vineyard'    # was silk_plant; the Codri hills are old wine country
    }

    # -------------------------------------------------------------------------
    # Noble gear (v1.3.0). AD1259 dresses the Vlach (and Bulgarian) nobles as
    # Western crusaders: great helms, surcoats, heater shields; the cloned
    # culture templates even hold kilts and tartan dresses. Vlach boyars of the
    # 13th century probably fought as eastern heavy cavalry, as in Bulgaria and
    # Rus: mail and lamellar, Rus and Byzantine helmets, kite shields, lance,
    # sabre or sword, mace (no direct evidence survives). At court: Byzantine-
    # style long robes (compare the Boyana portraits of 1259), fur caps, cloaks;
    # noblewomen in long dresses with a veil or head scarf.
    # -------------------------------------------------------------------------
    NobleSets = @{
        lord_battle = @(
            @{ Item0 = 'khuzait_lance_3_t5'; Item1 = 'stronger_reinforced_kite_shield'; Item2 = 'sturgia_noble_sword_1_t5'; Item3 = 'vlandia_mace_3_t5'; Head = 'Rus_helm_noble_icon'; Cape = 'eastern_heavy_lamellar_shoulders'; Body = 'byz_noble_armor1'; Gloves = 'AR_empire_gloves_b'; Leg = 'eastern_splint_boots'; Horse = 'charger'; HorseHarness = 'steppe_half_barding' }
            @{ Item0 = 'khuzait_lance_3_t5'; Item1 = 'heavy_horsemans_kite_shield'; Item2 = 'ridged_sabre_sword_t4'; Item3 = 'ad1259_1hd_mace'; Head = 'osp_bukvitza'; Cape = 'hmj_battanian_shoulders_a'; Body = 'ao_imperial_southern_scale_armor_over_mail'; Gloves = 'hmj_plated_mail_mittens'; Leg = 'hmj_eastern_leather_boots'; Horse = 'noble_horse_imperial'; HorseHarness = 'AR_horse_armor_y3' }
            @{ Item0 = 'empire_lance_2_t4'; Item1 = 'fortified_kite_shield'; Item2 = 'khuzait_noble_sword_1_t5'; Item3 = 'empire_mace_5_t5'; Head = 'byz_noblekettle_1'; Cape = 'AR_fur_cape_a'; Body = 'byz_lam_1'; Gloves = 'mail_mitten'; Leg = 'eastern_splint_boots'; Horse = 't3_empire_horse'; HorseHarness = 'steppe_half_barding' }
        )
        lord_civilian = @(
            @{ Item0 = 'sturgia_noble_sword_1_t5'; Head = 'AR_roman_hat_b2'; Cape = 'AR_fur_cape_a'; Body = 'decorated_short_tunic'; Leg = 'leather_cavalier_boots' }
            @{ Item0 = 'khuzait_noble_sword_1_t5'; Head = 'AR_roman_hat_b'; Body = 'khuzait_civil_coat_b'; Leg = 'fine_town_boots' }
            @{ Item0 = 'ridged_sabre_sword_t4'; Head = 'nordic_fur_cap'; Body = 'AR_empire_armor_t'; Leg = 'fine_town_boots' }
        )
        lady_civilian = @(
            @{ Head = 'headscarf_c'; Body = 'AR_noble_dress_a'; Leg = 'fine_town_boots' }
            @{ Head = 'womens_headwrap_b'; Body = 'empire_dress'; Leg = 'ladys_shoe' }
            @{ Head = 'headscarf'; Cape = 'AR_fur_cape_e'; Body = 'AR_noble_dress_a2'; Leg = 'fine_town_boots' }
        )
        ruler_battle = @(
            @{ Item0 = 'khuzait_lance_3_t5'; Item1 = 'stronger_reinforced_kite_shield'; Item2 = 'AR_empire_royal_sword_1_t6'; Item3 = 'vlandia_mace_3_t5'; Head = 'Rus_helm_noble_icon'; Cape = 'eastern_heavy_lamellar_shoulders'; Body = 'byz_noble_armor1'; Gloves = 'hmj_plated_mail_mittens'; Leg = 'eastern_splint_boots'; Horse = 'charger'; HorseHarness = 'AR_horse_armor_y3' }
        )
        ruler_civilian = @(
            @{ Item0 = 'AR_empire_royal_sword_1_t6'; Head = 'AR_roman_hat_a'; Cape = 'AR_fur_cape_a'; Body = 'AR_empire_armor_t'; Leg = 'fine_town_boots' }
        )
        ruler_lady_civilian = @(
            @{ Head = 'tiara_x'; Cape = 'AR_fur_cape_e'; Body = 'AR_noble_dress_a'; Leg = 'fine_town_boots' }
        )
    }
    # Rosters of our own for the eight named nobles (set kind = civilian or not).
    NobleRosters = @(
        @{ Id = 'vlach_lord_combat';    Sets = 'lord_battle' }
        @{ Id = 'vlach_lord_noncombat'; Sets = 'lord_civilian'; Civilian = $true }
        @{ Id = 'vlach_noble_lady';     Sets = 'lady_civilian'; Civilian = $true }
    )
    # Cloned culture templates (lords and children created during the game,
    # a Vlach kingdom's ruler) whose gear is replaced; their flags are kept.
    RosterOverrides = @{
        vlach_bat_template_heavy         = 'lord_battle'
        vlach_bat_template_medium        = 'lord_battle'
        vlach_bat_template_flamboyant    = 'lord_battle'
        vlach_bat_template_stoic         = 'lord_battle'
        vlach_bat_template_southfrontier = 'lord_battle'
        vlach_bat_template_northfrontier = 'lord_battle'
        vlach_bat_template_lady          = 'lord_battle'
        vlach_civ_template_default       = 'lord_civilian'
        vlach_civ_template_stoic         = 'lord_civilian'
        vlach_civ_template_flamboyant    = 'lord_civilian'
        vlach_civ_template_heavy         = 'lord_civilian'
        vlach_civ_template_southfrontier = 'lord_civilian'
        vlach_civ_template_northfrontier = 'lord_civilian'
        vlach_civ_template_lady_normal   = 'lady_civilian'
        vlach_noncom_template_default    = 'lady_civilian'
        vlach_noncom_template_flamboyant = 'lady_civilian'
        vlach_noncom_template_stoic      = 'lady_civilian'
        vlach_noncom_template_southfrontier = 'lady_civilian'
        vlach_noncom_template_northfrontier = 'lady_civilian'
        vlach_king_template_bat_m        = 'ruler_battle'
        vlach_king_template_bat_f        = 'ruler_battle'
        vlach_king_template_civ_m        = 'ruler_civilian'
        vlach_king_template_civ_f        = 'ruler_lady_civilian'
    }

    # -------------------------------------------------------------------------
    # Companions (v1.3.0): six Vlach wanderers. They appear in taverns of
    # Vlach towns. Backstories are in Module/ModuleData/vlach_wanderer_strings.xml
    # (string ids <part>.<Id>). Name: {FIRSTNAME} is drawn from the culture's
    # name lists. Skills become a SkillSet <Id>_skills.
    # -------------------------------------------------------------------------
    Wanderers = @(
        # Carpathian shepherd archer: transhumance between the mountains and the Danube.
        @{ Id = 'spc_wanderer_vlach_0'; Name = '{FIRSTNAME} the Shepherd'; Female = $false; Age = 34; Voice = 'curt'; Face = 'BodyProperty.villager_bulgaria'; Group = 'Ranged'
           Traits = @{ Mercy = 1; Calculating = 1 }
           Skills = @{ Athletics = 110; Riding = 30; OneHanded = 60; TwoHanded = 40; Polearm = 40; Bow = 150; Throwing = 60; Scouting = 130; Medicine = 40 }
           Battle = @{ Item0 = 'mountain_hunting_bow'; Item1 = 'barbed_arrows'; Item2 = 'barbed_arrows'; Item3 = 'sturgia_axe_3_t3'; Head = 'northern_fur_cap'; Cape = 'TV_wolf_pelt_d'; Body = 'fur_trimmed_tunic'; Leg = 'wrapped_shoes' }
           Civilian = @{ Item0 = 'peasant_hatchet_1_t1'; Head = 'northern_fur_cap'; Cape = 'battania_civil_cape'; Body = 'long_woolen_tunic'; Leg = 'wrapped_shoes' } }
        # Cuman-Vlach rider: the steppe beyond the Milcov, the Cuman bishopric, 1241.
        @{ Id = 'spc_wanderer_vlach_1'; Name = '{FIRSTNAME} Coman'; Female = $false; Age = 27; Voice = 'ironic'; Face = 'BodyProperty.fighter_bulgaria'; Group = 'HorseArcher'
           Traits = @{ Valor = 1; Honor = -1 }
           Skills = @{ Athletics = 50; Riding = 150; OneHanded = 90; TwoHanded = 20; Polearm = 70; Bow = 130; Throwing = 40; Scouting = 80; Tactics = 60; Roguery = 40 }
           Battle = @{ Item0 = 'composite_steppe_bow'; Item1 = 'steppe_arrows'; Item2 = 'steppe_arrows'; Item3 = 'simple_sabre_sword_t2'; Head = 'upturned_fur_cap'; Body = 'fur_waistcoat_over_tunic'; Leg = 'steppe_leather_boots'; Horse = 'khuzait_horse'; HorseHarness = 'steppe_fur_harness' }
           Civilian = @{ Item0 = 'simple_sabre_sword_t2'; Head = 'fur_hat'; Body = 'fur_trimmed_tunic'; Leg = 'steppe_leather_boots' } }
        # Orthodox monk and scribe (grămătic): Slavonic letters, Roman speech.
        @{ Id = 'spc_wanderer_vlach_2'; Name = '{FIRSTNAME} the Grămătic'; Female = $false; Age = 41; Voice = 'softspoken'; Face = 'BodyProperty.townsman_bulgaria'; Group = 'Infantry'
           Traits = @{ Mercy = 2; Generosity = 1 }
           Skills = @{ Athletics = 40; Riding = 40; OneHanded = 40; Polearm = 30; Medicine = 140; Steward = 90; Charm = 70; Engineering = 50 }
           Battle = @{ Item0 = 'ad1259_1hd_mace'; Item1 = 'old_horsemans_kite_shield'; Body = 'AR_monk_robe_b'; Leg = 'wrapped_shoes' }
           Civilian = @{ Body = 'AR_monk_robe_b'; Leg = 'wrapped_shoes' } }
        # Kenez's daughter: her father's kenezate was given to the Hospitallers in 1247.
        @{ Id = 'spc_wanderer_vlach_3'; Name = '{FIRSTNAME} Cneajna'; Female = $true; Age = 23; Voice = 'earnest'; Face = 'BodyProperty.townswoman_bulgaria'; Group = 'Cavalry'
           Traits = @{ Honor = 1; Valor = 1 }
           Skills = @{ Athletics = 50; Riding = 120; OneHanded = 110; Polearm = 90; Bow = 40; Leadership = 110; Tactics = 80; Steward = 70; Charm = 60 }
           Battle = @{ Item0 = 'eastern_spear_2_t3'; Item1 = 'old_horsemans_kite_shield'; Item2 = 'sturgia_sword_2_t3'; Head = 'nasal_helmet'; Cape = 'AR_fur_cape_e'; Body = 'mail_shirt'; Gloves = 'leather_gloves'; Leg = 'leather_cavalier_boots'; Horse = 't2_empire_horse'; HorseHarness = 'northern_noble_harness' }
           Civilian = @{ Item0 = 'sturgia_sword_2_t3'; Head = 'headscarf_c'; Body = 'AR_noble_dress_a2'; Leg = 'fine_town_boots' } }
        # Roman-inspired: a Vlach who fought for the Latin emperor in Constantinople
        # and found that Italians understood his speech.
        @{ Id = 'spc_wanderer_vlach_4'; Name = '{FIRSTNAME} the Roman'; Female = $false; Age = 38; Voice = 'earnest'; Face = 'BodyProperty.fighter_bulgaria_veteran'; Group = 'Infantry'
           Traits = @{ Honor = 1; Calculating = 1 }
           Skills = @{ Athletics = 100; Riding = 60; OneHanded = 140; TwoHanded = 40; Polearm = 120; Bow = 20; Throwing = 90; Tactics = 110; Leadership = 80; Engineering = 60 }
           Battle = @{ Item0 = 'eastern_spear_4_t4'; Item1 = 'AR_shield_infantry_b'; Item2 = 'AR_empire_sword_5_t4'; Item3 = 'western_javelin_3_t4'; Head = 'byz_nasal_1'; Cape = 'a_empire_plated_shoulder_a'; Body = 'byz_mail_1'; Gloves = 'leather_gloves'; Leg = 'eastern_leather_boots' }
           Civilian = @{ Item0 = 'AR_empire_sword_5_t4'; Head = 'AR_roman_hat_d'; Body = 'footmans_tunic'; Leg = 'eastern_leather_boots' } }
        # Dacian-inspired: a highlander from Grădişte on the Roman ruins, who knows
        # the Dacian fortresses in the mountains to the north-east,
        # with a curved blade copied from one his grandfather dug up there.
        @{ Id = 'spc_wanderer_vlach_5'; Name = '{FIRSTNAME} of Grădişte'; Female = $false; Age = 30; Voice = 'curt'; Face = 'BodyProperty.villager_bulgaria'; Group = 'Infantry'
           Traits = @{ Valor = 2; Calculating = -1 }
           Skills = @{ Athletics = 140; Riding = 20; OneHanded = 80; TwoHanded = 150; Polearm = 50; Bow = 60; Throwing = 90; Scouting = 90; Roguery = 50 }
           Battle = @{ Item0 = 'battania_2hsword_6'; Item1 = 'eastern_javelin_2_t3'; Item2 = 'hooked_cleaver'; Head = 'northern_fur_cap'; Cape = 'TV_wolf_pelt_d'; Body = 'sleeveless_fur_coat'; Gloves = 'leather_gloves'; Leg = 'wrapped_shoes' }
           Civilian = @{ Item0 = 'hooked_cleaver'; Head = 'northern_fur_cap'; Body = 'fur_trimmed_tunic'; Leg = 'wrapped_shoes' } }
    )
    VlachSettlements = @(
        # Towns north of the Danube held by Bulgaria
        'town_bacau', 'town_giurgiu', 'town_pitesti', 'town_balti', 'town_kellia', 'town_mauricastro'
        # Their Bulgarian-culture villages (Lomachyntsi, a Ruthenian village of Balti, stays Halych)
        'town_bacau_suceava', 'town_bacau_husi', 'town_bacau_barlad'
        'town_giurgiu_colentina', 'town_giurgiu_turnu'
        'town_pitesti_craiova', 'town_pitesti_corabla'
        'town_balti_soroca'
        'town_kellia_oblucita', 'town_kellia_palada'
        'town_mauricastro_orhei', 'town_mauricastro_causeni'
        # Transylvania proper (villages only; Hungary keeps every town and castle)
        'castle_soimos_hunyad', 'castle_kraszna_doboka', 'town_gyulafehervar_cluj',
        'town_gyulafehervar_kukullovar', 'castle_kronstadt_prazsmar'
    )
}
