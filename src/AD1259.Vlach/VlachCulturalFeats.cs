using System;
using System.Collections.Generic;
using System.Reflection;
using HarmonyLib;
using Helpers;
using TaleWorlds.CampaignSystem;
using TaleWorlds.CampaignSystem.CharacterDevelopment;
using TaleWorlds.CampaignSystem.GameComponents;
using TaleWorlds.CampaignSystem.Party;
using TaleWorlds.CampaignSystem.Settlements;
using TaleWorlds.Core;
using TaleWorlds.Library;
using TaleWorlds.Localization;
using TaleWorlds.ObjectSystem;

namespace AD1259Vlach
{
    /// <summary>
    /// Registers three Vlach-specific <see cref="FeatObject"/> cultural traits and applies their
    /// campaign effects through Harmony postfixes on the matching default campaign models.
    /// </summary>
    public static class VlachCulturalFeats
    {
        public static readonly string[] FeatIds =
        {
            VlachIds.FeatCarpathianGuides,
            VlachIds.FeatTranshumantFlocks,
            VlachIds.FeatFrontierHorsemen
        };

        public static FeatObject CarpathianGuides { get; private set; }
        public static FeatObject TranshumantFlocks { get; private set; }
        public static FeatObject FrontierHorsemen { get; private set; }

        /// <summary>
        /// Patches <see cref="DefaultCulturalFeats.InitializeAll"/> and the five campaign models
        /// that enforce the three Vlach cultural traits. Fail-soft: missing methods are reported
        /// in <paramref name="problems"/> without throwing.
        /// </summary>
        public static int Patch(Harmony harmony, List<string> problems)
        {
            if (harmony == null)
            {
                problems.Add("Harmony instance is null.");
                return 0;
            }

            int patched = 0;

            patched += PatchPostfix(harmony, typeof(DefaultCulturalFeats), "InitializeAll",
                BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public,
                null, "OnInitializeAllFeats", problems);

            patched += PatchPostfix(harmony, typeof(DefaultPartySpeedCalculatingModel), "CalculateFinalSpeed",
                BindingFlags.Instance | BindingFlags.Public,
                new Type[] { typeof(MobileParty), typeof(ExplainedNumber) },
                "OnCalculateFinalSpeed", problems);

            patched += PatchPostfix(harmony, typeof(DefaultMapVisibilityModel), "GetPartySpottingRange",
                BindingFlags.Instance | BindingFlags.Public,
                new Type[] { typeof(MobileParty), typeof(bool) },
                "OnGetPartySpottingRange", problems);

            patched += PatchPostfix(harmony, typeof(DefaultVillageProductionCalculatorModel), "CalculateDailyProductionAmount",
                BindingFlags.Instance | BindingFlags.Public,
                new Type[] { typeof(Village), typeof(ItemObject) },
                "OnCalculateDailyProductionAmount", problems);

            patched += PatchPostfix(harmony, typeof(DefaultPartyWageModel), "GetTroopRecruitmentCost",
                BindingFlags.Instance | BindingFlags.Public,
                new Type[] { typeof(CharacterObject), typeof(Hero), typeof(bool) },
                "OnGetTroopRecruitmentCost", problems);

            patched += PatchPostfix(harmony, typeof(DefaultPartyTroopUpgradeModel), "GetGoldCostForUpgrade",
                BindingFlags.Instance | BindingFlags.Public,
                new Type[] { typeof(PartyBase), typeof(CharacterObject), typeof(CharacterObject) },
                "OnGetGoldCostForUpgrade", problems);

            return patched;
        }

        /// <summary>
        /// Registers and initializes the three Vlach <see cref="FeatObject"/>s in the supplied
        /// <paramref name="objectManager"/>. Callable directly from offline tests as well as from
        /// the <see cref="DefaultCulturalFeats.InitializeAll"/> postfix.
        /// </summary>
        public static void RegisterAll(MBObjectManager objectManager)
        {
            if (objectManager == null)
            {
                return;
            }

            CarpathianGuides = CreateFeat(objectManager, VlachIds.FeatCarpathianGuides);
            CarpathianGuides.Initialize(
                "{=ad1259vlach_feat_carpathian_guides_name}Carpathian Guides",
                ResolveDescription("str_ad1259vlach_feat_carpathian_guides",
                    "{=ad1259vlach_feat_carpathian_guides}50% less speed penalty and 15% sight range bonus in forests."),
                0.5f,
                true,
                FeatObject.AdditionType.AddFactor);

            TranshumantFlocks = CreateFeat(objectManager, VlachIds.FeatTranshumantFlocks);
            TranshumantFlocks.Initialize(
                "{=ad1259vlach_feat_transhumant_flocks_name}Transhumant Shepherds",
                ResolveDescription("str_ad1259vlach_feat_transhumant_flocks",
                    "{=ad1259vlach_feat_transhumant_flocks}25% production bonus to horse, mule, cow and sheep in villages owned by Vlach rulers."),
                0.25f,
                true,
                FeatObject.AdditionType.AddFactor);

            FrontierHorsemen = CreateFeat(objectManager, VlachIds.FeatFrontierHorsemen);
            FrontierHorsemen.Initialize(
                "{=ad1259vlach_feat_frontier_horsemen_name}Vlach Light Horse and Pass Guards",
                ResolveDescription("str_ad1259vlach_feat_frontier_horsemen",
                    "{=ad1259vlach_feat_frontier_horsemen}10% cheaper recruiting and upgrading mounted and ranged troops."),
                -0.1f,
                true,
                FeatObject.AdditionType.AddFactor);
        }

        private static FeatObject CreateFeat(MBObjectManager objectManager, string stringId)
        {
            FeatObject existing = objectManager.GetObject<FeatObject>(stringId);
            if (existing != null)
            {
                return existing;
            }
            return objectManager.RegisterPresumedObject(new FeatObject(stringId));
        }

        private static string ResolveDescription(string gameTextId, string fallback)
        {
            try
            {
                TextObject text;
                if (GameTexts.TryGetText(gameTextId, out text, null) && text != null)
                {
                    return text.Value;
                }
            }
            catch
            {
                // GameTexts may not be initialized yet when DefaultCulturalFeats runs; fallback carries the localisation id.
            }
            return fallback;
        }

        private static void OnInitializeAllFeats()
        {
            try
            {
                Game game = Game.Current;
                if (game != null && game.ObjectManager != null)
                {
                    RegisterAll(game.ObjectManager);
                }
            }
            catch (Exception e)
            {
                Debug.Print("[" + VlachIds.ModuleId + "] Failed to register Vlach cultural feats: " + e);
            }
        }

        private static void OnCalculateFinalSpeed(MobileParty mobileParty, ref ExplainedNumber __result)
        {
            try
            {
                if (CarpathianGuides == null || mobileParty == null || mobileParty.Party == null || mobileParty.IsCurrentlyAtSea)
                {
                    return;
                }
                if (!PartyBaseHelper.HasFeat(mobileParty.Party, CarpathianGuides))
                {
                    return;
                }
                if (!mobileParty.CurrentNavigationFace.IsValid())
                {
                    return;
                }
                Campaign campaign = Campaign.Current;
                if (campaign == null || campaign.MapSceneWrapper == null)
                {
                    return;
                }
                if (campaign.MapSceneWrapper.GetFaceTerrainType(mobileParty.CurrentNavigationFace) != TerrainType.Forest)
                {
                    return;
                }
                // Matches DefaultPartySpeedCalculatingModel: forest penalty is -0.2, recovered by EffectBonus * 0.2.
                __result.AddFactor(CarpathianGuides.EffectBonus * 0.2f, CultureExplanationText());
            }
            catch (Exception e)
            {
                Debug.Print("[" + VlachIds.ModuleId + "] Vlach forest speed feat error: " + e.Message);
            }
        }

        private static void OnGetPartySpottingRange(MobileParty party, ref ExplainedNumber __result)
        {
            try
            {
                if (CarpathianGuides == null || party == null || party.Party == null || party.IsCurrentlyAtSea || party.EffectiveScout == null)
                {
                    return;
                }
                if (!PartyBaseHelper.HasFeat(party.Party, CarpathianGuides))
                {
                    return;
                }
                if (!party.CurrentNavigationFace.IsValid())
                {
                    return;
                }
                Campaign campaign = Campaign.Current;
                if (campaign == null || campaign.MapSceneWrapper == null)
                {
                    return;
                }
                if (campaign.MapSceneWrapper.GetFaceTerrainType(party.CurrentNavigationFace) != TerrainType.Forest)
                {
                    return;
                }
                __result.AddFactor(0.15f, CultureExplanationText());
            }
            catch (Exception e)
            {
                Debug.Print("[" + VlachIds.ModuleId + "] Vlach forest sight feat error: " + e.Message);
            }
        }

        private static void OnCalculateDailyProductionAmount(Village village, ItemObject item, ref ExplainedNumber __result)
        {
            try
            {
                if (TranshumantFlocks == null || village == null || item == null)
                {
                    return;
                }
                ItemCategory cat = item.ItemCategory;
                if (cat != DefaultItemCategories.Sheep
                    && cat != DefaultItemCategories.Cow
                    && cat != DefaultItemCategories.WarHorse
                    && cat != DefaultItemCategories.Horse
                    && cat != DefaultItemCategories.PackAnimal)
                {
                    return;
                }
                if (village.Settlement == null || village.Settlement.OwnerClan == null || village.Settlement.OwnerClan.Culture == null)
                {
                    return;
                }
                FeatHelper.ApplyCultureFeat(village.Settlement.OwnerClan.Culture, TranshumantFlocks, ref __result);
            }
            catch (Exception e)
            {
                Debug.Print("[" + VlachIds.ModuleId + "] Vlach livestock feat error: " + e.Message);
            }
        }

        private static void OnGetTroopRecruitmentCost(CharacterObject troop, Hero buyerHero, ref ExplainedNumber __result)
        {
            try
            {
                if (FrontierHorsemen == null || troop == null || buyerHero == null || buyerHero.Culture == null)
                {
                    return;
                }
                if (troop.IsMounted || troop.IsRanged)
                {
                    FeatHelper.ApplyCultureFeat(buyerHero.Culture, FrontierHorsemen, ref __result);
                }
            }
            catch (Exception e)
            {
                Debug.Print("[" + VlachIds.ModuleId + "] Vlach recruitment feat error: " + e.Message);
            }
        }

        private static void OnGetGoldCostForUpgrade(PartyBase party, CharacterObject characterObject, CharacterObject upgradeTarget, ref ExplainedNumber __result)
        {
            try
            {
                if (FrontierHorsemen == null || party == null)
                {
                    return;
                }
                bool qualifies = (characterObject != null && (characterObject.IsMounted || characterObject.IsRanged))
                    || (upgradeTarget != null && (upgradeTarget.IsMounted || upgradeTarget.IsRanged));
                if (qualifies)
                {
                    FeatHelper.ApplyCultureFeat(party, FrontierHorsemen, ref __result);
                }
            }
            catch (Exception e)
            {
                Debug.Print("[" + VlachIds.ModuleId + "] Vlach upgrade feat error: " + e.Message);
            }
        }

        private static TextObject CultureExplanationText()
        {
            TextObject text;
            if (GameTexts.TryGetText("str_culture", out text, null) && text != null)
            {
                return text;
            }
            return new TextObject("{=ad1259vlach_culture_label}Culture", null);
        }

        private static int PatchPostfix(
            Harmony harmony,
            Type targetType,
            string methodName,
            BindingFlags flags,
            Type[] parameterTypes,
            string postfixName,
            List<string> problems)
        {
            MethodInfo target = parameterTypes == null
                ? targetType.GetMethod(methodName, flags)
                : targetType.GetMethod(methodName, flags, null, parameterTypes, null);
            if (target == null)
            {
                problems.Add(targetType.Name + "." + methodName + " was not found.");
                return 0;
            }
            MethodInfo postfix = typeof(VlachCulturalFeats).GetMethod(postfixName, BindingFlags.Static | BindingFlags.NonPublic);
            harmony.Patch(target, null, new HarmonyMethod(postfix));
            return 1;
        }
    }
}
