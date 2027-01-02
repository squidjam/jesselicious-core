Transform the **Jesselicious** Flutter app UI (`C:\Projects\jesselicious-core`) from its leftover muted GymMane styling into a joyful, bold, queer-inclusive **90s Neo-Brutalist / Memphis Arcade** aesthetic across **Light Mode**, **Dark Mode**, and **AMOLED Mode** — without breaking readability, contrast, or layout geometry.

---

### 1. Brand Vision, Fun & Queer Energy
Jesselicious is unapologetically playful, body-celebrating, and queer-inclusive — think **90s aerobics VHS + retro arcade + sticker-zine energy** rather than sterile "bro-gym dark grey" or muted brown-tan earth tones:
- **Joyful micro-feedback:** Celebrate every win (completing a set, hitting a streak, logging a meal) with bold color, 4-point sparkles, Memphis confetti accents (squiggles, zigzags, triangles), and upbeat copy/badges (`+10 XP`, streak flames, medal glows).
- **Queer-inclusive & care-first:** Normalize cycle-aware training and low-energy adjustments (`Period Care / Low Energy Swap`, mood check-ins) as proud first-class UI elements styled with warm marigold/lavender highlights — never hidden or clinical.
- **No GymMane leftovers:** Hunt down and replace any leftover warm-brown/tan/bronze colors (`#4A3528`, `#F7F0E7`, `#0C0B0A` in `pubspec.yaml`), bronze default heatmaps where brand accents fit better, and runner silhouettes on hero/loading cards (replace with our heart+lightning emblem or 90s geometric shapes).

---

### 2. Exact Color Palette (`lib/theme/app_colors.dart` -> `GymColors`)

Use these exact hex tokens consistently everywhere via `context.gc`:

| Token Role | Light Mode (`GymColors.light`) | Dark Mode (`GymColors.dark`) | AMOLED (`GymColors.amoled`) |
|---|---|---|---|
| **Canvas (`pageBg` / `bg`)** | `#FFFDF7` *(Crisp Paper)* | `#121218` *(Dark Charcoal)* | `#000000` *(Pure Black)* |
| **Raised Card (`bgRaised`)** | `#FFFFFF` *(Pure Card)* | `#1E1E28` *(Deep Plum-Slate)* | `#121218` |
| **Secondary Surface (`bgRaised2`)** | `#F3EEF8` *(Soft Lavender-Tint — replaces old GymMane `#F7F0E7` tan!)* | `#2A2A38` | `#1E1E28` |
| **Primary Ink / Outline (`border`)** | `#141414` *(Ink Black — replaces old `#4A3528` brown!)* | `#FFFDF7` *(used at 14%–22% opacity for subtle strokes, or vibrant accent strokes on featured cards)* | `#FFFDF7` |
| **Primary Text (`text`)** | `#141414` *(Ink Black)* | `#FFFDF7` *(Glow Cream)* | `#FFFDF7` |
| **Secondary Text (`textSecondary`)** | `#4A4A58` | `#B8B8C8` | `#B8B8C8` |
| **Tertiary Text (`textTertiary`)** | `#76768A` | `#8A8A9A` | `#8A8A9A` |
| **Electric Magenta (`magenta` / CTA)** | `#FF2E93` *(bright electric hero fill)* with `#D81B78` hover/deep | `#FF2E93` *(or `#E01A7B` when white `#FFFDF7` text needs >=4.5:1 WCAG AA contrast)* | `#FF2E93` / `#E01A7B` |
| **On Magenta (`onMagenta`)** | `#FFFDF7` *(check contrast: use `#141414` or deepen fill to `#C90066` if small text)* | `#FFFDF7` | `#FFFDF7` |
| **Radical Teal (`teal`)** | `#00A89A` *(high-contrast on `#FFFDF7`)* + `#00C4B4` fills | `#00C4B4` | `#00C4B4` |
| **Acid Marigold (`marigold`)** | `#FFD23F` *(always pair with `#141414` text/border!)* | `#FFD23F` *(pair with `#141414` text inside filled pills)* | `#FFD23F` |
| **Retro Lavender (`lavender`)** | `#9B5DE5` | `#9B5DE5` | `#9B5DE5` |
| **Muted Fill / Empty Heatmap** | `#ECE8F2` | `#232332` | `#161620` |

> **Accessibility rule:** Never put white text on `#FFD23F` Acid Marigold or `#00C4B4` Radical Teal (`onTeal` & `onMarigold` MUST stay `#141414` Ink Black). For `magenta` buttons with white text, ensure at least ~4.5:1 contrast on small labels (e.g., `#D61676` fill or bold large text `18px+` with `#FF2E93`).

---

### 3. Light Mode vs. Dark Mode Surface & Shape Grammar

#### Light Mode — **"Crisp Paper Zine / 90s Sticker Book"**
- **Background (`AppBackground`):** Crisp Paper `#FFFDF7` with subtle Memphis confetti/dot texture (soft low-opacity `#9B5DE5` / `#FF2E93` / `#00C4B4` dots or clean Ink Black micro-dots at ~8–12% alpha — NOT heavy brown dots!).
- **Cards & Containers:**
  - `BorderRadius.circular(18–22)` (punchy, friendly, slightly tighter than ultra-soft iOS curves so outlines look graphic).
  - **Signature 90s Neo-Brutalist border & shadow:** `2.0px` solid `#141414` border + hard non-blurred offset drop shadow `BoxShadow(color: Color(0xFF141414), offset: Offset(4, 4), blurRadius: 0)` on key interactive cards, CTAs, switches, and badges! (Use lighter `1.5px` borders + `Offset(2, 2)` on dense list rows so screens never feel cluttered.)
- **Buttons & Toggles:**
  - Primary CTA (e.g., `"Start workout"`, `"Set Complete! +10 XP"`): Electric Magenta `#FF2E93` fill, `2px` `#141414` border, `Offset(4, 4)` solid `#141414` (or Radical Teal `#00C4B4`) shadow, pill or `16px` rounded shape.
  - Secondary CTA / Chips: Pure White `#FFFFFF` or `#FFD23F` Acid Marigold pill with `2px` `#141414` stroke.
  - Switches (e.g., Period Care / Low Energy Swap): Chunky pill track in Acid Marigold `#FFD23F` (or Radical Teal `#00C4B4` when on) with `2px` `#141414` outline and solid white/black thumb.
- **Navigation Bar:** Crisp `#FFFDF7` floating pill bar with `2px` `#141414` border and `Offset(0, 4)` hard shadow; active center Play CTA in `#FF2E93` with `#141414` ring.

#### Dark Mode — **"Neon Arcade / Midnight Glow"**
- **Background (`AppBackground`):** Dark Charcoal `#121218` with subtle dotted grid (`#FFFDF7` at ~6–8% alpha) plus soft ambient radial corner glows (faint `#FF2E93` top-right / `#00C4B4` bottom-left at 6–10% opacity).
- **Cards & Containers:**
  - `#1E1E28` surface (`#2A2A38` for nested pills/chips) with crisp `1.5px` stroke: `#FFFFFF` at `10%–16%` on standard cards, and **glowing `2px` `#00C4B4` / `#FF2E93` / `#FFD23F` borders** on featured cards (Today's Workout, Set Complete toast, Active Rest Timer, Period Care toggle card!).
  - Replace flat shadows with subtle colored aura (`BoxShadow(color: accent.withValues(alpha: 0.25), blurRadius: 16, offset: Offset(0, 4))`) OR crisp dark `#09090E` `Offset(3, 4)` sticker shadow on hero buttons.
- **Buttons & Toggles:**
  - Primary CTA: Vibrant `#FF2E93` -> `#D81B78` gradient (or solid `#FF2E93`) with soft magenta glow shadow (`0x66FF2E93`).
  - Secondary / Active metrics (rings, radar charts, rest timer skip): Radical Teal `#00C4B4` with `#141414` text on filled teal buttons.
  - Warm care / reminder badges (Cycle / Low-energy / Tips): Acid Marigold `#FFD23F` icon & crisp `#FFD23F` 1.5px outline on `#1E1E28` surface (with soft `12%` marigold tint fill).

---

### 4. Typography (`lib/theme/app_theme.dart` & `pubspec.yaml`)
- **Display & Section Headers (`AppTheme.d`):** Chunky, bubbly 90s presence — use `Nunito` `FontWeight.w900` (`Nunito-Black.ttf`) with tight `-0.02` letter-spacing (or swap in a true 90s chunky display font like `Fredoka` / `Rubik Bubbles` / `Modak` for top-level screen hero titles only, while keeping `Nunito` for readable UI!).
- **UI Labels, Buttons, Body (`AppTheme.f`, `AppTheme.s`):** `Nunito` `w600` / `w700` / `w800` — rounded, friendly, and super legible for gym numbers (`82.5 kg`, `2:30`, `65 sessions`).

---

### 5. Concrete Code Files to Update (Step-by-Step)
1. **`lib/theme/app_colors.dart`:**
   - Update `GymColors.light`: replace leftover `#F7F0E7` and `#4A3528` with `#F3EEF8` and `#141414`; add helper getters or tokens if helpful (e.g., `cardBorderWidth`, `hardShadow` / `isBrutalistLight` or helper methods in `ui_kit.dart`).
   - Brighten `GymColors.dark` / `amoled` `magenta` from `#A00059` toward vibrant `#E61982` / `#FF2E93` (checking contrast on `onMagenta`).
2. **`lib/theme/app_theme.dart`:**
   - Map `ColorScheme.primary` cleanly to `gc.magenta` (or `gc.teal` where intended) and make `SwitchThemeData`, `ElevatedButtonThemeData`, `OutlinedButtonThemeData`, and `DialogThemeData` reflect the bold Ink Black borders + chunky pill geometry.
3. **`lib/widgets/ui_kit.dart` (Shared Card, Button, Sheet, Pill, Toast helpers):**
   - Create one shared `neoCardDecoration(GymColors gc, {Color? fill, Color? accentBorder, double radius = 20})` helper so ALL cards, modals (`sheetDecoration`), buttons, and pills adopt the Light Mode `2px #141414 + Offset(4, 4)` neo-brutalist look and Dark Mode crisp glow border uniformly—never copy-paste box decorations per screen!
   - Style primary pill buttons and toggle switches with bold outlines & satisfying tactile press offsets (compressing `Offset(4, 4)` -> `Offset(1, 1)` on tap!).
4. **`lib/widgets/app_background.dart` & Celebration / Empty States (`celebration.dart`, `award_celebration.dart`):**
   - Make `AppBackground` render clean, subtle dark-mode dots/ambient tint and crisp paper micro-dots (no heavy brown `#4A3528` dots in light mode).
   - Ensure confetti/celebrations use `[#FF2E93, #00C4B4, #FFD23F, #9B5DE5, #FFFDF7]` exclusively!
5. **`pubspec.yaml` & Launcher/Web Splash (`web/index.html`):**
   - Update `adaptive_icon_background: "#121218"` (replace `#0C0B0A`), point `flutter_launcher_icons` to the new Jesselicious icon PNGs, and verify `web/index.html` loader icon matches.

### 6. Verification Checklist (Light + Dark)
- Inspect Home, Progress, Train (Body Map), Active Session (Rest Timer), Exercises, Profile, Settings, Period/Cycle Care card, and Nutrition in **both Light Mode and Dark Mode** (via `flutter test` goldens or running the app / web build).
- Verify:
  1. Zero brown/tan GymMane colors remain in Light Mode (`#4A3528`, `#F7F0E7`).
  2. Every text label passes readable contrast (`#141414` on light/marigold/teal; `#FFFDF7` on dark/deep magenta).
  3. Hard offset shadows never clip inside tight `ListView`/`Row` padding (leave `4px–6px` margin around shadow-bearing cards).
  4. Neo-brutalist card decorations (`neoCardDecoration`) render consistently across all screens, with correct light/dark mode borders and offsets.
  5. Primary pill buttons and toggle switches exhibit bold outlines and proper tactile press offsets (`Offset(4, 4)` -> `Offset(1, 1)` on tap).
  6. App background, celebration, and empty state components render correctly with subtle dark-mode dots, ambient tint, and crisp paper micro-dots in light mode.
  7. Confetti and celebration animations use the specified color palette exclusively (`[#FF2E93, #00C4B4, #FFD23F, #9B5DE5, #FFFDF7]`).
  8. Launcher icons and web splash screens reflect the updated Jesselicious branding and adaptive icon background color (`#121218`).
  9. All screens and components maintain consistent spacing, padding, and alignment, ensuring no visual clipping or overflow issues in both Light and Dark Modes.
  10. All interactive elements (buttons, switches, pills) provide clear visual feedback on press, hover, and focus states, maintaining the intended neo-brutalist aesthetic and tactile offsets.
  11. All typography, including headings, body text, and captions, adheres to the specified font hierarchy, weight, and color contrast requirements in both Light and Dark Modes.
  12. All icons, illustrations, and visual assets are updated to match the new Jesselicious art direction, ensuring consistency in style, color, and scale across both Light and Dark Modes.
  13. All animations, transitions, and motion effects adhere to the new art direction, maintaining smooth performance and visual coherence in both Light and Dark Modes.
  14. All platform-specific adaptations (iOS, Android, Web) reflect the updated art direction, ensuring consistent visual experience and behavior across devices and screen sizes.
  15. All accessibility features, including screen reader support, color contrast, and touch target sizes, are verified to comply with accessibility standards in both Light and Dark Modes.
  16. All error states, empty states, and loading indicators are visually distinct and consistent with the new art direction, ensuring clear communication to users in both Light and Dark Modes.
  17. All user onboarding flows, tutorials, and guided interactions reflect the updated art direction, providing a cohesive and visually engaging experience from the first launch in both Light and Dark Modes.
  18. All notifications, alerts, and system messages are styled according to the new art direction, ensuring clarity, consistency, and visual harmony in both Light and Dark Modes.
  19. All third-party integrations and embedded content (e.g., videos, maps, social feeds) are visually aligned with the new art direction, maintaining a cohesive user experience across all screens and modes.