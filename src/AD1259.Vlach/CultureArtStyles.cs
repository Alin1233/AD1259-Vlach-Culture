using System;
using System.Collections.Generic;
using System.IO;
using System.Reflection;
using TaleWorlds.Engine.GauntletUI;
using TaleWorlds.GauntletUI;
using TaleWorlds.Library;
using TaleWorlds.ModuleManager;
using TaleWorlds.TwoDimension;
using EngineTextureAsset = TaleWorlds.Engine.Texture;
using TwoDimTexture = TaleWorlds.TwoDimension.Texture;

namespace AD1259Vlach
{
    /// <summary>
    /// Gives the Vlach culture its own artwork on AD1259's character-creation culture screen,
    /// falling back to the template culture's art if the custom texture cannot be loaded.
    /// </summary>
    /// <remarks>
    /// AD1259's <c>GUI/Brushes/ui_CharacterCreation.xml</c> defines four parallax brushes,
    /// <c>Culture.Banner.Layer.1</c> to <c>.4</c>, with one style per culture id, and the
    /// culture cards look up <c>CharacterCreation\Culture\&lt;id&gt;</c> directly in
    /// <see cref="SpriteData"/>. We pack the Vlach artwork into a single RGBA atlas
    /// (<c>GUI\Textures\vlach_culture_art.png</c>, 2048x1024):
    /// <list type="bullet">
    /// <item><c>(0, 0, 952, 876)</c>: 1358 Chronicon Pictum Battle of Posada illumination (<c>vlach_4</c>).</item>
    /// <item><c>(960, 0, 366, 668)</c>: 14th-century Cozia Monastery fresco of Mircea &amp; Mihail (<c>vlach</c> card).</item>
    /// <item><c>(1344, 0, 16, 16)</c>: transparent empty region for parallax layers <c>vlach_1..3</c>.</item>
    /// </list>
    /// </remarks>
    public static class CultureArtStyles
    {
        public const string AtlasRelativeFolder = @"GUI\Textures";
        public const string AtlasFileName = "vlach_culture_art.png";
        public const string CustomCategoryName = "ui_ad1259vlach_cc";
        public const int AtlasWidth = 2048;
        public const int AtlasHeight = 1024;

        public static readonly string[] BrushNames =
        {
            "Culture.Banner.Layer.1",
            "Culture.Banner.Layer.2",
            "Culture.Banner.Layer.3",
            "Culture.Banner.Layer.4"
        };

        public const string SpritePrefix = @"CharacterCreation\Culture\";

        public static readonly string[] SpriteSuffixes = { "", "_1", "_2", "_3", "_4" };

        /// <summary>
        /// Loads <c>GUI\Textures\vlach_culture_art.png</c> and registers custom
        /// <c>CharacterCreation\Culture\vlach</c> and <c>vlach_1..4</c> sprites. If loading fails,
        /// logs the issue in <paramref name="problems"/> and returns 0 so callers can fall back to
        /// template aliases.
        /// </summary>
        public static int ApplyCustomSprites(string toCulture, List<string> problems)
        {
            SpriteData data = UIResourceManager.SpriteData;
            if (data == null)
            {
                problems.Add("UIResourceManager.SpriteData is not initialised yet.");
                return 0;
            }

            string moduleDir = ModuleHelper.GetModuleFullPath(VlachIds.ModuleId);
            if (string.IsNullOrEmpty(moduleDir))
            {
                problems.Add("Could not resolve module folder for '" + VlachIds.ModuleId + "'.");
                return 0;
            }

            string textureFolder = Path.GetFullPath(Path.Combine(moduleDir, AtlasRelativeFolder));
            string fullPath = Path.Combine(textureFolder, AtlasFileName);
            if (!File.Exists(fullPath))
            {
                problems.Add("Custom Vlach art atlas not found: " + fullPath);
                return 0;
            }

            EngineTextureAsset engineTexture = LoadEngineTexture(textureFolder, AtlasFileName, fullPath);
            if (engineTexture == null || !engineTexture.IsValid)
            {
                problems.Add("Engine failed to load custom Vlach art texture: " + fullPath);
                return 0;
            }

            engineTexture.SetTextureAsAlwaysValid();
            engineTexture.PreloadTexture(true);
            TwoDimTexture twoDimTexture = new TwoDimTexture(new EngineTexture(engineTexture));
            return RegisterCustomSprites(data, twoDimTexture, toCulture, problems);
        }

        /// <summary>
        /// Registers custom sprites backed by <paramref name="atlasTexture"/> inside
        /// <paramref name="data"/>. Separated from engine texture loading so offline tests can
        /// exercise the sprite-part/category wiring directly.
        /// </summary>
        public static int RegisterCustomSprites(SpriteData data, TwoDimTexture atlasTexture, string toCulture, List<string> problems)
        {
            if (data == null || atlasTexture == null)
            {
                return 0;
            }
            if (SpriteGenericCtor == null)
            {
                problems.Add("SpriteGeneric constructor not found.");
                return 0;
            }

            SpriteCategory category = new SpriteCategory(CustomCategoryName, 1, true);
            category.SheetSizes = new Vec2i[] { new Vec2i(AtlasWidth, AtlasHeight) };

            List<TwoDimTexture> sheets = category.SpriteSheets;
            if (sheets == null)
            {
                sheets = new List<TwoDimTexture>();
                if (!SetNonPublicProperty(category, "SpriteSheets", sheets))
                {
                    problems.Add("Could not assign SpriteCategory.SpriteSheets.");
                    return 0;
                }
            }
            sheets.Clear();
            sheets.Add(atlasTexture);

            if (!SetNonPublicProperty(category, "IsLoaded", true))
            {
                problems.Add("Could not mark custom SpriteCategory as loaded.");
                return 0;
            }

            data.SpriteCategories[CustomCategoryName] = category;

            int registered = 0;
            registered += RegisterSprite(data, category, SpritePrefix + toCulture, 960, 0, 366, 668);
            registered += RegisterSprite(data, category, SpritePrefix + toCulture + "_1", 1344, 0, 16, 16);
            registered += RegisterSprite(data, category, SpritePrefix + toCulture + "_2", 1344, 0, 16, 16);
            registered += RegisterSprite(data, category, SpritePrefix + toCulture + "_3", 1344, 0, 16, 16);
            registered += RegisterSprite(data, category, SpritePrefix + toCulture + "_4", 0, 0, 952, 876);
            return registered;
        }

        /// <summary>
        /// Copies style <paramref name="fromStyle"/> to <paramref name="toStyle"/> on every culture
        /// brush, and points the copied style's Default layer at the matching <paramref name="toStyle"/>
        /// sprite when present in <see cref="UIResourceManager.SpriteData"/>. Idempotent.
        /// </summary>
        public static int Apply(string fromStyle, string toStyle, List<string> problems)
        {
            BrushFactory factory = UIResourceManager.BrushFactory;
            if (factory == null)
            {
                problems.Add("UIResourceManager.BrushFactory is not initialised yet.");
                return 0;
            }
            return Apply(factory, UIResourceManager.SpriteData, fromStyle, toStyle, problems);
        }

        /// <summary>Overload accepting explicit <paramref name="factory"/> and <paramref name="spriteData"/>.</summary>
        public static int Apply(BrushFactory factory, SpriteData spriteData, string fromStyle, string toStyle, List<string> problems)
        {
            int added = 0;
            for (int i = 0; i < BrushNames.Length; i++)
            {
                string brushName = BrushNames[i];
                Brush brush = factory.GetBrush(brushName);
                if (brush == null || brush.Name != brushName)
                {
                    problems.Add("Brush '" + brushName + "' not found (is AD1259 enabled?).");
                    continue;
                }
                if (HasStyle(brush, toStyle))
                {
                    continue;
                }
                if (!HasStyle(brush, fromStyle))
                {
                    problems.Add("Brush '" + brushName + "' has no '" + fromStyle + "' style to copy.");
                    continue;
                }
                Style copy = CopyStyle(brush, fromStyle, toStyle);
                AssignStyleSprite(copy, spriteData, SpritePrefix + toStyle + "_" + (i + 1));
                added++;
            }
            return added;
        }

        /// <summary>
        /// Adds a copy of style <paramref name="fromStyle"/> named <paramref name="toStyle"/> to
        /// <paramref name="brush"/>. The brush must have <paramref name="fromStyle"/>.
        /// </summary>
        public static Style CopyStyle(Brush brush, string fromStyle, string toStyle)
        {
            Style source = brush.GetStyle(fromStyle);

            // Same construction the brush loader uses: a style holds one layer per brush layer.
            var copy = new Style(brush.Layers);
            // DefaultStyle must be set before FillFrom: Style's property setters compare against
            // the current value, and an unset property reads through to DefaultStyle.
            copy.DefaultStyle = brush.DefaultStyle;
            copy.FillFrom(source);
            copy.Name = toStyle;
            brush.AddStyle(copy);
            return copy;
        }

        /// <summary>
        /// Assigns <paramref name="spriteName"/> to the style's <c>Default</c> layer when that
        /// sprite exists in <paramref name="spriteData"/>.
        /// </summary>
        public static bool AssignStyleSprite(Style style, SpriteData spriteData, string spriteName)
        {
            if (style == null || spriteData == null || string.IsNullOrEmpty(spriteName))
            {
                return false;
            }
            Sprite sprite;
            if (!spriteData.Sprites.TryGetValue(spriteName, out sprite) || sprite == null)
            {
                return false;
            }
            StyleLayer layer = style.GetLayer("Default");
            if (layer == null)
            {
                return false;
            }
            layer.Sprite = sprite;
            return true;
        }

        /// <summary>
        /// Registers the template culture's sprites as fallback aliases for any missing
        /// <c>CharacterCreation\Culture\{toCulture}*</c> sprite names.
        /// </summary>
        public static int ApplySprites(string fromCulture, string toCulture, List<string> problems)
        {
            SpriteData data = UIResourceManager.SpriteData;
            if (data == null)
            {
                problems.Add("UIResourceManager.SpriteData is not initialised yet.");
                return 0;
            }
            return AddSpriteAliases(data, fromCulture, toCulture, problems);
        }

        /// <summary>
        /// Adds <c>CharacterCreation\Culture\{toCulture}{suffix}</c> as an alias of the
        /// <c>{fromCulture}{suffix}</c> sprite for each suffix not already present. Idempotent.
        /// </summary>
        public static int AddSpriteAliases(SpriteData data, string fromCulture, string toCulture, List<string> problems)
        {
            int added = 0;
            foreach (string suffix in SpriteSuffixes)
            {
                string toName = SpritePrefix + toCulture + suffix;
                if (data.Sprites.ContainsKey(toName))
                {
                    continue;
                }
                string fromName = SpritePrefix + fromCulture + suffix;
                Sprite source;
                if (!data.Sprites.TryGetValue(fromName, out source) || source == null)
                {
                    problems.Add("Sprite '" + fromName + "' not found (is AD1259 enabled?).");
                    continue;
                }
                data.Sprites[toName] = source;
                added++;
            }
            return added;
        }

        private static EngineTextureAsset LoadEngineTexture(string folder, string fileName, string fullPath)
        {
            try
            {
                EngineTextureAsset tex = EngineTextureAsset.LoadTextureFromPath(fileName, folder);
                if (tex != null && tex.IsValid)
                {
                    return tex;
                }
            }
            catch
            {
                // Fall through to CreateFromMemory below.
            }

            try
            {
                byte[] bytes = File.ReadAllBytes(fullPath);
                EngineTextureAsset tex = EngineTextureAsset.CreateFromMemory(bytes);
                if (tex != null && tex.IsValid)
                {
                    return tex;
                }
            }
            catch
            {
                return null;
            }
            return null;
        }

        private static readonly ConstructorInfo SpriteGenericCtor = typeof(SpriteGeneric).GetConstructor(
            new Type[] { typeof(string), typeof(SpritePart), typeof(SpriteNinePatchParameters).MakeByRefType() });

        private static int RegisterSprite(SpriteData data, SpriteCategory category, string name, int x, int y, int width, int height)
        {
            if (SpriteGenericCtor == null)
            {
                return 0;
            }
            SpritePart part = new SpritePart(name, category, width, height);
            part.SheetID = 1;
            part.SheetX = x;
            part.SheetY = y;
            part.UpdateInitValues();

            SpriteNinePatchParameters ninePatch = SpriteNinePatchParameters.Empty;
            SpriteGeneric sprite = (SpriteGeneric)SpriteGenericCtor.Invoke(new object[] { name, part, ninePatch });

            data.SpriteParts[name] = part;
            data.Sprites[name] = sprite;
            return 1;
        }

        private static bool SetNonPublicProperty(object target, string propertyName, object value)
        {
            PropertyInfo prop = target.GetType().GetProperty(propertyName, BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic);
            if (prop != null && prop.CanWrite)
            {
                MethodInfo setter = prop.GetSetMethod(true);
                if (setter != null)
                {
                    setter.Invoke(target, new object[] { value });
                    return true;
                }
            }
            FieldInfo backing = target.GetType().GetField("<" + propertyName + ">k__BackingField", BindingFlags.Instance | BindingFlags.NonPublic);
            if (backing != null)
            {
                backing.SetValue(target, value);
                return true;
            }
            return false;
        }

        private static bool HasStyle(Brush brush, string styleName)
        {
            foreach (Style style in brush.Styles)
            {
                if (style.Name == styleName)
                {
                    return true;
                }
            }
            return false;
        }
    }
}
