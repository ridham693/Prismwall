import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';

class WallpaperCatalog {
  WallpaperCatalog._();

  /// 12 bespoke generated 9:16 artworks bundled locally in assets/wallpapers/.
  static const List<WallpaperItem> featuredArtworks = [
    WallpaperItem(
      id: 'min_arch',
      title: 'Travertine Arch',
      subtitle: 'Sunlit concrete geometry',
      category: WallpaperCategory.minimalist,
      tones: [ColorTone.warm, ColorTone.neutral],
      palette: [Color(0xFFE7DCCA), Color(0xFFC89179), Color(0xFF8C6B54), Color(0xFF3E352E)],
      setId: 'set_quiet_arch',
      isLightTop: true,
      description:
          'Crisp morning light across carved travertine and terracotta plaster with a calm upper expanse framed for lock-screen clocks.',
      assetPath: 'assets/wallpapers/wall_min_arch.jpg',
      artist: 'Atelier Form',
      aspectRatio: 0.60,
      isFeatured: true,
    ),
    WallpaperItem(
      id: 'anime_torii',
      title: 'Moonlit Torii',
      subtitle: 'Starry lake shrine',
      category: WallpaperCategory.anime,
      tones: [ColorTone.cool, ColorTone.dark],
      palette: [Color(0xFF102138), Color(0xFF314D6A), Color(0xFFBA523E), Color(0xFF8FA79A)],
      setId: 'set_studio_anime',
      isLightTop: false,
      description:
          'A quiet vermilion gate mirrored in still alpine water under drifting fireflies and a crescent moon sky.',
      assetPath: 'assets/wallpapers/wall_anime_torii.jpg',
      artist: 'Sora Studio',
      aspectRatio: 0.58,
      isFeatured: true,
    ),
    WallpaperItem(
      id: 'abs_liquid',
      title: 'Obsidian Gold',
      subtitle: 'Brushed ceramic fold',
      category: WallpaperCategory.abstract3d,
      tones: [ColorTone.dark, ColorTone.warm],
      palette: [Color(0xFF161719), Color(0xFF343538), Color(0xFFC7A876), Color(0xFF9EA0A3)],
      setId: 'set_optical_glass',
      isLightTop: false,
      description:
          'Sculptural folds of matte obsidian ceramic threaded with a brushed champagne ribbon and softbox rim highlights.',
      assetPath: 'assets/wallpapers/wall_abs_liquid.jpg',
      artist: 'Kinetik 3D',
      aspectRatio: 0.62,
      isFeatured: true,
    ),
    WallpaperItem(
      id: 'amoled_prism',
      title: 'Spectral Prism',
      subtitle: 'True OLED pitch black',
      category: WallpaperCategory.amoled,
      tones: [ColorTone.dark, ColorTone.cool],
      palette: [Color(0xFF000000), Color(0xFF1B2429), Color(0xFF4FD1C5), Color(0xFFE7A95A)],
      setId: 'set_midnight_neon',
      isLightTop: false,
      description:
          'Pure #000000 upper canvas engineered for OLED efficiency with a razor-sharp crystal prism splitting warm and cyan rays.',
      assetPath: 'assets/wallpapers/wall_amoled_prism.jpg',
      artist: 'Mono Labs',
      aspectRatio: 0.58,
    ),
    WallpaperItem(
      id: 'abs_glass',
      title: 'Fluted Glass',
      subtitle: 'Refracted studio ribbon',
      category: WallpaperCategory.abstract3d,
      tones: [ColorTone.neutral, ColorTone.cool],
      palette: [Color(0xFFE2E6E6), Color(0xFFB5C7CA), Color(0xFFE3D5CA), Color(0xFF7D8B8E)],
      setId: 'set_optical_glass',
      isLightTop: true,
      description:
          'Translucent fluted glass ribbons and pearls suspended over matte alabaster with gentle mint and peach caustics.',
      assetPath: 'assets/wallpapers/wall_abs_glass.jpg',
      artist: 'Kinetik 3D',
      aspectRatio: 0.66,
    ),
    WallpaperItem(
      id: 'anime_train',
      title: 'Coastal Crossing',
      subtitle: 'Golden hour cumulus',
      category: WallpaperCategory.anime,
      tones: [ColorTone.warm, ColorTone.cool],
      palette: [Color(0xFF536F99), Color(0xFFE9BA96), Color(0xFF5C6B5E), Color(0xFF282D34)],
      setId: 'set_studio_anime',
      isLightTop: false,
      description:
          'A breezy railway crossing overlooking the Pacific at twilight as sunlit clouds fade into calm evening blue.',
      assetPath: 'assets/wallpapers/wall_anime_train.jpg',
      artist: 'Sora Studio',
      aspectRatio: 0.60,
    ),
    WallpaperItem(
      id: 'min_horizon',
      title: 'Horizon Study',
      subtitle: 'Bauhaus paper print',
      category: WallpaperCategory.minimalist,
      tones: [ColorTone.neutral, ColorTone.cool],
      palette: [Color(0xFFF1ECE1), Color(0xFF3E596F), Color(0xFFBE8D43), Color(0xFF1F2124)],
      setId: 'set_quiet_arch',
      isLightTop: true,
      description:
          'Balanced geometric semicircle, ink arc, and muted ochre horizon printed onto warm cotton art paper grain.',
      assetPath: 'assets/wallpapers/wall_min_horizon.jpg',
      artist: 'Atelier Form',
      aspectRatio: 0.68,
    ),
    WallpaperItem(
      id: 'amoled_cyber',
      title: 'Neon Canal',
      subtitle: 'Rain-slicked midnight',
      category: WallpaperCategory.amoled,
      tones: [ColorTone.dark, ColorTone.cool],
      palette: [Color(0xFF0A1014), Color(0xFF26333A), Color(0xFF4CD2D6), Color(0xFFDF6F57)],
      setId: 'set_midnight_neon',
      isLightTop: false,
      description:
          'Moody architectural cyan and coral reflections rippling through a quiet Tokyo alley beneath deep midnight mist.',
      assetPath: 'assets/wallpapers/wall_amoled_cyber.jpg',
      artist: 'Nightline',
      aspectRatio: 0.60,
    ),
    WallpaperItem(
      id: 'nature_alpine',
      title: 'Alpine Dawn',
      subtitle: 'Mirror lake serenity',
      category: WallpaperCategory.nature,
      tones: [ColorTone.cool, ColorTone.neutral],
      palette: [Color(0xFFBFC8D1), Color(0xFFE7D3CC), Color(0xFF5A6562), Color(0xFF2A312F)],
      setId: 'set_dawn_horizons',
      isLightTop: true,
      description:
          'First blush light grazing snow-dusted granite peaks above an unrippled mountain basin with soft open sky.',
      assetPath: 'assets/wallpapers/wall_nature_alpine.jpg',
      artist: 'North Archive',
      aspectRatio: 0.64,
    ),
    WallpaperItem(
      id: 'nature_dunes',
      title: 'Amber Dunes',
      subtitle: 'Twilight ridge lines',
      category: WallpaperCategory.nature,
      tones: [ColorTone.warm, ColorTone.cool],
      palette: [Color(0xFF98A3B5), Color(0xFFD59062), Color(0xFF7B5749), Color(0xFF2B2C32)],
      setId: 'set_dawn_horizons',
      isLightTop: true,
      description:
          'Sculptural Namib curves sliced cleanly by late golden light against cool indigo shadows and quiet dusk air.',
      assetPath: 'assets/wallpapers/wall_nature_dunes.jpg',
      artist: 'North Archive',
      aspectRatio: 0.60,
    ),
    WallpaperItem(
      id: 'bot_monstera',
      title: 'Limewash Leaf',
      subtitle: 'Morning eucalyptus shadow',
      category: WallpaperCategory.botanical,
      tones: [ColorTone.neutral, ColorTone.emerald],
      palette: [Color(0xFFE0DAD0), Color(0xFFC4BDB0), Color(0xFF839383), Color(0xFF58534B)],
      setId: 'set_living_calm',
      isLightTop: true,
      description:
          'Filtered daylight casting soft monstera and eucalyptus silhouettes across hand-troweled ivory limewash plaster.',
      assetPath: 'assets/wallpapers/wall_bot_monstera.jpg',
      artist: 'Flora Press',
      aspectRatio: 0.66,
    ),
    WallpaperItem(
      id: 'bot_fern',
      title: 'Dewdrop Fern',
      subtitle: 'Misty forest macro',
      category: WallpaperCategory.botanical,
      tones: [ColorTone.emerald, ColorTone.dark],
      palette: [Color(0xFF152A27), Color(0xFF2C4D43), Color(0xFF588164), Color(0xFF9BB4AD)],
      setId: 'set_living_calm',
      isLightTop: false,
      description:
          'Macro dew pearls clinging to emerald woodland ferns beneath calm pine-green bokeh and drifting morning fog.',
      assetPath: 'assets/wallpapers/wall_bot_fern.jpg',
      artist: 'Flora Press',
      aspectRatio: 0.60,
    ),
    // 10 distinct copyright-free / Public Domain / CC-licensed photography wallpapers
    WallpaperItem(
      id: 'web_nebula_pillars',
      title: 'Pillars of Creation',
      subtitle: 'Hubble deep space nebula',
      category: WallpaperCategory.amoled,
      tones: [ColorTone.dark, ColorTone.warm],
      palette: [Color(0xFF554B52), Color(0xFF5C5E62), Color(0xFF697C82), Color(0xFF482A2B)],
      setId: 'set_night_cosmos',
      isLightTop: false,
      description:
          'Iconic Hubble Space Telescope capture of interstellar gas pillars. Public Domain via NASA, ESA & STScI (Wikimedia Commons).',
      assetPath: 'assets/wallpapers/web_nebula_pillars.jpg',
      artist: 'NASA / ESA / STScI',
      resolution: '720 × 1280',
      aspectRatio: 0.58,
      isFeatured: true,
    ),
    WallpaperItem(
      id: 'web_aurora_brastad',
      title: 'Brastad Aurora',
      subtitle: 'Vertical northern lights pillar',
      category: WallpaperCategory.nature,
      tones: [ColorTone.dark, ColorTone.emerald],
      palette: [Color(0xFF12031F), Color(0xFF462348), Color(0xFF2E0948), Color(0xFF7D6E78)],
      setId: 'set_night_cosmos',
      isLightTop: false,
      description:
          'Rare multicolored vertical aurora borealis column above Brastad, Sweden. Licensed CC BY-SA 4.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_aurora_brastad.jpg',
      artist: 'W.carter · CC BY-SA',
      resolution: '720 × 1280',
      aspectRatio: 0.60,
      isFeatured: true,
    ),
    WallpaperItem(
      id: 'web_milky_way',
      title: 'Perseids Ridge',
      subtitle: 'Vertical Milky Way panorama',
      category: WallpaperCategory.nature,
      tones: [ColorTone.dark, ColorTone.cool],
      palette: [Color(0xFF4A6783), Color(0xFF060B08), Color(0xFF6D85A2), Color(0xFF364D61)],
      setId: 'set_night_cosmos',
      isLightTop: false,
      description:
          'Star-dense Milky Way stretching cleanly above dark alpine pines at Oeschinensee. Licensed CC BY-SA 4.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_milky_way.jpg',
      artist: 'Giles Laurent · CC',
      resolution: '720 × 1280',
      aspectRatio: 0.58,
    ),
    WallpaperItem(
      id: 'web_basalt_beach',
      title: 'Basalt Shore',
      subtitle: 'Iceland black sand minimalism',
      category: WallpaperCategory.minimalist,
      tones: [ColorTone.neutral, ColorTone.dark],
      palette: [Color(0xFFECEEEE), Color(0xFF383538), Color(0xFF2B292D), Color(0xFF949498)],
      setId: 'set_world_sky',
      isLightTop: true,
      description:
          'Stark monochrome volcanic sea stacks rising from misty black basalt sand in Iceland. Licensed CC BY 2.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_basalt_beach.jpg',
      artist: 'David Whelan · CC BY',
      resolution: '720 × 1280',
      aspectRatio: 0.62,
    ),
    WallpaperItem(
      id: 'web_lavender_field',
      title: 'Valensole Dusk',
      subtitle: 'Lavender rows at golden sunset',
      category: WallpaperCategory.botanical,
      tones: [ColorTone.warm, ColorTone.neutral],
      palette: [Color(0xFF44343C), Color(0xFFC3AEA4), Color(0xFF2E2529), Color(0xFF725C68)],
      setId: 'set_world_sky',
      isLightTop: true,
      description:
          'Fragrant Provence lavender rows leading toward a soft amber sunset horizon. Licensed CC BY-SA 4.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_lavender_field.jpg',
      artist: 'Nuno Alves · CC BY-SA',
      resolution: '720 × 1280',
      aspectRatio: 0.64,
    ),
    WallpaperItem(
      id: 'web_sakura_blossom',
      title: 'Sakura Tunnel',
      subtitle: 'Spring cherry blossom path',
      category: WallpaperCategory.botanical,
      tones: [ColorTone.warm, ColorTone.neutral],
      palette: [Color(0xFF8D8173), Color(0xFF7A6B63), Color(0xFF574F44), Color(0xFFB7B3A2)],
      setId: 'set_living_calm',
      isLightTop: true,
      description:
          'Blooming pink cherry trees arching overhead along a quiet spring walkway. Licensed CC BY-SA 4.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_sakura_blossom.jpg',
      artist: 'Wikimedia · CC BY-SA',
      resolution: '720 × 1280',
      aspectRatio: 0.60,
    ),
    WallpaperItem(
      id: 'web_spiral_stairs',
      title: 'Castle Helix',
      subtitle: 'Historic stone spiral staircase',
      category: WallpaperCategory.minimalist,
      tones: [ColorTone.dark, ColorTone.warm],
      palette: [Color(0xFF2F261E), Color(0xFF0B0B0B), Color(0xFF191613), Color(0xFF7F786E)],
      setId: 'set_quiet_arch',
      isLightTop: false,
      description:
          'Dramatic chiaroscuro geometry winding down the stone tower stairs of Cēsis Castle. Free license via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_spiral_stairs.jpg',
      artist: 'Wikimedia Commons',
      resolution: '720 × 1280',
      aspectRatio: 0.62,
    ),
    WallpaperItem(
      id: 'web_ocean_aerial',
      title: 'Le Morne Coast',
      subtitle: 'Aerial turquoise lagoon',
      category: WallpaperCategory.nature,
      tones: [ColorTone.cool, ColorTone.neutral],
      palette: [Color(0xFFE8E0D9), Color(0xFF98C2E8), Color(0xFF919793), Color(0xFF578DA6)],
      setId: 'set_world_sky',
      isLightTop: true,
      description:
          'Sweeping coastal drone view of bright turquoise waters meeting ivory sand in Mauritius. Licensed CC BY 2.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_ocean_aerial.jpg',
      artist: 'dronepicr · CC BY 2.0',
      resolution: '720 × 1280',
      aspectRatio: 0.64,
    ),
    WallpaperItem(
      id: 'web_cappadocia_balloons',
      title: 'Cappadocia Rise',
      subtitle: 'Morning balloons over valleys',
      category: WallpaperCategory.nature,
      tones: [ColorTone.cool, ColorTone.warm],
      palette: [Color(0xFFAEE1FA), Color(0xFF413F36), Color(0xFF91ADC8), Color(0xFF716B60)],
      setId: 'set_world_sky',
      isLightTop: true,
      description:
          'Hot air balloons drifting through pale blue sunrise skies above sculpted valleys in Turkey. Quality Image via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_cappadocia_balloons.jpg',
      artist: 'Wikimedia Commons',
      resolution: '720 × 1280',
      aspectRatio: 0.60,
    ),
    WallpaperItem(
      id: 'web_skogafoss',
      title: 'Skógafoss Mist',
      subtitle: 'Iceland waterfall minimalism',
      category: WallpaperCategory.nature,
      tones: [ColorTone.neutral, ColorTone.emerald],
      palette: [Color(0xFFF3F5F9), Color(0xFF707240), Color(0xFF40492B), Color(0xFFB9B9A0)],
      setId: 'set_world_sky',
      isLightTop: true,
      description:
          'Calm pale sky framing the dramatic Skógafoss cascade and mossy cliffs in Iceland. CC0 / Unsplash archive via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_skogafoss.jpg',
      artist: 'Wikimedia / CC0',
      resolution: '720 × 1280',
      aspectRatio: 0.62,
    ),
    // 8 additional copyright-free / Public Domain / CC-licensed wallpapers in distinct styles
    WallpaperItem(
      id: 'web_soap_bubble',
      title: 'Iridescent Sphere',
      subtitle: 'Macro oil-film rainbow on OLED',
      category: WallpaperCategory.abstract3d,
      tones: [ColorTone.dark, ColorTone.cool],
      palette: [Color(0xFF05070A), Color(0xFF2896E8), Color(0xFFF7C948), Color(0xFFE04848)],
      setId: 'set_elemental',
      isLightTop: false,
      description:
          'Microscopic lipid islands gleaming with rainbow interference colors on pitch-black background. Licensed CC BY 4.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_soap_bubble.jpg',
      artist: 'KarlGaff · CC BY 4.0',
      resolution: '720 × 1280',
      aspectRatio: 0.58,
      isFeatured: true,
    ),
    WallpaperItem(
      id: 'web_taj_sunrise',
      title: 'Taj First Light',
      subtitle: 'Archway framed marble monument',
      category: WallpaperCategory.minimalist,
      tones: [ColorTone.warm, ColorTone.dark],
      palette: [Color(0xFF1D1612), Color(0xFF7D5C3E), Color(0xFFD6B485), Color(0xFF4A3829)],
      setId: 'set_fine_art',
      isLightTop: false,
      description:
          'Symmetrical sandstone archway framing the Taj Mahal bathed in warm golden dawn light, Agra. Licensed CC BY 4.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_taj_sunrise.jpg',
      artist: 'Philip Nalangan · CC BY 4.0',
      resolution: '720 × 1280',
      aspectRatio: 0.60,
      isFeatured: true,
    ),
    WallpaperItem(
      id: 'web_antelope_canyon',
      title: 'Sandstone Wave',
      subtitle: 'Lower Antelope slot canyon',
      category: WallpaperCategory.nature,
      tones: [ColorTone.warm, ColorTone.neutral],
      palette: [Color(0xFF624C56), Color(0xFFB56E5C), Color(0xFFD8D6E0), Color(0xFF432828)],
      setId: 'set_world_sky',
      isLightTop: false,
      description:
          'Fluid terracotta curves of Lower Antelope Canyon opening upward into pale desert sky. Licensed CC BY-SA 4.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_antelope_canyon.jpg',
      artist: 'Pietz · CC BY-SA 4.0',
      resolution: '720 × 1280',
      aspectRatio: 0.58,
    ),
    WallpaperItem(
      id: 'web_solar_eclipse',
      title: 'Corona Eclipse',
      subtitle: 'Monochrome solar totality',
      category: WallpaperCategory.amoled,
      tones: [ColorTone.dark, ColorTone.neutral],
      palette: [Color(0xFF0A0B0E), Color(0xFF595A5E), Color(0xFFC2C6CC), Color(0xFF282A2E)],
      setId: 'set_elemental',
      isLightTop: false,
      description:
          'Razor-sharp lunar silhouette radiating fine silver corona streamers during a total solar eclipse. Licensed CC BY-SA 4.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_solar_eclipse.jpg',
      artist: 'Michael S Adler · CC BY-SA',
      resolution: '720 × 1280',
      aspectRatio: 0.60,
    ),
    WallpaperItem(
      id: 'web_hiroshige_rain',
      title: 'Edo Bridge Rain',
      subtitle: '1857 ukiyo-e woodblock print',
      category: WallpaperCategory.anime,
      tones: [ColorTone.cool, ColorTone.warm],
      palette: [Color(0xFF39596E), Color(0xFF7B939B), Color(0xFFD6CEB8), Color(0xFFA94432)],
      setId: 'set_fine_art',
      isLightTop: false,
      description:
          'Sudden Shower over Shin-Ōhashi Bridge and Atake by Utagawa Hiroshige (1857). Public Domain via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_hiroshige_rain.jpg',
      artist: 'Hiroshige · Public Domain',
      resolution: '720 × 1280',
      aspectRatio: 0.62,
    ),
    WallpaperItem(
      id: 'web_monet_lilies',
      title: 'Water Lily Pond',
      subtitle: 'Impressionist oil painting',
      category: WallpaperCategory.botanical,
      tones: [ColorTone.emerald, ColorTone.cool],
      palette: [Color(0xFF5E6963), Color(0xFF7E8885), Color(0xFFD2D8D3), Color(0xFF9E8A98)],
      setId: 'set_fine_art',
      isLightTop: false,
      description:
          'Pond with Water Lilies painted by Claude Monet — lush atmospheric brushwork mirroring sky and blossoms. Public Domain via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_monet_lilies.jpg',
      artist: 'Claude Monet · Public Domain',
      resolution: '720 × 1280',
      aspectRatio: 0.64,
    ),
    WallpaperItem(
      id: 'web_tokyo_night',
      title: 'Ueno Midnight',
      subtitle: 'Tokyo neon alley streetscape',
      category: WallpaperCategory.amoled,
      tones: [ColorTone.dark, ColorTone.warm],
      palette: [Color(0xFF0E1318), Color(0xFFE0642C), Color(0xFF2FA3A8), Color(0xFF303D3F)],
      setId: 'set_midnight_neon',
      isLightTop: false,
      description:
          'Glowing amber and teal signs lining Ameya-Yokocho shopping street after dark in Ueno, Tokyo. Licensed CC0 Public Domain via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_tokyo_night.jpg',
      artist: 'DLKR · CC0',
      resolution: '720 × 1280',
      aspectRatio: 0.60,
    ),
    WallpaperItem(
      id: 'web_stromboli_lava',
      title: 'Night Eruption',
      subtitle: 'Volcanic molten arcs',
      category: WallpaperCategory.amoled,
      tones: [ColorTone.dark, ColorTone.warm],
      palette: [Color(0xFF140606), Color(0xFF8C1414), Color(0xFFD55027), Color(0xFFFFB240)],
      setId: 'set_elemental',
      isLightTop: false,
      description:
          'Fiery volcanic eruption spraying glowing lava arcs against a dark nocturnal sky on Stromboli Island. Licensed CC BY-SA 3.0 via Wikimedia Commons.',
      assetPath: 'assets/wallpapers/web_stromboli_lava.jpg',
      artist: 'Wolfgang Beyer · CC BY-SA',
      resolution: '720 × 1280',
      aspectRatio: 0.58,
    ),
  ];

  static const List<List<Color>> studioPalettes = [
    [Color(0xFF0E1116), Color(0xFF284354), Color(0xFFDAB988), Color(0xFFF3EFE8)],
    [Color(0xFF0A1412), Color(0xFF1E443B), Color(0xFF7CB49B), Color(0xFFE7F0EA)],
    [Color(0xFFF4EFE6), Color(0xFFDFC7AE), Color(0xFFB85D43), Color(0xFF2D2A26)],
    [Color(0xFF050608), Color(0xFF142A32), Color(0xFF4FD1C5), Color(0xFFE07D5C)],
    [Color(0xFF1B1917), Color(0xFF56473C), Color(0xFFC98A5B), Color(0xFFF1E6D6)],
    [Color(0xFFEAF0F2), Color(0xFF9EB5C1), Color(0xFF3E596F), Color(0xFF18222B)],
  ];

  static const List<(String, List<Color>, ColorTone, bool)> _packPalettes = [
    ('Obsidian Gold', [Color(0xFF0B0C0E), Color(0xFF25282F), Color(0xFFD9B882), Color(0xFFF4EFE6)], ColorTone.dark, false),
    ('Glacier OLED', [Color(0xFF000000), Color(0xFF0F262C), Color(0xFF4FD1C5), Color(0xFFE6F8F6)], ColorTone.dark, false),
    ('Paper Sand', [Color(0xFFF5F1EA), Color(0xFFDCC8B0), Color(0xFFB85D43), Color(0xFF2C2723)], ColorTone.neutral, true),
    ('Sage Mist', [Color(0xFF0F1815), Color(0xFF244339), Color(0xFF8CC0A6), Color(0xFFEAF3EE)], ColorTone.emerald, false),
    ('Alpine Slate', [Color(0xFFE9EEF2), Color(0xFF9CB2C0), Color(0xFF3F5B70), Color(0xFF18232C)], ColorTone.cool, true),
    ('Amber Dusk', [Color(0xFF1B1615), Color(0xFF6B3E2E), Color(0xFFD88B57), Color(0xFFF7E4CC)], ColorTone.warm, false),
    ('Nordic Sky', [Color(0xFF0E1A2A), Color(0xFF284B6E), Color(0xFF7CA7C9), Color(0xFFE8F1F8)], ColorTone.cool, false),
    ('Clay Studio', [Color(0xFFF0E4D8), Color(0xFFD6A88D), Color(0xFF9C5440), Color(0xFF312622)], ColorTone.warm, true),
    ('Deep Pine', [Color(0xFF07110E), Color(0xFF1B3A30), Color(0xFF5C9476), Color(0xFFD8ECE1)], ColorTone.emerald, false),
    ('Midnight Coral', [Color(0xFF090B10), Color(0xFF1E2D3D), Color(0xFFE07A64), Color(0xFFF5D8CA)], ColorTone.dark, false),
    ('Linen Calm', [Color(0xFFF4F2EC), Color(0xFFD5D2C7), Color(0xFF6F7D72), Color(0xFF2A2D2A)], ColorTone.neutral, true),
    ('Steel Horizon', [Color(0xFF10141A), Color(0xFF2E3B4A), Color(0xFF82A0BA), Color(0xFFE6EEF4)], ColorTone.cool, false),
    ('Terracotta Sun', [Color(0xFF221410), Color(0xFF8F4531), Color(0xFFE5A26E), Color(0xFFFCEBD8)], ColorTone.warm, false),
    ('Olive Paper', [Color(0xFFECEAE1), Color(0xFFB5BC9C), Color(0xFF5F6E4C), Color(0xFF23261E)], ColorTone.emerald, true),
    ('Void Ember', [Color(0xFF000000), Color(0xFF281814), Color(0xFFDA7A4B), Color(0xFFF6D9BE)], ColorTone.dark, false),
    ('Rose Quartz', [Color(0xFFF5ECEA), Color(0xFFDAB7B0), Color(0xFF9E615E), Color(0xFF2E2223)], ColorTone.warm, true),
    ('Lagoon Dark', [Color(0xFF061519), Color(0xFF15424D), Color(0xFF47B3BE), Color(0xFFDDF5F7)], ColorTone.cool, false),
    ('Graphite Fog', [Color(0xFF141518), Color(0xFF33363E), Color(0xFF9096A2), Color(0xFFEAECEF)], ColorTone.dark, false),
    ('Desert Bloom', [Color(0xFFF2E6DA), Color(0xFFCFA27D), Color(0xFF8B5D4A), Color(0xFF2D211D)], ColorTone.warm, true),
    ('Emerald Night', [Color(0xFF050F0D), Color(0xFF113830), Color(0xFF46A684), Color(0xFFC9EFE1)], ColorTone.emerald, false),
    ('Ice Paper', [Color(0xFFEDF2F4), Color(0xFFBACCD4), Color(0xFF4C6E81), Color(0xFF1B272E)], ColorTone.neutral, true),
    ('Kyoto Dusk', [Color(0xFF10192A), Color(0xFF334966), Color(0xFFC96B54), Color(0xFFF2D4C0)], ColorTone.cool, false),
    ('Moss Stone', [Color(0xFF151C16), Color(0xFF364937), Color(0xFF88A37D), Color(0xFFE8EFE3)], ColorTone.emerald, false),
    ('Ochre Print', [Color(0xFFF4EFE4), Color(0xFFDCC188), Color(0xFFA86F33), Color(0xFF2A241E)], ColorTone.warm, true),
  ];

  static const List<String> _adjectives = [
    'Quiet', 'Velvet', 'Lunar', 'Solar', 'Misty', 'Nordic', 'Amber', 'Frosted',
    'Silent', 'Prism', 'Calm', 'Deep', 'Soft', 'Glass', 'Horizon', 'Drift',
    'Golden', 'Silver', 'Alpine', 'Coastal', 'Dusk', 'Dawn', 'Still', 'Warm',
    'Aero', 'Matte', 'Echo', 'Silk', 'Brushed', 'Cloud', 'Cedar', 'Dune',
    'Tidal', 'Pebble', 'Mono', 'Vapor',
  ];

  static const List<String> _nouns = [
    'Drift', 'Ridge', 'Aura', 'Fold', 'Beam', 'Tide', 'Frame', 'Glow',
    'Field', 'Arc', 'Plane', 'Mist', 'Crest', 'Veil', 'Study', 'Shade',
    'Sky', 'Wave', 'Stone', 'Pool', 'Path', 'Pulse', 'Leaf', 'Halo',
    'Ray', 'Echo', 'Form', 'Layer', 'Nocturne', 'Mirage',
  ];

  /// Lazily generated library of 1,080 lightweight procedural wallpapers
  /// + 12 bespoke generated artworks + 18 free-license web wallpapers = 1,110 total.
  static final List<WallpaperItem> wallpapers = _buildCatalog();

  static List<WallpaperItem> _buildCatalog() {
    final list = <WallpaperItem>[...featuredArtworks];

    const patterns = ProceduralPattern.values;
    const totalProcedural = 1080;

    for (var i = 0; i < totalProcedural; i++) {
      final palIdx = i % _packPalettes.length;
      final patIdx = (i ~/ _packPalettes.length + i) % patterns.length;
      final (palName, colors, tone, isLight) = _packPalettes[palIdx];
      final pattern = patterns[patIdx];
      final category = _categoryFor(pattern, tone);
      final adj = _adjectives[(i * 7 + palIdx) % _adjectives.length];
      final noun = _nouns[(i * 11 + patIdx) % _nouns.length];
      final numCode = (i + 1).toString().padLeft(4, '0');
      final grain = (0.06 + (i % 5) * 0.035);
      final seed = 1009 + i * 37;
      final ratio = const [0.58, 0.62, 0.66, 0.60, 0.64][i % 5];

      list.add(
        WallpaperItem(
          id: 'gen_$numCode',
          title: '$adj $noun',
          subtitle: '$palName · ${pattern.label}',
          category: category,
          tones: [tone],
          palette: colors,
          setId: _setForCategory(category),
          isLightTop: isLight,
          description:
              'Lightweight vector-rendered ${pattern.label.toLowerCase()} wallpaper in the $palName palette — rasterizes at crisp 1080×1920 with zero app bloat.',
          procedural: ProceduralWallpaperConfig(
            pattern: pattern,
            colors: colors,
            seed: seed,
            grain: grain,
          ),
          artist: 'PrismWall Engine',
          resolution: '1080 × 1920',
          aspectRatio: ratio,
        ),
      );
    }

    return List.unmodifiable(list);
  }

  static WallpaperCategory _categoryFor(ProceduralPattern p, ColorTone tone) {
    return switch (p) {
      ProceduralPattern.prismBeams => WallpaperCategory.amoled,
      ProceduralPattern.starfield => WallpaperCategory.anime,
      ProceduralPattern.botanicalLeaf => WallpaperCategory.botanical,
      ProceduralPattern.minimalArch ||
      ProceduralPattern.paperCollage =>
        WallpaperCategory.minimalist,
      ProceduralPattern.prismHorizon ||
      ProceduralPattern.topoContour =>
        WallpaperCategory.nature,
      ProceduralPattern.auroraCurtain =>
        tone == ColorTone.dark ? WallpaperCategory.amoled : WallpaperCategory.nature,
      ProceduralPattern.meshAura ||
      ProceduralPattern.silkWaves =>
        WallpaperCategory.abstract3d,
    };
  }

  static String _setForCategory(WallpaperCategory c) {
    return switch (c) {
      WallpaperCategory.minimalist => 'set_quiet_arch',
      WallpaperCategory.anime => 'set_studio_anime',
      WallpaperCategory.abstract3d => 'set_optical_glass',
      WallpaperCategory.amoled => 'set_midnight_neon',
      WallpaperCategory.nature => 'set_dawn_horizons',
      WallpaperCategory.botanical => 'set_living_calm',
      _ => 'set_quiet_arch',
    };
  }

  static const List<WallpaperSet> sets = [
    WallpaperSet(
      id: 'set_quiet_arch',
      title: 'Quiet Architecture',
      tagline: 'Warm plaster, shadow & print geometry',
      description:
          'Balanced minimalist compositions designed for clean icon layouts and warm-toned device setups.',
      category: WallpaperCategory.minimalist,
      wallpaperIds: ['min_arch', 'min_horizon', 'bot_monstera'],
      accent: Color(0xFFC89179),
    ),
    WallpaperSet(
      id: 'set_studio_anime',
      title: 'Studio Anime',
      tagline: 'Atmospheric skies & nocturnal shrines',
      description:
          'Hand-painted coastal light and tranquil Japanese twilight scenes with serene negative space above.',
      category: WallpaperCategory.anime,
      wallpaperIds: ['anime_torii', 'anime_train', 'nature_alpine'],
      accent: Color(0xFFBA523E),
    ),
    WallpaperSet(
      id: 'set_optical_glass',
      title: 'Optical Glass',
      tagline: 'Fluted refraction & obsidian gold',
      description:
          'Tactile 3D studio studies pairing frosted alabaster ribbons with brushed metallic obsidian folds.',
      category: WallpaperCategory.abstract3d,
      wallpaperIds: ['abs_liquid', 'abs_glass', 'amoled_prism'],
      accent: Color(0xFFC7A876),
    ),
    WallpaperSet(
      id: 'set_midnight_neon',
      title: 'Midnight OLED',
      tagline: 'Pitch-black depth & spectral accents',
      description:
          'Battery-friendly deep dark scenes engineered for crisp AMOLED contrast without visual clutter.',
      category: WallpaperCategory.amoled,
      wallpaperIds: ['amoled_prism', 'amoled_cyber', 'web_tokyo_night'],
      accent: Color(0xFF4FD1C5),
    ),
    WallpaperSet(
      id: 'set_dawn_horizons',
      title: 'Dawn Horizons',
      tagline: 'High alpine mist & sculpted desert',
      description:
          'Medium-format landscape photography capturing fleeting transitional light from rose dawn to indigo dusk.',
      category: WallpaperCategory.nature,
      wallpaperIds: ['nature_alpine', 'nature_dunes', 'anime_train'],
      accent: Color(0xFFD59062),
    ),
    WallpaperSet(
      id: 'set_living_calm',
      title: 'Living Calm',
      tagline: 'Organic shadows & misty emerald',
      description:
          'Restorative botanical textures shifting smoothly from bright sunlit plaster to deep quiet forest greens.',
      category: WallpaperCategory.botanical,
      wallpaperIds: ['bot_monstera', 'bot_fern', 'web_sakura_blossom'],
      accent: Color(0xFF6B9E82),
    ),
    WallpaperSet(
      id: 'set_night_cosmos',
      title: 'Night Cosmos',
      tagline: 'Nebulae, aurora pillars & Milky Way',
      description:
          'Public-domain NASA Hubble imagery and Creative Commons night-sky photography engineered for vivid OLED displays.',
      category: WallpaperCategory.amoled,
      wallpaperIds: ['web_nebula_pillars', 'web_aurora_brastad', 'web_milky_way'],
      accent: Color(0xFF7D6E9E),
    ),
    WallpaperSet(
      id: 'set_world_sky',
      title: 'World & Sky',
      tagline: 'Iceland coasts, canyons & balloons',
      description:
          'Real-world free-license travel photography spanning volcanic shores, turquoise lagoons, sandstone canyons, waterfalls, and sunrise skies.',
      category: WallpaperCategory.nature,
      wallpaperIds: ['web_ocean_aerial', 'web_antelope_canyon', 'web_cappadocia_balloons'],
      accent: Color(0xFF578DA6),
    ),
    WallpaperSet(
      id: 'set_fine_art',
      title: 'Fine Art Archive',
      tagline: 'Ukiyo-e, Monet & marble heritage',
      description:
          'Timeless Public Domain masterpieces and architectural photography spanning 1857 Japanese woodblocks, Impressionist oil, and golden dawn marble.',
      category: WallpaperCategory.minimalist,
      wallpaperIds: ['web_taj_sunrise', 'web_hiroshige_rain', 'web_monet_lilies'],
      accent: Color(0xFFD6B485),
    ),
    WallpaperSet(
      id: 'set_elemental',
      title: 'Elemental Contrast',
      tagline: 'Iridescent macro, lava & eclipse',
      description:
          'High-contrast free-license science and nature photography engineered to pop vividly on dark OLED displays.',
      category: WallpaperCategory.amoled,
      wallpaperIds: ['web_soap_bubble', 'web_stromboli_lava', 'web_solar_eclipse'],
      accent: Color(0xFFD55027),
    ),
  ];

  static WallpaperItem? byId(String id, [List<WallpaperItem> custom = const []]) {
    for (final item in custom) {
      if (item.id == id) return item;
    }
    for (final item in wallpapers) {
      if (item.id == id) return item;
    }
    return null;
  }

  static List<WallpaperItem> itemsForSet(WallpaperSet set) {
    return set.wallpaperIds
        .map((id) => byId(id))
        .whereType<WallpaperItem>()
        .toList(growable: false);
  }
}
