Recreate all image assets in `C:\Projects\jesselicious-core\docs\screenshots` using the new **Jesselicious** UI, synthetic demo data, and the new Jesselicious icon — replacing every old GymMane UI screenshot, runner icon, and "GymMane" text.

### Environment & Reusable Assets Already Available
- **Target directory:** `C:\Projects\jesselicious-core\docs\screenshots`
- **Local web app:** `http://127.0.0.1:8080/` (Flutter Web; uses browser `localStorage` key `flutter.jesselicious_v1`, NOT server state).
- **New Jesselicious icons (already generated — DO NOT use the old runner icon):**
  - `C:\Users\rebec\.gemini\antigravity\brain\1b82a31d-42b7-4b0d-bbd5-f6ddfb11ee2e\icon.png` (1024×1024 RGB full-bleed)
  - `C:\Users\rebec\.gemini\antigravity\brain\1b82a31d-42b7-4b0d-bbd5-f6ddfb11ee2e\icon_squircle.png` (1024×1024 RGBA rounded squircle)
- **Existing helper scripts & assets you can reuse/adapt:**
  - `C:\Users\rebec\.gemini\antigravity\brain\1b82a31d-42b7-4b0d-bbd5-f6ddfb11ee2e\scratch\build_demo_state.py` (update `REPO` path from the old worktree to `C:\Projects\jesselicious-core`)
  - `C:\Users\rebec\.gemini\antigravity\brain\1b82a31d-42b7-4b0d-bbd5-f6ddfb11ee2e\scratch\demo_state.json` (100% synthetic data for "Jess Rivera", 65 workouts, PPL routines, nutrition, notes, places, measures, all 20 `awardsSeen` set so no achievement modal pops up)
  - `C:\Users\rebec\.gemini\antigravity\brain\1b82a31d-42b7-4b0d-bbd5-f6ddfb11ee2e\scratch\web_capture.mjs` (Chrome CDP runner that injects `demo_state.json` into `localStorage`, waits for `#gm-loader` to disappear, enables Flutter semantics, and takes PNGs)
  - `C:\Users\rebec\.gemini\antigravity\brain\1b82a31d-42b7-4b0d-bbd5-f6ddfb11ee2e\scratch\render_html.mjs` (Chrome CDP batch HTML/SVG -> PNG/JPEG renderer with exact viewport & optional transparent background)
  - `C:\Users\rebec\.gemini\antigravity\brain\1b82a31d-42b7-4b0d-bbd5-f6ddfb11ee2e\scratch\wear_mock.html` & `wear_jobs.json`
- **Brand palette & fonts (from `lib/theme/app_colors.dart` and `assets/fonts/`):**
  - BG: `#121218` | Surface: `#1E1E28` / `#2A2A38` | Text: `#FFFDF7` / `#B8B8C8`
  - Accents: Electric Magenta `#FF2E93`, Radical Teal `#00C4B4`, Acid Marigold `#FFD23F`, Retro Lavender `#9B5DE5`
  - Fonts: `C:\Projects\jesselicious-core\assets\fonts\Nunito-*.ttf` (`Regular`, `SemiBold`, `Bold`, `ExtraBold`, `Black`)

### Strict Rules
1. **Privacy:** Do NOT capture from any connected Android phone (`adb`). Capture ALL app screens from `http://127.0.0.1:8080/` using synthetic `demo_state.json` only.
2. **Windows PowerShell 5.1:** Use `;` instead of `&&`, and put multi-line Python/Node scripts into `.py`/`.mjs` files instead of inline `-c "..."` strings to avoid quoting errors.
3. **No GymMane leftovers:** Composite `icon_squircle.png` over the old runner icon in the top-left sidebar of `desk-home.png` and `desk-progress.png` (and anywhere else it appears in the live web build). Inspect `08-settings.png` and `14-nutrition-day.png` to make sure no "GymMane" text or runner icon shows.
4. **Accurate Jesselicious copy:** In `store/en/06-privacy.jpg` and `store/es/06-privacy.jpg`, do NOT claim "No internet permission". Jesselicious is **local-first by default with optional opt-in cloud sync** (e.g., `"Local by default. Cloud optional."` / `"Export any time · CSV · ZIP"`).

---

### Step-by-Step Tasks

#### Step 1: Copy icon & render Wear OS screens
1. Copy `icon_squircle.png` -> `C:\Projects\jesselicious-core\docs\screenshots\icon.png` (1024×1024 RGBA).
2. Run `node render_html.mjs wear_jobs.json` to render `watch-home.png` and `watch-rest.png` (both 454×454 RGBA) directly into `C:\Projects\jesselicious-core\docs\screenshots\`.

#### Step 2: Capture Desktop Screenshots (`2880×1800` RGBA)
1. Run `web_capture.mjs` at `width: 1440, height: 900, dpr: 2` with `demo_state.json` to capture:
   - `desk-home.png`
   - `desk-progress.png` (click `Progress` in left sidebar)
2. Use Python/Pillow to cleanly replace the top-left sidebar runner icon in both `desk-home.png` and `desk-progress.png` with `icon_squircle.png` and save to `C:\Projects\jesselicious-core\docs\screenshots\`.

#### Step 3: Capture All 14 Mobile Screenshots (`1080×2400` RGBA)
Run `web_capture.mjs` at `width: 432, height: 960, dpr: 2.5, mobile: true` with `demo_state.json` (plus a second JSON variant `demo_state_live.json` containing an active `live` Barbell Bench Press session with `restEndsAt` ~90s in the future for `04-session.png`):
- `01-home.png` — Home tab
- `02-progress.png` — Progress tab
- `03-train.png` — Center Play/Train tab (tap Chest & Triceps on body map before capturing)
- `04-session.png` — Active session with rest timer (`demo_state_live.json`)
- `05-history.png` — Exercise detail scrolled to History (from Exercises -> Barbell Bench Press)
- `06-library.png` — Exercises tab
- `07-routines.png` — Routines screen (from Home -> Routines card)
- `08-settings.png` — Settings screen (Profile -> gear icon)
- `09-notes.png` — Journal screen (Home -> Journal card)
- `10-places.png` — My places screen (Settings -> Training -> Places, or Profile/Home shortcut)
- `11-body.png` — Timeline / Muscle map screen (Progress -> history/timeline icon -> Muscle map tab)
- `12-profile.png` — Profile tab (`Jess Rivera`, `@jess`, earned medals)
- `13-nutrition.png` — Nutrition screen (Home -> Nutrition card)
- `14-nutrition-day.png` — Scrolled down on Nutrition screen showing logged meal, water bottle, and supplements

*(Tip: use `listNodes()` after `enableSemantics()` to find exact button coordinates before clicking, and save all 14 files to `C:\Projects\jesselicious-core\docs\screenshots\`.)*

#### Step 4: Composite Phone Mockups, `devices.png`, Banners, and Store JPEGs
Inspect one existing sample from each target folder first to match framing/layout, then build clean HTML/CSS templates using `Nunito` fonts, `#121218` + subtle `#FF2E93`/`#00C4B4` ambient glow, and render all of them via `render_html.mjs`:
1. **`mock/01-home.png` .. `mock/12-profile.png`** (`700×1400`, transparent RGBA): place each of `01`–`12` inside a sleek dark bezel phone frame with soft drop shadow.
2. **`devices.png`** (`1700×840`, transparent RGBA): composite desktop monitor (`desk-progress.png`) + 2 phones (`01-home.png`, `13-nutrition.png`) + smartwatch (`watch-rest.png`), using `transparent: true`.
3. **`banner-en.png` & `banner-es.png`** (`1024×500`, RGB PNG):
   - Left side: `icon_squircle.png` + **"Jesselicious"** wordmark + badge (`FREE · NO ADS` / `GRATIS · SIN ANUNCIOS`), headline (**"Lift. Log it. Grow."** / **"Levanta. Anota. Mejora."** with `"Grow."`/`"Mejora."` accented in `#FF2E93`->`#00C4B4` or `#FF2E93`), subtitle + platform pills (`ANDROID · SELF-HOST · IOS IN PROGRESS`).
   - Right side: `devices.png` composition.
4. **`store/en/` & `store/es/`** (`560×1214`, RGB JPEG, 7 files each = 14 files):
   - `01-hero.jpg`, `02-train.jpg`, `03-rest.jpg`, `04-progress.jpg`, `05-library.jpg`, `06-privacy.jpg`, `10-nutrition.jpg`
   - Match the existing card structure (top pill tag, bold headline, subtitle, framed phone screenshots + callout chips, bottom footer with new `icon_squircle.png` + `Jesselicious`). Translate all headlines, chips, and pills cleanly into natural Spanish for `store/es/`.
   - **Important:** For `store/es/` phone screenshots (optional bonus) or English UI inside Spanish store frames, keep copy in Spanish and make sure `06-privacy.jpg` reflects local-first + optional sync.

#### Step 5: Verify Every Output File
Compare the files in `C:\Projects\jesselicious-core\docs\screenshots` (including `mock/` and `store/`) against the 48 named outputs in Steps 1–4. Report any existing image not in the plan, or any planned output missing from the filesystem, to the user for review before deciding how to handle it; do not silently overwrite or remove unlisted images.
Run a Python check confirming ALL 48 planned files exist at the exact required dimensions (`1080×2400`, `700×1400`, `2880×1800`, `1700×840`, `1024×500`, `1024×1024`, `454×454`, `560×1214`), then visually inspect representative outputs (`01-home.png`, `04-session.png`, `08-settings.png`, `14-nutrition-day.png`, `devices.png`, `banner-en.png`, `banner-es.png`, `store/en/01-hero.jpg`, `store/en/06-privacy.jpg`, `store/es/01-hero.jpg`) with `read_file` to verify zero clipping, zero placeholder loaders, and zero remaining GymMane branding.