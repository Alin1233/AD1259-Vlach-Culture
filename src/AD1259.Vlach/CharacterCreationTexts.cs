using System;
using System.Collections.Generic;
using System.Reflection;
using System.Runtime.CompilerServices;
using HarmonyLib;
using TaleWorlds.CampaignSystem;
using TaleWorlds.CampaignSystem.CharacterCreationContent;
using TaleWorlds.Core;
using TaleWorlds.Library;
using TaleWorlds.Localization;

namespace AD1259Vlach
{
    /// <summary>
    /// Replaces character-creation menu, option and review texts with Vlach texts when the
    /// selected culture is <c>vlach</c>, and restores the original texts for every other culture.
    /// </summary>
    /// <remarks>
    /// Bannerlord v1.5.7 builds every <see cref="NarrativeMenu"/> and <see cref="NarrativeMenuOption"/>
    /// once in <c>CharacterCreationManager</c>'s constructor (before the player selects a culture)
    /// and never rebuilds them when the player switches cultures. We therefore snapshot each object's
    /// original <see cref="TextObject"/> references on first sight (preserving AD1259's own
    /// <c>FixYouthMenuTextsPatch</c> edits for other cultures) and either apply the Vlach GameText
    /// entries or restore the originals whenever the culture changes or the narrative stage starts.
    /// </remarks>
    public static class CharacterCreationTexts
    {
        public sealed class TextPairIds
        {
            public readonly string TitleId;
            public readonly string DescriptionId;

            public TextPairIds(string titleId, string descriptionId)
            {
                TitleId = titleId;
                DescriptionId = descriptionId;
            }
        }

        private sealed class OriginalPair
        {
            public readonly TextObject Title;
            public readonly TextObject Description;

            public OriginalPair(TextObject title, TextObject description)
            {
                Title = title;
                Description = description;
            }
        }

        private sealed class OriginalReview
        {
            public readonly TextObject Description;

            public OriginalReview(TextObject description)
            {
                Description = description;
            }
        }

        public const string ReviewSandboxStringId = "str_ad1259vlach_cc_review_desc";
        public const string ReviewStoryStringId = "str_ad1259vlach_cc_review_desc_story";
        public const string YouthMaleDescStringId = "str_ad1259vlach_cc_menu_youth_desc_m";
        public const string YouthFemaleDescStringId = "str_ad1259vlach_cc_menu_youth_desc_f";

        /// <summary>Menu StringId -> Vlach GameText ids (Title, default Description).</summary>
        public static readonly Dictionary<string, TextPairIds> MenuMappings = BuildMenuMappings();

        /// <summary>Option StringId -> Vlach GameText ids (Text, DescriptionText; null keeps original).</summary>
        public static readonly Dictionary<string, TextPairIds> OptionMappings = BuildOptionMappings();

        private static readonly ConditionalWeakTable<NarrativeMenu, OriginalPair> OriginalMenus =
            new ConditionalWeakTable<NarrativeMenu, OriginalPair>();

        private static readonly ConditionalWeakTable<NarrativeMenuOption, OriginalPair> OriginalOptions =
            new ConditionalWeakTable<NarrativeMenuOption, OriginalPair>();

        private static readonly ConditionalWeakTable<CharacterCreationContent, OriginalReview> OriginalReviews =
            new ConditionalWeakTable<CharacterCreationContent, OriginalReview>();

        private static readonly HashSet<string> LoggedMissing = new HashSet<string>(StringComparer.Ordinal);

        private static readonly FieldInfo MenuTitleField =
            typeof(NarrativeMenu).GetField("Title", BindingFlags.Instance | BindingFlags.Public);

        private static readonly FieldInfo MenuDescriptionField =
            typeof(NarrativeMenu).GetField("Description", BindingFlags.Instance | BindingFlags.Public);

        private static readonly FieldInfo OptionTextField =
            typeof(NarrativeMenuOption).GetField("Text", BindingFlags.Instance | BindingFlags.Public);

        private static readonly FieldInfo OptionDescriptionField =
            typeof(NarrativeMenuOption).GetField("DescriptionText", BindingFlags.Instance | BindingFlags.Public);

        private static bool _fieldsMissingLogged;

        private static Dictionary<string, TextPairIds> BuildMenuMappings()
        {
            return new Dictionary<string, TextPairIds>(StringComparer.Ordinal)
            {
                { "narrative_parent_menu", new TextPairIds("str_ad1259vlach_cc_menu_parent_title", "str_ad1259vlach_cc_menu_parent_desc") },
                { "narrative_childhood_menu", new TextPairIds("str_ad1259vlach_cc_menu_childhood_title", "str_ad1259vlach_cc_menu_childhood_desc") },
                { "narrative_education_menu", new TextPairIds("str_ad1259vlach_cc_menu_education_title", "str_ad1259vlach_cc_menu_education_desc") },
                { "narrative_youth_menu", new TextPairIds("str_ad1259vlach_cc_menu_youth_title", YouthMaleDescStringId) },
                { "narrative_adulthood_menu", new TextPairIds("str_ad1259vlach_cc_menu_adulthood_title", "str_ad1259vlach_cc_menu_adulthood_desc") },
                { "narrative_age_selection_menu", new TextPairIds("str_ad1259vlach_cc_menu_age_title", "str_ad1259vlach_cc_menu_age_desc") },
                { "narrative_escape_menu", new TextPairIds("str_ad1259vlach_cc_menu_escape_title", "str_ad1259vlach_cc_menu_escape_desc") }
            };
        }

        private static Dictionary<string, TextPairIds> BuildOptionMappings()
        {
            return new Dictionary<string, TextPairIds>(StringComparer.Ordinal)
            {
                // Stage 1: Family (Empire group; note vanilla spelling "empire_lanlord_option")
                { "empire_lanlord_option", new TextPairIds("str_ad1259vlach_cc_opt_empire_lanlord_title", "str_ad1259vlach_cc_opt_empire_lanlord_desc") },
                { "empire_merchant_option", new TextPairIds("str_ad1259vlach_cc_opt_empire_merchant_title", "str_ad1259vlach_cc_opt_empire_merchant_desc") },
                { "empire_farmer_option", new TextPairIds("str_ad1259vlach_cc_opt_empire_farmer_title", "str_ad1259vlach_cc_opt_empire_farmer_desc") },
                { "empire_artisan_option", new TextPairIds("str_ad1259vlach_cc_opt_empire_artisan_title", "str_ad1259vlach_cc_opt_empire_artisan_desc") },
                { "empire_hunter_option", new TextPairIds("str_ad1259vlach_cc_opt_empire_hunter_title", "str_ad1259vlach_cc_opt_empire_hunter_desc") },
                { "empire_vagabond_option", new TextPairIds("str_ad1259vlach_cc_opt_empire_vagabond_title", "str_ad1259vlach_cc_opt_empire_vagabond_desc") },

                // Stage 2: Early Childhood
                { "childhood_leadership_option", new TextPairIds("str_ad1259vlach_cc_opt_childhood_leadership_title", "str_ad1259vlach_cc_opt_childhood_leadership_desc") },
                { "childhood_brawn_option", new TextPairIds("str_ad1259vlach_cc_opt_childhood_brawn_title", "str_ad1259vlach_cc_opt_childhood_brawn_desc") },
                { "childhood_detail_option", new TextPairIds("str_ad1259vlach_cc_opt_childhood_detail_title", "str_ad1259vlach_cc_opt_childhood_detail_desc") },
                { "childhood_smart_option", new TextPairIds("str_ad1259vlach_cc_opt_childhood_smart_title", "str_ad1259vlach_cc_opt_childhood_smart_desc") },
                { "childhood_leader_option", new TextPairIds("str_ad1259vlach_cc_opt_childhood_leader_title", "str_ad1259vlach_cc_opt_childhood_leader_desc") },
                { "childhood_horse_option", new TextPairIds("str_ad1259vlach_cc_opt_childhood_horse_title", "str_ad1259vlach_cc_opt_childhood_horse_desc") },

                // Stage 3: Adolescence (rural + urban)
                { "education_herder_option", new TextPairIds("str_ad1259vlach_cc_opt_education_herder_title", "str_ad1259vlach_cc_opt_education_herder_desc") },
                { "education_smith_option", new TextPairIds("str_ad1259vlach_cc_opt_education_smith_title", "str_ad1259vlach_cc_opt_education_smith_desc") },
                { "education_engineer_option", new TextPairIds("str_ad1259vlach_cc_opt_education_engineer_title", "str_ad1259vlach_cc_opt_education_engineer_desc") },
                { "education_doctor_option", new TextPairIds("str_ad1259vlach_cc_opt_education_doctor_title", "str_ad1259vlach_cc_opt_education_doctor_desc") },
                { "education_hunter_option", new TextPairIds("str_ad1259vlach_cc_opt_education_hunter_title", "str_ad1259vlach_cc_opt_education_hunter_desc") },
                { "education_merchant_option", new TextPairIds("str_ad1259vlach_cc_opt_education_merchant_title", "str_ad1259vlach_cc_opt_education_merchant_desc") },
                { "education_watcher_option", new TextPairIds("str_ad1259vlach_cc_opt_education_watcher_title", "str_ad1259vlach_cc_opt_education_watcher_desc") },
                { "education_ganger_option", new TextPairIds("str_ad1259vlach_cc_opt_education_ganger_title", "str_ad1259vlach_cc_opt_education_ganger_desc") },
                { "education_docker_option", new TextPairIds("str_ad1259vlach_cc_opt_education_docker_title", "str_ad1259vlach_cc_opt_education_docker_desc") },
                { "education_marketer_option", new TextPairIds("str_ad1259vlach_cc_opt_education_marketer_title", "str_ad1259vlach_cc_opt_education_marketer_desc") },
                { "education_tutor_option", new TextPairIds("str_ad1259vlach_cc_opt_education_tutor_title", "str_ad1259vlach_cc_opt_education_tutor_desc") },
                { "education_horser_option", new TextPairIds("str_ad1259vlach_cc_opt_education_horser_title", "str_ad1259vlach_cc_opt_education_horser_desc") },

                // Stage 4: Youth (Empire group)
                { "youth_staff_first_option", new TextPairIds("str_ad1259vlach_cc_opt_youth_staff_title", "str_ad1259vlach_cc_opt_youth_staff_desc") },
                { "youth_guard_empire_register_option", new TextPairIds("str_ad1259vlach_cc_opt_youth_guard_title", "str_ad1259vlach_cc_opt_youth_guard_desc") },
                { "youth_rider_high_register_option", new TextPairIds("str_ad1259vlach_cc_opt_youth_rider_title", "str_ad1259vlach_cc_opt_youth_rider_desc") },
                { "youth_infantry_option", new TextPairIds("str_ad1259vlach_cc_opt_youth_infantry_title", "str_ad1259vlach_cc_opt_youth_infantry_desc") },
                { "youth_skirmisher_option", new TextPairIds("str_ad1259vlach_cc_opt_youth_skirmisher_title", "str_ad1259vlach_cc_opt_youth_skirmisher_desc") },
                { "youth_envoys_guard_first_option", new TextPairIds("str_ad1259vlach_cc_opt_youth_envoys_guard_title", "str_ad1259vlach_cc_opt_youth_envoys_guard_desc") },

                // Stage 5: Young Adulthood (10 reachable options)
                { "adulthood_defeated_enemy_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_defeated_enemy_title", "str_ad1259vlach_cc_opt_adulthood_defeated_enemy_desc") },
                { "adulthood_manhunt_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_manhunt_title", "str_ad1259vlach_cc_opt_adulthood_manhunt_desc") },
                { "adulthood_caravan_leader_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_caravan_leader_title", "str_ad1259vlach_cc_opt_adulthood_caravan_leader_desc") },
                { "adulthood_workshop_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_workshop_title", "str_ad1259vlach_cc_opt_adulthood_workshop_desc") },
                { "adulthood_investor_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_investor_title", "str_ad1259vlach_cc_opt_adulthood_investor_desc") },
                { "adulthood_hunter_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_hunter_title", "str_ad1259vlach_cc_opt_adulthood_hunter_desc") },
                { "adulthood_siege_survivor_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_siege_survivor_title", "str_ad1259vlach_cc_opt_adulthood_siege_survivor_desc") },
                { "adulthood_escapade_high_register_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_escapade_high_title", "str_ad1259vlach_cc_opt_adulthood_escapade_high_desc") },
                { "adulthood_escapade_low_register_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_escapade_low_title", "str_ad1259vlach_cc_opt_adulthood_escapade_low_desc") },
                { "adulthood_nice_person_option", new TextPairIds("str_ad1259vlach_cc_opt_adulthood_nice_person_title", "str_ad1259vlach_cc_opt_adulthood_nice_person_desc") },

                // Stage 6 (Sandbox): Starting Age (numeric titles 20/30/40/50 stay unchanged)
                { "age_selection_young_adult_option", new TextPairIds(null, "str_ad1259vlach_cc_opt_age_young_desc") },
                { "age_selection_adult_option", new TextPairIds(null, "str_ad1259vlach_cc_opt_age_adult_desc") },
                { "age_selection_middle_age_option", new TextPairIds(null, "str_ad1259vlach_cc_opt_age_middle_desc") },
                { "age_selection_elder_option", new TextPairIds(null, "str_ad1259vlach_cc_opt_age_elder_desc") },

                // Stage 6 (StoryMode, when Campaign is launched)
                { "escape_subdued_raider_option", new TextPairIds("str_ad1259vlach_cc_opt_escape_subdued_title", "str_ad1259vlach_cc_opt_escape_subdued_desc") },
                { "escape_arrow_option", new TextPairIds("str_ad1259vlach_cc_opt_escape_arrow_title", "str_ad1259vlach_cc_opt_escape_arrow_desc") },
                { "escape_horse_option", new TextPairIds("str_ad1259vlach_cc_opt_escape_horse_title", "str_ad1259vlach_cc_opt_escape_horse_desc") },
                { "escape_tricked_option", new TextPairIds("str_ad1259vlach_cc_opt_escape_tricked_title", "str_ad1259vlach_cc_opt_escape_tricked_desc") },
                { "escape_breakout_option", new TextPairIds("str_ad1259vlach_cc_opt_escape_breakout_title", "str_ad1259vlach_cc_opt_escape_breakout_desc") },
                { "escape_makeshift_fortification_option", new TextPairIds("str_ad1259vlach_cc_opt_escape_fortification_title", "str_ad1259vlach_cc_opt_escape_fortification_desc") }
            };
        }

        /// <summary>
        /// Applies Harmony hooks for Vlach character-creation texts. Fail-soft: records any
        /// missing method in <paramref name="problems"/> instead of throwing.
        /// </summary>
        public static int Patch(Harmony harmony, List<string> problems)
        {
            if (harmony == null)
            {
                problems.Add("Harmony instance is null.");
                return 0;
            }
            if (!CheckFields(problems))
            {
                return 0;
            }

            int patched = 0;

            MethodInfo setCulture = typeof(CharacterCreationContent).GetMethod(
                "SetSelectedCulture",
                BindingFlags.Instance | BindingFlags.Public,
                null,
                new Type[] { typeof(CultureObject), typeof(CharacterCreationManager) },
                null);
            if (setCulture == null)
            {
                problems.Add("CharacterCreationContent.SetSelectedCulture was not found.");
            }
            else
            {
                MethodInfo postfix = typeof(CharacterCreationTexts).GetMethod(
                    "OnSetSelectedCulture",
                    BindingFlags.Static | BindingFlags.NonPublic);
                harmony.Patch(setCulture, null, new HarmonyMethod(postfix));
                patched++;
            }

            MethodInfo startNarrative = typeof(CharacterCreationManager).GetMethod(
                "StartNarrativeStage",
                BindingFlags.Instance | BindingFlags.Public,
                null,
                Type.EmptyTypes,
                null);
            if (startNarrative == null)
            {
                problems.Add("CharacterCreationManager.StartNarrativeStage was not found.");
            }
            else
            {
                MethodInfo prefix = typeof(CharacterCreationTexts).GetMethod(
                    "OnStartNarrativeStage",
                    BindingFlags.Static | BindingFlags.NonPublic);
                harmony.Patch(startNarrative, new HarmonyMethod(prefix), null);
                patched++;
            }

            return patched;
        }

        private static void OnSetSelectedCulture(CharacterCreationManager characterCreationManager)
        {
            ApplySafe(characterCreationManager);
        }

        private static void OnStartNarrativeStage(CharacterCreationManager __instance)
        {
            ApplySafe(__instance);
        }

        private static void ApplySafe(CharacterCreationManager manager)
        {
            try
            {
                Apply(manager);
            }
            catch (Exception e)
            {
                Debug.Print("[" + VlachIds.ModuleId + "] Character-creation text patch failed: " + e);
            }
        }

        /// <summary>
        /// Applies Vlach texts when the manager's selected culture is <c>vlach</c>, or restores
        /// the snapshotted original texts for any other culture. Safe to call repeatedly.
        /// </summary>
        public static void Apply(CharacterCreationManager manager)
        {
            if (manager == null || manager.CharacterCreationContent == null)
            {
                return;
            }
            if (MenuTitleField == null || MenuDescriptionField == null || OptionTextField == null || OptionDescriptionField == null)
            {
                if (!_fieldsMissingLogged)
                {
                    _fieldsMissingLogged = true;
                    Debug.Print("[" + VlachIds.ModuleId + "] NarrativeMenu/NarrativeMenuOption text fields were not found; leaving vanilla texts.");
                }
                return;
            }

            CharacterCreationContent content = manager.CharacterCreationContent;
            CultureObject culture = content.SelectedCulture;
            bool isVlach = culture != null && string.Equals(culture.StringId, VlachIds.CultureId, StringComparison.Ordinal);

            bool hasEscapeMenu = false;
            MBReadOnlyList<NarrativeMenu> menus = manager.NarrativeMenus;
            if (menus != null)
            {
                for (int i = 0; i < menus.Count; i++)
                {
                    NarrativeMenu menu = menus[i];
                    if (menu == null)
                    {
                        continue;
                    }
                    if (string.Equals(menu.StringId, "narrative_escape_menu", StringComparison.Ordinal))
                    {
                        hasEscapeMenu = true;
                    }
                    ApplyToMenu(menu, isVlach);
                }
            }

            ApplyToReview(content, isVlach, hasEscapeMenu);
        }

        private static void ApplyToMenu(NarrativeMenu menu, bool isVlach)
        {
            TextPairIds menuIds;
            if (menu.StringId != null && MenuMappings.TryGetValue(menu.StringId, out menuIds))
            {
                OriginalPair orig;
                if (!OriginalMenus.TryGetValue(menu, out orig))
                {
                    orig = new OriginalPair(menu.Title, menu.Description);
                    OriginalMenus.Add(menu, orig);
                }

                if (isVlach)
                {
                    string descId = menuIds.DescriptionId;
                    if (string.Equals(menu.StringId, "narrative_youth_menu", StringComparison.Ordinal) && IsPlayerFemale())
                    {
                        descId = YouthFemaleDescStringId;
                    }
                    SetField(MenuTitleField, menu, ResolveOrFallback(menuIds.TitleId, orig.Title));
                    SetField(MenuDescriptionField, menu, ResolveOrFallback(descId, orig.Description));
                }
                else
                {
                    SetField(MenuTitleField, menu, orig.Title);
                    SetField(MenuDescriptionField, menu, orig.Description);
                }
            }

            MBReadOnlyList<NarrativeMenuOption> options = menu.CharacterCreationMenuOptions;
            if (options == null)
            {
                return;
            }
            for (int i = 0; i < options.Count; i++)
            {
                NarrativeMenuOption option = options[i];
                if (option == null || option.StringId == null)
                {
                    continue;
                }
                TextPairIds optIds;
                if (!OptionMappings.TryGetValue(option.StringId, out optIds))
                {
                    continue;
                }

                OriginalPair orig;
                if (!OriginalOptions.TryGetValue(option, out orig))
                {
                    orig = new OriginalPair(option.Text, option.DescriptionText);
                    OriginalOptions.Add(option, orig);
                }

                if (isVlach)
                {
                    SetField(OptionTextField, option, ResolveOrFallback(optIds.TitleId, orig.Title));
                    SetField(OptionDescriptionField, option, ResolveOrFallback(optIds.DescriptionId, orig.Description));
                }
                else
                {
                    SetField(OptionTextField, option, orig.Title);
                    SetField(OptionDescriptionField, option, orig.Description);
                }
            }
        }

        private static void ApplyToReview(CharacterCreationContent content, bool isVlach, bool hasEscapeMenu)
        {
            OriginalReview orig;
            if (!OriginalReviews.TryGetValue(content, out orig))
            {
                orig = new OriginalReview(content.ReviewPageDescription);
                OriginalReviews.Add(content, orig);
            }

            if (isVlach)
            {
                string reviewId = hasEscapeMenu ? ReviewStoryStringId : ReviewSandboxStringId;
                content.ChangeReviewPageDescription(ResolveOrFallback(reviewId, orig.Description));
            }
            else
            {
                content.ChangeReviewPageDescription(orig.Description);
            }
        }

        private static TextObject ResolveOrFallback(string stringId, TextObject fallback)
        {
            if (string.IsNullOrEmpty(stringId))
            {
                return fallback;
            }
            TextObject found;
            if (TryFindGameText(stringId, out found) && found != null)
            {
                return found;
            }
            if (LoggedMissing.Add(stringId))
            {
                Debug.Print("[" + VlachIds.ModuleId + "] Character-creation string '" + stringId + "' was not found; keeping original text.");
            }
            return fallback;
        }

        private static bool TryFindGameText(string stringId, out TextObject text)
        {
            try
            {
                return GameTexts.TryGetText(stringId, out text, null);
            }
            catch
            {
                text = null;
                return false;
            }
        }

        private static bool IsPlayerFemale()
        {
            try
            {
                CharacterObject player = CharacterObject.PlayerCharacter;
                return player != null && player.IsFemale;
            }
            catch
            {
                return false;
            }
        }

        private static void SetField(FieldInfo field, object target, TextObject value)
        {
            if (value != null)
            {
                field.SetValue(target, value);
            }
        }

        private static bool CheckFields(List<string> problems)
        {
            bool ok = true;
            if (MenuTitleField == null) { problems.Add("NarrativeMenu.Title field not found."); ok = false; }
            if (MenuDescriptionField == null) { problems.Add("NarrativeMenu.Description field not found."); ok = false; }
            if (OptionTextField == null) { problems.Add("NarrativeMenuOption.Text field not found."); ok = false; }
            if (OptionDescriptionField == null) { problems.Add("NarrativeMenuOption.DescriptionText field not found."); ok = false; }
            return ok;
        }
    }
}
