using System;
using System.Collections.Generic;
using HarmonyLib;
using TaleWorlds.Library;
using TaleWorlds.MountAndBlade;

namespace AD1259Vlach
{
    /// <summary>
    /// Entry point declared in SubModule.xml. All game content (culture, troops, settlements,
    /// texts) lives in module data; this class registers the culture with AD1259, applies Harmony
    /// patches for Vlach character-creation texts and cultural feats, and loads the Vlach culture
    /// artwork.
    /// </summary>
    public class SubModule : MBSubModuleBase
    {
        private const string LogPrefix = "[" + VlachIds.ModuleId + "] ";

        private readonly List<string> _pendingWarnings = new List<string>();
        private bool _artApplied;
        private Harmony _harmony;

        protected override void OnSubModuleLoad()
        {
            base.OnSubModuleLoad();

            try
            {
                // AD1259 is loaded before us (DependedModules), so its assembly is available here,
                // long before character creation reads the culture sets.
                RegistrationResult result = CultureRegistration.Register(VlachIds.CultureId);
                Log(result.Message);
                if (!result.Success)
                {
                    _pendingWarnings.Add(result.Message + " The Vlach culture will not be selectable.");
                }
            }
            catch (Exception e)
            {
                Log("Culture registration failed: " + e);
                _pendingWarnings.Add("Culture registration failed: " + e.Message);
            }

            ApplyHarmonyPatches();
        }

        private void ApplyHarmonyPatches()
        {
            try
            {
                _harmony = new Harmony(VlachIds.HarmonyId);

                var ccProblems = new List<string>();
                int ccPatched = CharacterCreationTexts.Patch(_harmony, ccProblems);
                Log("Applied " + ccPatched + " Harmony patch(es) for Vlach character-creation texts.");
                foreach (string problem in ccProblems)
                {
                    Log("CharacterCreationTexts: " + problem);
                }
                if (ccProblems.Count > 0)
                {
                    _pendingWarnings.Add("Vlach character-creation texts could not be fully patched (see rgl log).");
                }

                var featProblems = new List<string>();
                int featPatched = VlachCulturalFeats.Patch(_harmony, featProblems);
                Log("Applied " + featPatched + " Harmony patch(es) for Vlach cultural feats.");
                foreach (string problem in featProblems)
                {
                    Log("VlachCulturalFeats: " + problem);
                }
                if (featProblems.Count > 0)
                {
                    _pendingWarnings.Add("Vlach cultural traits could not be fully patched (see rgl log).");
                }
            }
            catch (Exception e)
            {
                Log("Harmony patching failed: " + e);
                _pendingWarnings.Add("Harmony patching failed: " + e.Message);
            }
        }

        protected override void OnBeforeInitialModuleScreenSetAsRoot()
        {
            base.OnBeforeInitialModuleScreenSetAsRoot();

            // Brushes and sprites are loaded by now (UI resources load before the main menu).
            // Called every time the main menu is shown, so it is guarded and idempotent.
            if (!_artApplied)
            {
                _artApplied = true;
                try
                {
                    var problems = new List<string>();
                    int custom = CultureArtStyles.ApplyCustomSprites(VlachIds.CultureId, problems);
                    if (custom > 0)
                    {
                        Log("Loaded " + custom + " custom character-creation sprite(s) for '" + VlachIds.CultureId + "'.");
                    }
                    // Any missing custom sprite falls back cleanly to Bulgaria's sprite alias.
                    int aliases = CultureArtStyles.ApplySprites(VlachIds.TemplateCultureId, VlachIds.CultureId, problems);
                    if (aliases > 0)
                    {
                        Log("Added " + aliases + " fallback culture sprite alias(es) for '" + VlachIds.CultureId + "'.");
                    }
                    int added = CultureArtStyles.Apply(VlachIds.TemplateCultureId, VlachIds.CultureId, problems);
                    Log("Added " + added + " character-creation art style(s) for '" + VlachIds.CultureId + "'.");
                    foreach (string problem in problems)
                    {
                        Log("Art: " + problem);
                    }
                    if (problems.Count > 0)
                    {
                        _pendingWarnings.Add("Character-creation art could not be fully set up (see rgl log).");
                    }
                }
                catch (Exception e)
                {
                    Log("Adding character-creation art failed: " + e);
                    _pendingWarnings.Add("Character-creation art failed: " + e.Message);
                }
            }

            // Problems are shown once, on the main menu, where the player can see them.
            foreach (string warning in _pendingWarnings)
            {
                InformationManager.DisplayMessage(new InformationMessage(VlachIds.ModuleName + ": " + warning, new Color(1f, 0.45f, 0.35f)));
            }
            _pendingWarnings.Clear();
        }

        private static void Log(string message)
        {
            Debug.Print(LogPrefix + message);
        }
    }
}
