import Toybox.Lang;
import Toybox.Weather;

typedef GlyphLayer as [String, Number];

module WeatherGlyphs {
    function layersFor(condition as Number) as Array<GlyphLayer> {
        switch (condition) {
            case Weather.CONDITION_CLEAR:
            case Weather.CONDITION_MOSTLY_CLEAR:
            case Weather.CONDITION_FAIR:
                return [[Glyph.SUN, Palette.AMBER]] as Array<GlyphLayer>;
            case Weather.CONDITION_PARTLY_CLOUDY:
            case Weather.CONDITION_PARTLY_CLEAR:
            case Weather.CONDITION_THIN_CLOUDS:
                return [[Glyph.SUN_BEHIND_CLOUD, Palette.AMBER], [Glyph.CLOUD_OVER_SUN, Palette.CLOUD]] as Array<GlyphLayer>;
            case Weather.CONDITION_MOSTLY_CLOUDY:
            case Weather.CONDITION_CLOUDY:
                return [[Glyph.CLOUD, Palette.CLOUD]] as Array<GlyphLayer>;
            case Weather.CONDITION_WINDY:
            case Weather.CONDITION_SQUALL:
            case Weather.CONDITION_TORNADO:
            case Weather.CONDITION_HURRICANE:
            case Weather.CONDITION_TROPICAL_STORM:
                return [[Glyph.WIND, Palette.CLOUD]] as Array<GlyphLayer>;
            case Weather.CONDITION_FOG:
            case Weather.CONDITION_HAZY:
            case Weather.CONDITION_HAZE:
            case Weather.CONDITION_MIST:
            case Weather.CONDITION_DUST:
            case Weather.CONDITION_SMOKE:
            case Weather.CONDITION_SAND:
            case Weather.CONDITION_SANDSTORM:
            case Weather.CONDITION_VOLCANIC_ASH:
                return [[Glyph.FOG, Palette.CLOUD]] as Array<GlyphLayer>;
            case Weather.CONDITION_THUNDERSTORMS:
            case Weather.CONDITION_SCATTERED_THUNDERSTORMS:
            case Weather.CONDITION_CHANCE_OF_THUNDERSTORMS:
                return [[Glyph.RAIN_CLOUD, Palette.CLOUD], [Glyph.LIGHTNING, Palette.AMBER]] as Array<GlyphLayer>;
            case Weather.CONDITION_SNOW:
            case Weather.CONDITION_LIGHT_SNOW:
            case Weather.CONDITION_HEAVY_SNOW:
            case Weather.CONDITION_CHANCE_OF_SNOW:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_SNOW:
            case Weather.CONDITION_FLURRIES:
            case Weather.CONDITION_ICE_SNOW:
            case Weather.CONDITION_ICE:
                return [[Glyph.RAIN_CLOUD, Palette.CLOUD], [Glyph.SNOW, Palette.WHITE]] as Array<GlyphLayer>;
            case Weather.CONDITION_UNKNOWN:
                return [[Glyph.CLOUD, Palette.GREY]] as Array<GlyphLayer>;
            default:
                return [[Glyph.RAIN_CLOUD, Palette.CLOUD], [Glyph.RAIN, Palette.BLUE]] as Array<GlyphLayer>;
        }
    }
}
