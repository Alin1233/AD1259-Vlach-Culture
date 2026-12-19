namespace AD1259Vlach
{
    /// <summary>Identifiers shared by the DLL and the module data (see Module/ModuleData).</summary>
    public static class VlachIds
    {
        /// <summary>Folder name and Id in SubModule.xml.</summary>
        public const string ModuleId = "AD1259_Vlach";

        /// <summary>Display name used in log lines and on-screen messages.</summary>
        public const string ModuleName = "AD1259 - Vlach Culture";

        /// <summary>Unique Harmony patcher id for this submod.</summary>
        public const string HarmonyId = "AD1259.Vlach";

        /// <summary>Culture id defined in vlach_generated_culture.xml.</summary>
        public const string CultureId = "vlach";

        /// <summary>
        /// Culture the Vlachs are modelled on for fallback art and AD1259's backstory group
        /// (the Empire-style narrative).
        /// </summary>
        public const string TemplateCultureId = "bulgaria";

        /// <summary>Custom Vlach cultural feat ids registered by <see cref="VlachCulturalFeats"/>.</summary>
        public const string FeatCarpathianGuides = "vlach_carpathian_guides";
        public const string FeatTranshumantFlocks = "vlach_transhumant_flocks";
        public const string FeatFrontierHorsemen = "vlach_frontier_horsemen";
    }
}
