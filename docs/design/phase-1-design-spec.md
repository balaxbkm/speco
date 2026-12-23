# Speco: Phase 1 design specification

**Exact exam photo & PDF specs** · `com.ansverse.speco` · Android first, iOS from the same codebase
Status: **awaiting approval**. No Flutter code exists or will be written until this is approved.

Contents: [0 Findings and decisions](#0-findings-and-decisions) · [1 Tokens](#1-design-tokens-and-visual-direction) · [2 Components](#2-component-library-and-variants) · [3 Screens](#3-screen-blueprints) · [4 Flows](#4-prototype-flows) · [5 Figma handoff](#5-figma-structure-and-handoff) · [6 Phase 2 plan](#6-phase-2-plan) · [7 Approval](#7-approval-checkpoint)

---

## 0. Findings and decisions

### 0.1 What research changed

Exam figures below come from coaching and tool sites, not from the official notices. Every preset needs checking against its official PDF before release.

| # | Finding | What the design does |
|---|---|---|
| F1 | **SSC and RRB now capture the photo live on their portal.** Guides for SSC CGL 2026 and RRB CEN 06/07 2026 say a saved photo file is not uploaded. IBPS and UPSC guides describe a live photo *in addition to* the uploaded one. | Presets carry a `photoCapture` value: `upload`, `live` or `both`. `live` presets show a notice before the user does pointless work, and SSC and RRB open on Signature first. |
| F2 | **The SSC signature in the brief (4.0×2.0 cm) looks outdated.** 2026 guides report 6.0×2.0 cm, 10–20 KB. | Ship 6.0×2.0 cm (472×157 px at 200 DPI). 4.0×2.0 cm is one override away. |
| F3 | **RRB signature is reported as 30–49 KB**, not 10–20 KB. NEET signature sources conflict (4–30 KB against 10–100 KB). | RRB uses 30–49 KB. NEET keeps the brief's 4–30 KB. Both are marked "Check notice". |
| F4 | **UPSC gives a range (350–1000 px), not one size.** | The model and `SpecPill` support ranges. The default output is 600×600 px. |
| F5 | **"KB" is ambiguous:** some portals count 1,000 bytes, others 1,024. A 50.0 KB file can pass one and fail the other. | The engine targets the window that satisfies both: at least `min × 1024` bytes and at most `max × 1000` bytes. |
| F6 | **AdMob discourages banners beside navigation or action buttons**, because of accidental taps. | No bottom navigation bar. Home is the hub, and the banner sits alone at the bottom with a divider and an 8dp buffer. |
| F7 | **The free tier uses the internet to load ads**, so "100% Offline" is not true. | Removed at your request. The app never says "100% Offline", in the UI or the store listing. The claim is now "Your files stay on this phone", and tapping it opens a sheet that explains the ad exception |

### 0.2 Decisions that need your approval

Approving the spec accepts the recommendation in each row.

| # | Decision | Recommendation | Alternative |
|---|---|---|---|
| D1 | The brief unlocks *unlimited* custom presets in Pro but gives no free limit | **3 free custom presets.** Inline overrides are always free and unlimited | 1, or 5 |
| D2 | `image_cropper` opens a separate native screen, so it cannot show the live KB readout, the name/date strip or signature cleaning | **Build the crop stage in Flutter** and drop `image_cropper` | Keep it, and split editing into two screens |
| D3 | Existing PDFs as merger input | **Convert each PDF page to an image**, which lets us hit the KB cap. Text stops being selectable, and the UI says so | Accept images only in v1 |
| D4 | File is below the minimum KB even at top quality | **Pad with an inert JPEG comment block.** Pixels stay untouched, and the result screen says it happened | Increase resolution, which breaks exact-pixel rules |
| D5 | Interstitial timing | **After exports 2, 4, 6…**, and only when the user taps Done on the result screen | Every 3rd export |

---

## 1. Design tokens and visual direction

### 1.1 Direction

**Revision 2: warm paper and deep green**, taken from the reference screens you supplied. It replaces the blue and violet theme.

Previews: [light, part 1](previews/light-1.png) · [light, part 2](previews/light-2.png) · [dark](previews/dark.png). Where a preview and a wireframe in section 3 differ in styling, the preview wins. Wording, order of steps and behaviour in section 3 still apply. The preset detail is still a bottom sheet; the preview shows it at full height.

- **Colour:** warm off-white page, white cards with a fine beige border, deep green for actions, near-black ink for text.
- **Hero card:** one solid green card per screen at most, for the most important fact: the privacy promise on Home, the final KB value on a passing result. A failing result uses a white card with red figures, never green.
- **Ink means yours:** solid ink marks edited limits, custom presets and Pro. It replaces violet. Edited values also carry the word "Edited".
- **Green does two jobs:** it is both the action colour and the pass colour. A pass therefore always has a check icon and the words "Portal Ready".
- **Signature element:** the **KB Ruler**, unchanged in behaviour.
- **Not copied from the reference:** the bottom tab bar. Speco has one main job, and AdMob discourages banners beside navigation. The floating add button is also left out, since each screen has one clear bottom action.

### 1.2 Colour

Every text pair below measures at least 4.5:1, and `outline` at least 3:1, on every surface tier in both themes.

| Token (`color/…`) | Light | Dark | Use |
|---|---|---|---|
| `surface/base` | `#F7F5F0` | `#121815` | Screen background |
| `surface/low` | `#FFFFFF` | `#1B2320` | Cards, search, inputs |
| `surface/container` | `#EFEDE6` | `#26302B` | Pills, thumbnails, icon tiles |
| `surface/high` | `#ECEAE3` | `#2D3833` | Segmented control track, pressed rows |
| `surface/sheet` | `#F7F5F0` | `#1B2320` | Bottom sheets, dialogs |
| `surface/bar` | `#FFFFFF` | `#1B2320` | Sticky action bar, ad slot |
| `on/surface` | `#1F2A24` | `#F1EFE9` | Primary text |
| `on/surface-variant` | `#5F645E` | `#AEB6B0` | Secondary text, idle icons |
| `outline/default` | `#7F837B` | `#7F8A83` | Input borders, ruler ticks |
| `outline/hairline` | `#E5E2DA` | `#354039` | Card borders and dividers only |
| `primary/default` · `on` | `#1F6B4F` · `#FFFFFF` | `#7CCBA7` · `#06281A` | Main actions, selected chip, links |
| `primary/container` · `on` | `#E7F1EC` · `#1F6B4F` | `#1D4434` · `#BFE8D4` | Icon circles, tonal button |
| `custom/default` · `on` | `#1F2A24` · `#FFFFFF` | `#F1EFE9` · `#1F2A24` | Edited pill, custom tag, edited field border |
| `custom/container` · `on` | `#1F2A24` · `#FFFFFF` | `#35413B` · `#FFFFFF` | Pro card |
| `hero/default` · `on` · `on-variant` | `#1F6B4F` · `#FFFFFF` · `#CFE6DB` | same | Hero card |

Sampled directly from the reference: `#F7F5F0`, `#FFFFFF`, `#EFEDE6`, `#ECEAE3`, `#E5E2DA`, `#1F2A24`, `#1F6B4F`, `#E7F1EC`, `#FBEBD0`, `#B42318`. The dark theme is new, because the reference has none.

Two reference colours were darkened so small text stays readable: amber text `#B7791F` measured 3.10:1 on its pill, and grey text `#6B6F69` measured 4.25:1 on the segmented track. Both need 4.5:1.

**Validation colours**

| State | Token | Light: solid · container · on-container | Dark: solid · container · on-container | Icon |
|---|---|---|---|---|
| Portal Ready | `state/ready` | `#1F6B4F` · `#E7F1EC` · `#1F6B4F` | `#7CCBA7` · `#1D4434` · `#BFE8D4` | `check_circle` |
| Near Limit | `state/near` | `#8A5A12` · `#FBEBD0` · `#7A4D0B` | `#EBB765` · `#4C3510` · `#FBE0B0` | `warning` |
| Over / Under KB | `state/over` | `#B42318` · `#FBE4E1` · `#8F1A11` | `#FF9A8F` · `#5E1B14` · `#FFD9D4` | `error` |

Text on a solid state colour: white in light. In dark, `#06281A` (ready), `#3A2500` (near), `#4F0A04` (over).

State rules:

- **Near Limit passes.** It means the file is inside the range but within 5% of the window's width from either end. For 20–50 KB, that is 20–21.5 and 48.5–50. The badge still reads "Portal Ready", with an amber row in the checklist.
- **Auto-fit aims at 85% of the window** (45.5 KB for 20–50), so normal results land in green.
- Colour never carries meaning alone. Every state has an icon and a word.

**Material 3 mapping:** `custom/*` → `tertiary`, `state/over` → `error`, `outline/hairline` → `outlineVariant`, and `ready` and `near` → a `SpecoStatusColors` theme extension. Dynamic colour (Material You) is off, because wallpaper hues could collide with validation colours.

### 1.3 Elevation

| Tier | Light | Dark | Use |
|---|---|---|---|
| 0 | No shadow, no border | same | Page |
| 1 | `surface/low` + 1dp hairline | same | Cards, rows |
| 2 | `surface/bar` + top hairline; dragged page adds shadow `0 2 8 #1F2A24` at 10% | `surface/bar` + hairline | Sticky action bar, dragged PDF page |
| 3 | `surface/sheet` + shadow `0 8 28 #1F2A24` at 18% | `surface/sheet` + hairline | Bottom sheets, dialogs |

Scrim: `#0D1210` at 48% (light), 64% (dark). Crop mask: `#0D1210` at 60% in both.

### 1.4 Typography

**Inter** (OFL), bundled in the app and matched to the reference. Inter has no Devanagari or Tamil, so Hindi and Tamil use Noto Sans Devanagari and Noto Sans Tamil when those translations are added.

> Turn on `tnum` for every numeric style. Turn off `calt` for file names: Inter otherwise draws the `x` in `200x230` as `×`, which misstates the real file name.

| Style | Size / line | Weight | Tracking | tnum | Use |
|---|---|---|---|---|---|
| `display/readout` | 36 / 44 | 700 | −0.6 | **on** | Live KB value |
| `headline/screen` | 25 / 32 | 700 | −0.5 | – | Screen and sheet titles |
| `title/section` | 16 / 22 | 600 | 0 | – | Section headings |
| `title/card` | 15 / 21 | 500 | 0 | – | Card titles, app bar |
| `body/default` | 15 / 21 | 400 | 0 | – | Body, inputs |
| `body/small` | 13 / 18 | 400 | 0 | – | Secondary text, disclaimers |
| `label/button` | 16 / 20 | 600 | 0 | – | Buttons |
| `label/small` | 13 / 17 | 500 | 0 | – | Tags, captions |
| `numeric/pill` | 12.5 / 18 | 600 | 0 | **on** | Pixels, KB, DPI, ratios |
| `numeric/input` | 17 / 22 | 500 | 0 | **on** | Override fields |

- Text scales to 200%. The readout stops at 130% because it is already large.
- KB shows one decimal in live readouts (`45.5 KB`) and none in rules (`20–50 KB`). Use `×` for dimensions, `–` for ranges and `:` for ratios.
- Reserve the readout's width for its longest value, so the unit label never moves.

### 1.5 Space, shape and touch

| Group | Tokens |
|---|---|
| Spacing | `4 8 12 16 20 24 32 40 56` |
| Screen margin | 20 compact, 24 medium, 32 expanded |
| Radius | `4` ruler · `10` icon tiles · `12` search, inputs, segmented control, spec pills · `14` cards and buttons · `18` hero card · `24` sheet top corners · `full` chips, icon circles, toggles |
| Stroke | `1` hairline · `1.5` input and selected card · `2` crop frame and focus ring · `4` crop corner brackets |
| Touch | 48×48 minimum, 8 between targets. Main button height 52. Ruler − / + circles draw at 40 with a 48 hit area. Crop handles draw at 24 with a 48 hit area |
| Icons | Material Symbols Rounded, 24, weight 400. Filled only for selected and state icons |

### 1.6 Motion

| Token | Value | Use |
|---|---|---|
| `motion/quick` | 120 ms, standard | Press, toggle, tag swap |
| `motion/settle` | 280 ms, emphasised decelerate | Sheets, ruler needle |
| `motion/verify` | 420 ms | Checklist rows resolve one after another, 60 ms apart |

The needle and the KB value move together as compression converges on a size. This is the one showpiece moment. With reduced motion on, everything cross-fades in 120 ms. Haptics: a light tick when the needle enters the window, a medium one on save.

### 1.7 Breakpoints

| Class | Width | Columns / gutter | Behaviour |
|---|---|---|---|
| Small | under 360 | 4 / 12 | Quick tools become 2×2, pills wrap, side-by-side buttons stack |
| Compact | 360–599 | 4 / 16 | Reference layout |
| Medium | 600–839 | 8 / 24 | Quick tools stay 4×1, presets in 2 columns, sheets at most 560 wide |
| Expanded | 840 and up | 12 / 24 | Editor in two panes: stage 7 columns, controls 5. Content at most 1080 wide |

Landscape phones (height under 480) use the two-pane editor. Reference frames: Android 360×800, iOS 393×852, tablet 800×1280.

---

## 2. Component library and variants

Variants use Figma `Property=Value` naming. Unless noted, components also have `State=Default|Pressed|Focused|Disabled`: pressed adds an 8% `on/surface` layer, focused adds a 2dp primary ring with a 2dp offset, disabled is 38% opacity.

### 2.1 `PresetCard`

```
┌──────────────────────────────────────────┐
│ ▣  Signature                          ›  │  icon 40, title/card
│    472×157 px   10–20 KB   JPEG          │  SpecPills
│    ◆ Edited                              │  tag row, only if needed
└──────────────────────────────────────────┘
```

| Property | Values |
|---|---|
| `Kind` | `Photo` `Signature` `Thumb` `Declaration` `PDF` |
| `Status` | `Default` `Selected` `Custom` `Overridden` |
| `Tag` | `None` `LivePhoto` `CheckNotice` |

- Vertical auto-layout, padding 14, gap 8, radius 14, elevation 1. The chevron sits on the title row so pills use the full width. Fill width, minimum height 88.
- **Selected:** `primary/container` fill, 1.5 primary border, check icon replaces the chevron.
- **Custom:** ink "Custom" tag. An overflow menu replaces the chevron.
- **Overridden:** "Edited" label, and the changed pill turns solid ink. Unchanged pills stay neutral, so the difference is visible at a glance.
- **LivePhoto:** neutral tag "Portal takes photo live". **CheckNotice:** amber tag "Check notice".

`ExamCard` is the exam-level sibling: exam name, bodies covered and document count ("5 documents").

### 2.2 `SpecPill`

| Property | Values |
|---|---|
| `Type` | `Dimensions` `KBWindow` `Format` `DPI` |
| `Tone` | `Neutral` `Overridden` `Pass` `Near` `Fail` |
| `Form` | `Exact` `Range` `MaxOnly` |

Height 24, padding 9 horizontal, radius 12, `numeric/pill`. Examples: `200×230 px`, `350–1000 px`, `20–50 KB`, `Max 300 KB`, `JPEG`, `200 DPI`. Not tappable. DPI is labelled "DPI tag" in detail views, because it does not change pixels.

### 2.3 `ValidationChecklist`

```
✓  Dimensions     200×230 px     needs 200×230
✓  File size      45.5 KB        needs 20–50
!  File size      49.2 KB        close to 50 max
✕  File size      18.1 KB        1.9 KB under
✓  Format         JPEG
```

- Row property `Result=Pass|Near|Fail|Checking`. Set property `Density=Compact|Comfortable`.
- Row height 48: icon 20, label (fill), actual value, requirement (`body/small`).
- Fail rows state the gap and offer the fix as a text button: "Fix size".
- Screen readers hear one sentence: "File size, 45.5 kilobytes, passes. Needs 20 to 50."

### 2.4 `BeforeAfterSlider`

- `Position=0|50|100`, `Aspect=Portrait|Square|Wide`, `Mode=Slide|SideBySide`.
- A 2dp vertical divider with a 48dp round handle. "Before" and "After" labels sit in the top corners on the scrim colour.
- Delta readout beneath: `3.8 MB · 3024×4032` [arrow icon] `45.5 KB · 200×230`.
- Wide images (signatures) use `SideBySide`, stacked vertically, since a slider is unusable at 60px height.
- Accessible alternative: a "Before / After" segmented button, plus 10% steps with volume or arrow keys.

### 2.5 `KBRuler`

```
              45.5 KB
        ┌───────────▼───┐
├─┬─┬─┬─╫═══════════════╫─┬─┬─┬─┬─┬─┤
0      20              50           80
```

- `State=Ready|Near|Over|Under|Working|MaxOnly`, `Interactive=True|False`.
- The scale runs from 0 to 1.6 × the maximum. The allowed window is a filled band, the needle a 2dp line with an 8dp cap.
- If the value is off the scale (a 3.8 MB original), the needle pins to the right end with a chevron and the readout shows the true value.
- Interactive: drag sets the target KB, clamped to the window. A 48dp hit area, snap to 0.5 KB, and − / + buttons for precise steps.

### 2.6 `PrivacyShieldBadge`

- `Size=Full|Compact`. Shield icon plus **"Your files stay on this phone."** The Home card adds "Photos and PDFs are never uploaded". Never use "100% Offline"
- Full: green hero card on Home, radius 18. Compact: icon and text with no fill, used on the editor.
- Tap opens the privacy sheet: *"All resizing, cleaning and PDF work happens on this phone. The free version uses the internet only to load ads. Your photos, signatures and documents are never sent."* Pro users see: *"Speco Pro loads no ads."*

### 2.7 `AdSlotPlaceholder`

| Variant | Spec |
|---|---|
| `Slot=Banner, Tier=Free` | Anchored adaptive banner. Reserve the height the SDK returns (usually 50–90) before loading, so nothing jumps. Hairline above and 8dp buffer |
| `Slot=Banner, State=NoFill` | Slot collapses to 0 on the next visit to the screen, never while the user is looking |
| `Slot=InterstitialNote` | Annotation: after exports 2, 4, 6…, on Done, never on Save or Share |
| `Tier=Pro` | Height 0, component absent |

Banners appear on Home and the Preset List only.

### 2.8 Supporting components

| Component | Variants and notes |
|---|---|
| `Button` | `Primary` `Tonal` `Outlined` `Text` `Destructive`; `Loading`; height 52 or 44 |
| `ActionBar` | Sticky bottom, 1–2 buttons, elevation 2, respects the safe area |
| `QuickToolTile` | Four tools in one row: 56 tinted circle, icon 26, label below. Wraps to 2×2 at large text sizes |
| `SearchField` | `Empty` `Typing` `NoResults`, height 48 |
| `OverrideField` | Label, value, unit, ink border when changed, inline error |
| `UnitSwitch` | Segmented `px · cm · mm` |
| `DisclaimerBanner` | `Full` `Footer`. Neutral fill with info icon, never red, not dismissible |
| `ToggleRow` | Title, helper line, switch. The whole row is the target |
| `RecentTile` | Thumbnail 72, name, KB. `Default` `FileMissing` |
| `PdfPageTile` | `Default` `Dragging` `Selected` `Error`. Page number, rotate, remove |
| `Snackbar` · `Dialog` · `EmptyState` | Snackbar offers Undo for every removal |

---

## 3. Screen blueprints

Reference width 360. Numbers in the margin are dp. Every screen exists in light and dark.

### 3.1 Home

```
┌────────────────────────────────────────┐
│ Speco                              ⚙   │ 64  headline, settings 48
│ Exact exam photo & PDF specs           │     body/small
│ ┌────────────────────────────────────┐ │
│ │ ⌕  Search SSC, UPSC, IBPS...       │ │ 56
│ └────────────────────────────────────┘ │
│ ⛨ Your files stay on this phone.       │ 48+
│   Photos and PDFs are never uploaded.  │
│ ┌────────────────┐ ┌─────────────────┐ │
│ │ ▧ Resize Photo │ │ ✎ Clean         │ │ 96
│ │                │ │   Signature     │ │
│ ├────────────────┤ ├─────────────────┤ │ 12
│ │ ▤ Merge to PDF │ │ ⊹ Custom Size   │ │ 96
│ └────────────────┘ └─────────────────┘ │
│ Popular exams                  See all │ 24 above
│ ┌────────────────────────────────────┐ │
│ │ SSC   CGL, CHSL, MTS, GD         › │ │ 72
│ ├────────────────────────────────────┤ │
│ │ UPSC  Civil Services, CDS, NDA   › │ │ 72
│ ├────────────────────────────────────┤ │
│ │ IBPS / SBI   PO, Clerk           › │ │ 72
│ └────────────────────────────────────┘ │
│ Recent exports                 See all │
│ [▣ 45.5 KB] [▣ 17.2 KB] [▤ 268 KB]  →  │ 112 horizontal scroll
│ ┌────────────────────────────────────┐ │
│ │ Remove Ads Forever     One payment │ │ 72  ink card
│ └────────────────────────────────────┘ │
│ ────────────────────────────────────── │ hairline + 8 buffer
│ [        adaptive banner ad          ] │ anchored
└────────────────────────────────────────┘
```

- **Priority:** search, quick tools, exams, recents, Pro.
- **First run:** no onboarding. The Recents section is hidden until there is one export.
- **Search:** opens the Preset List with the keyboard up. Matches exam, body, document and aliases ("CGL", "bank", "railway").
- **Pro state:** the Pro card and the banner are absent, and the gap closes.
- **Quick tools:** Resize Photo and Clean Signature ask for an image first and offer a preset inside the editor. Merge to PDF opens the merger. Custom Size opens the detail sheet with blank fields.

### 3.2 Preset List

```
┌────────────────────────────────────────┐
│ ←  Exam presets                        │ 56
│ [⌕ SSC                             ✕ ] │ 56
│ (All) (Photo) (Signature) (PDF) (Mine) │ 48  filter chips
│ SSC                                    │
│ CGL, CHSL, MTS, GD                     │
│ ┌────────────────────────────────────┐ │
│ │ Signature                        › │ │ PresetCard
│ │ 472×157 px  10–20 KB  JPEG         │ │
│ └────────────────────────────────────┘ │
│ ┌────────────────────────────────────┐ │
│ │ Photo                            › │ │
│ │ 276×354 px  20–50 KB  JPEG         │ │
│ │ ◷ Portal takes photo live          │ │
│ └────────────────────────────────────┘ │
│ ⓘ Exam specs may change between        │ DisclaimerBanner
│   recruitment cycles; always verify…   │ full text in build
│ ────────────────────────────────────── │
│ [        adaptive banner ad          ] │
└────────────────────────────────────────┘
```

- Tapping an exam on Home opens this list scrolled to that exam.
- **No results:** "No preset for 'XYZ'. Create one with the sizes from your notice." with a **Create preset** button carrying the search text as the name.
- The banner hides while the keyboard is open.

### 3.3 Preset Detail Sheet

Modal sheet: opens at 90% height, drag to dismiss, content scrolls and the actions stay fixed.

```
┌────────────────────────────────────────┐
│                 ━━━━                   │
│ IBPS / SBI                             │ body/small
│ Photo                                  │ headline
│                                        │
│ Dimensions            200×230 px       │ 48 rows
│ File size             20–50 KB         │
│ Format                JPEG             │
│ ────────────────────────────────────── │
│ • Plain, light background              │ tips
│ • No spectacles with glare             │
│ ────────────────────────────────────── │
│ Notice says something different?       │
│ Change these limits                  ⌄ │ 48 expander
│ ┌ expanded ──────────────────────────┐ │
│ │ [ px | cm | mm ]                   │ │
│ │ Width [ 200 ]  ×  Height [ 230 ]   │ │ 56 fields
│ │ Min KB [ 20 ]     Max KB [ 60 ]●   │ │ ● = changed
│ │ Reset      Save as my preset       │ │
│ └────────────────────────────────────┘ │
│ ⓘ Exam specs may change between        │
│   recruitment cycles; always verify    │
│   dimensions and KB limits against the │
│   latest official notification before  │
│   submitting.                          │
├────────────────────────────────────────┤
│ [  ⌾ Camera  ]   [  ▧ Gallery        ] │ 56 outlined, primary
└────────────────────────────────────────┘
```

**Live-photo notice** (above the tips on `live` presets): *"This portal usually takes your photo live during the application, so you may not need to upload one."* For `both`: *"You'll also take a live photo on the portal."*

**Override rules**

| Rule | Message |
|---|---|
| Min KB must be below max KB | "Minimum must be lower than maximum." |
| Width and height 16–6000 px | "Use a size between 16 and 6000 px." |
| Max KB 2–10,240 | "Use a limit between 2 and 10,240 KB." |
| cm or mm converts using DPI | Live helper: "= 276×354 px at 200 DPI" |

- Overrides apply to this export only. **Save as my preset** keeps them, subject to D1. Reset clears all changes and the ink marks.
- Camera and Gallery are disabled while a field has an error.
- For PDF presets, the actions become **Add pages**, and dimensions become the page size.
- **Camera permission denied:** the sheet stays open with "Camera access is off. Use Gallery, or allow it in Settings."

### 3.4 Editor: photo

```
┌────────────────────────────────────────┐
│ ✕  IBPS photo                    Reset │ 56
│ ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ │
│ ░░░░░░░⌜──────────────────⌝░░░░░░░░░░░ │
│ ░░░░░░░│      ·    ·      │░░░░░░░░░░░ │ stage fills
│ ░░░░░░░│    ( face )      │░░░░░░░░░░░ │ free height
│ ░░░░░░░│      ·    ·      │░░░░░░░░░░░ │ min 280
│ ░░░░░░░│──────────────────│░░░░░░░░░░░ │
│ ░░░░░░░│ NAME · 12-12-2026│░░░░░░░░░░░ │ DOP strip if on
│ ░░░░░░░⌞──────────────────⌟░░░░░░░░░░░ │
│ 200×230 px · locked        ↺  ⤢ Fit    │ 48
├────────────────────────────────────────┤
│ Name and date strip              ( ○ ) │ 56 toggle
├────────────────────────────────────────┤
│ 45.5 KB                  Portal Ready  │ display/readout
│ ├─┬─╫══════════▼══╫─┬─┬─┬─┤    −   +   │ KBRuler 48
│ 0   20           50       80           │
├────────────────────────────────────────┤
│ [            Create file             ] │ 56 primary
└────────────────────────────────────────┘
```

- **Crop:** the frame is fixed to the target ratio, and the image pans, pinches and rotates beneath it. The image can never leave a gap inside the frame. Thirds grid appears only while moving.
- **Alternatives to gestures:** zoom and straighten sliders behind the adjust button, usable with a screen reader.
- **Name and date strip:** a white band inside the frame at 16% of the height, so total pixels stay exact. Turning it on opens fields for name and date (DD-MM-YYYY, defaulting to today). Text shrinks to fit down to a legible minimum, then asks for a shorter name.
- **Live KB:** recalculates 250 ms after the last change. While working, the readout dims and the ruler shows `Working`; the last value stays visible.
- **Leaving:** closing with changes asks "Discard this edit?"

### 3.5 Editor: signature

Same frame, with these differences:

```
│ ░░⌜────────────────────────────────⌝░░ │
│ ░░│      A. Candidate              │░░ │ wide frame, centred
│ ░░⌞────────────────────────────────⌟░░ │
├────────────────────────────────────────┤
│ Clean signature                  ( ● ) │ on by default
│ Makes ink dark and paper white         │
│ Lighter ─────────●───────── Darker     │ 48 slider
│ Hold image to see original             │
```

- Cleaning is **on** for signatures, **off** for thumb impressions and declarations, and absent for photos.
- If cleaning leaves almost no ink, or almost all ink: "Signature isn't clear. Move the slider or retake in better light."
- Quick-tool entry shows a **Choose preset** row above the toggle until one is picked.

### 3.6 Result and export

```
┌────────────────────────────────────────┐
│ ←  Ready to upload                     │ 56
│ ✓ Portal Ready                         │ badge
│ Matches the IBPS photo preset          │
│ ┌────────────────────────────────────┐ │
│ │ Before          ┃           After  │ │ BeforeAfterSlider
│ │                ◂┃▸                 │ │ 240
│ └────────────────────────────────────┘ │
│ 3.8 MB · 3024×4032  →  45.5 KB·200×230 │
│                                        │
│ ✓ Dimensions   200×230 px              │ 48 each
│ ✓ File size    45.5 KB    needs 20–50  │
│ ✓ Format       JPEG                    │
│                                        │
│ File name  IBPS_Photo_200x230       ✎  │ 48
│ ⓘ Exam specs may change between        │
│   recruitment cycles; always verify…   │ full text in build
├────────────────────────────────────────┤
│ [ ↗ Share ]     [   ↓ Save to phone  ] │ 56
│ Add to PDF                       Done  │ 48 text buttons
└────────────────────────────────────────┘
```

- **After saving:** Save becomes "Saved ✓" and a snackbar names the location: "Saved to Photos" (images) or "Saved to Downloads" (PDFs on Android; Files on iOS).
- **Done** returns Home. An interstitial may appear here and nowhere else (D5).
- A successful Save or Share counts as one export per result. Doing both does not count twice.
- **Padded file (D4):** the size row adds "Filled to reach the 20 KB minimum. Image unchanged."

| Problem | Title and message | Action |
|---|---|---|
| Still over max at lowest quality | "Can't reach 50 KB at this size" · "Smaller dimensions or a higher limit will work." | Change limits |
| Source smaller than target | "This image is small" · "It was enlarged to 200×230 and may look soft." | Choose another · Keep |
| Unreadable file | "Can't open this image" · "Try a JPEG, PNG or HEIC." | Choose another |
| Storage full | "Not enough space to save" · "Free some space, then save again. Your edit is still here." | Try again |

### 3.7 PDF Merger

```
┌────────────────────────────────────────┐
│ ←  Merge to PDF                Preview │ 56
│ Preset  NTA certificate              ⌄ │ 56
│ A4 portrait · 50–300 KB                │
│                                        │
│ ┌──────────┐ ┌──────────┐ ┌──────────┐ │
│ │          │ │          │ │          │ │ 3 columns
│ │  page 1  │ │  page 2  │ │  page 3  │ │ A4 ratio
│ │          │ │          │ │          │ │
│ │ ⟳      ✕ │ │ ⟳      ✕ │ │ ⟳      ✕ │ │ 48 targets
│ └──────────┘ └──────────┘ └──────────┘ │
│ ┌──────────┐                           │
│ │    +     │  Hold a page to reorder   │
│ │ Add pages│                           │
│ └──────────┘                           │
├────────────────────────────────────────┤
│ Max size (100)(200)(300)(500)(Other)   │ 48 chips
│ 268 KB                   Portal Ready  │ readout + KBRuler
│ [          Create PDF · 3 pages      ] │ 56
└────────────────────────────────────────┘
```

- 2 columns below 360. Below 104dp tile width, rotate and remove move into a tap menu so targets stay at 48.
- **Reorder:** long-press lifts the page (elevation 2) and others make room. Accessible alternative: "Move earlier" and "Move later" in each page's menu.
- **Remove** is instant, with Undo in a snackbar.
- **Preview:** full-screen pager at final compression, pinch to zoom, so the user can check that text is readable.
- **PDF input (D3):** first import shows "PDF pages are converted to images so the file fits the KB limit."
- One page is allowed, since single-certificate PDFs are common. The button is disabled at zero pages.
- **Quality floor:** if pages would drop below about 100 DPI, warn: "Text may be hard to read. Remove pages or raise the limit."

### 3.8 My presets

```
┌──────────────────────┐  ┌──────────────────────┐
│ ←  My presets        │  │ ✕  New preset   Save │
│ 2 of 3 free          │  │ Name  [            ] │
│ ┌──────────────────┐ │  │ Type  (Photo)(Sign)  │
│ │ MPSC photo     ⋮ │ │  │       (PDF)          │
│ │ 200×230  20–50KB │ │  │ [ px | cm | mm ]     │
│ └──────────────────┘ │  │ W [    ] × H [    ]  │
│ ┌──────────────────┐ │  │ KB  Min[   ] Max[  ] │
│ │ Bank sign ◆    ⋮ │ │  │ Format JPG PNG PDF   │
│ └──────────────────┘ │  │ DPI tag (optional)   │
│ [ + New preset     ] │  │ Preview: SpecPills   │
└──────────────────────┘  └──────────────────────┘
```

- `⋮` menu: Edit, Duplicate, Delete (with Undo).
- **At the free limit:** the New button opens the Pro sheet: "You've used your 3 free presets." Existing presets keep working and stay editable.
- PNG shows a helper: "PNG can't be compressed to an exact size. Use JPG if your portal has a tight KB limit."
- PDF type swaps width and height for page size (A4, Letter).

### 3.9 Settings, History and Pro

```
┌────────────────────────────────────────┐
│ ←  Settings                            │
│ ┌────────────────────────────────────┐ │
│ │ Remove Ads Forever                 │ │ ink card
│ │ No ads, unlimited custom presets   │ │
│ │ One payment, no subscription       │ │
│ │ [        Remove ads · ₹—         ] │ │ price from store
│ └────────────────────────────────────┘ │
│ Restore Purchases                    › │ 56 rows
│ My presets                           › │
│ Export history                       › │
│ Theme              System/Light/Dark › │
│ Language                    English  › │ others "Coming soon"
│ Privacy policy                       › │
│ Ad privacy choices                   › │ only where required
│ About exam specs                     › │ full disclaimer
│ Version 1.0.0                          │
└────────────────────────────────────────┘
```

- **Pro states:** `Buy`, `Pending` ("Waiting for payment approval", common with UPI), `Owned` ("Ads removed. Thank you."), `StoreUnavailable` ("Connect to the internet once to buy or restore. After that, Pro works offline.").
- **Restore result:** "Purchase restored" or "No purchase found on this store account."
- **The price always comes from the store**, never from a string in the app.
- **Privacy policy** is bundled in the app, so it opens offline.
- **History:** list of thumbnail 56, name, preset, KB and date. Row actions: Share, Re-export, Delete. "Clear all" asks for confirmation. Deleting an entry says whether the saved gallery copy stays: "Removed from history. The copy in Photos is kept."

### 3.10 Starter preset data

Status **B** = as in the brief, **C** = changed after research. All need checking against the official notice.

| Exam | Document | Dimensions | KB | Format | Photo capture | Status |
|---|---|---|---|---|---|---|
| SSC | Photo | 276×354 px (3.5×4.5 cm) | 20–50 | JPEG | live | C |
| SSC | Signature | 472×157 px (6.0×2.0 cm) | 10–20 | JPEG | – | C |
| UPSC | Photo | 350–1000 px, default 600×600 | 20–300 | JPEG | both | B |
| UPSC | Signature | 350–1000 px, default 600×600 | 20–300 | JPEG | – | B |
| UPSC | Photo ID | A4 | max 300 | PDF | – | B |
| IBPS / SBI | Photo | 200×230 px | 20–50 | JPEG | both | B |
| IBPS / SBI | Signature | 140×60 px | 10–20 | JPEG | – | B |
| IBPS / SBI | Left thumb | 240×240 px | 20–50 | JPEG | – | B |
| IBPS / SBI | Declaration | 800×400 px | 50–100 | JPEG | – | B |
| NEET / JEE | Passport photo | 276×354 px (3.5×4.5 cm), my default | 10–200 | JPEG | upload | B |
| NEET / JEE | Postcard photo | 800×1200 px (4×6 in), my default | 10–200 | JPEG | upload | B |
| NEET / JEE | Signature | 472×157 px, my default | 4–30 | JPEG | – | B |
| NEET / JEE | Certificate | A4 | 50–300 | PDF | – | B |
| RRB | Photo | 276×354 px, my default | 20–50 | JPEG | live | C |
| RRB | Signature | 472×157 px, my default | 30–49 | JPEG | – | C |
| TNPSC | Photo | 276×354 px (3.5×4.5 cm) | 20–50 | JPEG | upload | C |
| TNPSC | Signature | 472×157 px (6.0×2.0 cm) | 10–20 | JPEG | – | C |
| State PSC, RRB | Community / education | A4 | max 500, my default | PDF | – | B |

The TNPSC source also lists 170×130 px for the photo, which contradicts its own 4.5×3.5 cm at 200 DPI. I used the cm figure. UPSC guides also mention a triple signature; the tips will say "Sign three times, as the notice shows."

---

## 4. Prototype flows

```
Home ─┬─ exam / search ──► Preset List ──► Detail Sheet ─┬─ Camera ──┐
      │                                                  └─ Gallery ─┤
      ├─ Resize / Clean ────────────── pick image ───────────────────┤
      │                                                              ▼
      │                                                           Editor
      │                                                              │ Create
      ├─ Merge to PDF ──► Merger ◄──── Add to PDF ──── Result ◄──────┘
      │                     └────────── Create PDF ──────►│
      │                                                   └─ Done ─► Home
      ├─ Recent ──► History item ──► Share / Re-export     (interstitial
      └─ Settings ──► Pro · My presets · History           on 2nd, 4th…)
```

| Flow | Path | Steps to file |
|---|---|---|
| **A. Preset photo** (main) | Home → IBPS → Photo → Gallery → Editor → Create → Save | 5 taps plus picking |
| **B. Clean signature** | Home → Clean Signature → image → choose preset → Create → Save | 5 taps plus picking |
| **C. Merge PDF** | Home → Merge → add pages → reorder → Create → Save | 4 taps plus picking |
| **D. Override** | Detail → Change limits → Max 60 → pill turns ink → Gallery → Result checks against 60 | A + 2 |
| **E. Pro** | Home card or Settings → Pro sheet → store → owned; banner and card disappear | – |
| **F. Recovery** | Result cannot reach max → Change limits → sheet with fields open → recalculates without reselecting the image | – |

| Trigger | Figma action | Animation |
|---|---|---|
| Card to sheet | Open overlay, bottom | Move in up, 280 ms |
| Sheet to editor | Navigate | Smart animate, 280 ms |
| Create to result | After delay (`Working` variant) → navigate | Smart animate: needle settles, 420 ms |
| Toggle, chip, pill | Change to variant | Smart animate, 120 ms |
| Back | Back | Reverse of entry |

Android system back closes the overlay first, then the screen. The editor asks before discarding changes.

---

## 5. Figma structure and handoff

### 5.0 Figma file status

**The Figma file still shows the old blue theme and the removed "100% Offline" text.** Section 1 and the previews are the source until it can be updated.

File: https://www.figma.com/design/RKYxK9ibXuc925zfRzgyDg (in progress, stopped by the Starter plan's MCP call limit)

| Part | Status |
|---|---|
| Variables, text styles, effect styles | Done. 34 colours each for light and dark, plus space, radius, size and motion |
| `02_Components` | Done. 33 icons, all components in section 2, illustrated sample artwork |
| `03_Flows_Light` | Done. 28 screens, flows A-G. Not wired yet |
| `04_Flows_Dark` | **Unfinished, do not review.** Screens are cloned, but nested layers still use light colours, so much of the text is unreadable |
| Prototype links | Not started |
| `00_Cover`, `01_Tokens`, `05_Dev_Handoff` | Not started. Sections 1 and 5 of this document hold the content |

Differences from the plan below, caused by the Starter plan or the Plugin API:

- The file has 3 pages (the plan's maximum), so some planned pages are sections on a shared page.
- Colour is two collections, `color/light` and `color/dark`, with identical names, because Starter allows one mode per collection.
- Icons are Material Icons Rounded, not Material Symbols.
- Tabular figures must be switched on by hand in `display/readout`, `numeric/pill` and `numeric/input`.
- Flow G (My presets, History, Privacy) was added.

### 5.1 Pages

| Page | Contents |
|---|---|
| `00_Cover` | Name, tagline, version, status, link to the decisions table |
| `01_Tokens` | Swatches in both modes with contrast, type specimens with tnum on and off, spacing, radius, elevation, motion |
| `02_Components` | One section per component: variant set, anatomy, usage |
| `03_Flows_Light` | Flows A–F, left to right, wired |
| `04_Flows_Dark` | The same frames in Dark mode |
| `05_Dev_Handoff` | Annotated screens, state tables, breakpoints, export sheet, ad and Pro states |

### 5.2 Naming

- **Frames:** `Flow/Step_Screen/State/Device`, for example `A/03_Editor-Photo/Ready/A360`. Devices: `A360`, `I393`, `T800`.
- **Components:** `PresetCard`, `KBRuler`. **Layers** by role: `title`, `spec-row`, `action-primary`. No `Frame 214`.
- **Variables:** collections `color` (modes `Light`, `Dark`), `space`, `radius`, `size`, `motion`. Names match the tokens in section 1.

### 5.3 Auto-layout

| Element | Direction | Horizontal | Vertical | Notes |
|---|---|---|---|---|
| Screen | Vertical | Fixed | Fixed | Body scrolls; ActionBar and AdSlot are fixed outside it |
| Body | Vertical | Fill | Hug | Padding 20, section gap 12 |
| Card | Vertical | Fill | Hug | Padding 16, gap 8, minimum height set |
| Pill row | Horizontal, **wrap** | Fill | Hug | Gap 8 / 8 |
| Checklist row | Horizontal | Fill | Hug, min 48 | Label fills, values hug, tabular figures right-aligned |
| Quick tools | Grid 4×1 | Fill | Hug | Gap 6; 2×2 under 360 or at large text |
| Crop stage | Frame | Fill | Fill, min 280 | Absolute children: image, mask, frame, handles |
| ActionBar | Horizontal | Fill | Hug | Padding 16 plus safe area; main button fills |

Text layers must hug vertically, with no fixed heights, so 200% text and Tamil (often about 30% longer) can grow. Handoff includes one pseudo-localised frame per screen.

### 5.4 Assets

| Asset | Export |
|---|---|
| UI icons | Not exported. Use the Material Symbols names in annotations |
| Custom icons: signature, thumb, declaration, shield | SVG, 24 viewBox, 2dp live-area padding, single path, `currentColor`, outlined strokes |
| App icon | 1024 PNG (iOS, no alpha), Android adaptive foreground and background SVG at 108 with a 66 safe zone, monochrome layer |
| Store | Play 512 icon, 1024×500 feature graphic |

The app icon is a separate design task after approval. Sample portraits in frames must be illustrated or licensed, never a real candidate's documents.

### 5.5 Dev Mode notes: inline overrides

| Topic | Behaviour |
|---|---|
| State | `effectiveSpec = preset + overrides`. All screens after the sheet read `effectiveSpec`, never the preset |
| Marking | Each changed field gets an ink border and its pill `Tone=Overridden`. Card `Status=Overridden` if any field changed |
| Matching value | Typing the original value back clears the mark |
| Units | px is stored. cm and mm convert as `round(cm ÷ 2.54 × DPI)`, with 200 DPI if the preset has none |
| Lifetime | This export only. History stores the effective spec, so Re-export repeats it exactly |
| Badge text | With overrides: "Matches your edited limits". Without: "Matches the IBPS photo preset" |
| Validation | On blur and on submit, never on each keystroke |

### 5.6 Accessibility

- Touch targets, contrast and text scaling as in section 1. Focus order follows visual order.
- The live KB value is announced only when it settles, not on every step.
- Every gesture has a button alternative: crop, slider, ruler, reorder.
- Signature and photo previews have labels such as "Cleaned signature preview".

---

## 6. Phase 2 plan

Starts only after approval. Each step ends with something you can run or review.

| # | Step | Done when |
|---|---|---|
| 1 | Theme, tokens and components | A gallery screen shows every variant in light and dark, matching this spec |
| 2 | Project structure, `pubspec.yaml`, Android-first flavours (`dev`, `prod`) | The debug APK builds and iOS config is in place |
| 3 | `exam_presets.json` and models `ExamPreset`, `ProcessedResult`, `PdfJob` | All presets parse; ranges and `photoCapture` are supported |
| 4 | `ImageProcessorService` and `PdfBuilderService`, run off the UI thread | Tests show the real encoded files land in both KB definitions |
| 5 | `MonetizationService` | Frequency rule tested; Pro persists offline; test ad IDs live only in `ad_config.dart` |
| 6 | Screens with Riverpod and GoRouter | Flows A–F work end to end |
| 7 | Remaining unit tests | Override rules, compression edge cases and JSON parsing covered |
| 8 | Android and iOS config | Permissions, AdMob IDs, ad consent, and iOS tracking text documented |

**Main risks**

- **Preset accuracy:** someone must check each preset against its official PDF before launch. This matters more than any feature.
- **Memory on budget phones:** 50 MP photos can exhaust memory, so images are downsampled while decoding.
- **iOS builds need a Mac.** I can prepare the iOS side here but not compile it.
- **Store privacy forms:** the AdMob SDK collects device data, so both store forms must declare it even though Speco collects nothing itself.

---

## 7. Approval checkpoint

**Review the Figma spec above. Reply 'Approved' to start Phase 2 (Flutter implementation), or list any layout/token revisions.**

---

### Sources

- SSC: [PracticeMock, live photo and signature rules](https://www.practicemock.com/blog/ssc-cgl-signature-size-and-photo-rules/) · [Physics Wallah, signature rules](https://www.pw.live/ssc/exams/ssc-cgl-signature-upload-rules)
- UPSC: [VisionIAS](https://www.visionias.in/blog/english/upsc-new-photo-signature-rules-2026-dos-and-donts) · [Vajiram & Ravi](https://vajiramandravi.com/upsc-exam/upsc-photo-and-signature-guidelines/) · [Testbook](https://testbook.com/news/upsc-photo-guidelines-2026/)
- IBPS: [SATHEE, IIT Kanpur](https://ibps.iitk.ac.in/sathee-bank-exam/bank-exams/ibps-po/ibps-details/how-to-apply) · [BankersAdda](https://www.bankersadda.com/ibps-po-handwritten-declaration-2026/)
- NEET: [Careers360](https://medicine.careers360.com/articles/neet-photo-requirements-2026) · [Physics Wallah](https://www.pw.live/neet/exams/photo-and-signature-upload-guidelines-for-neet-2026)
- RRB: [Physics Wallah, technician](https://www.pw.live/railway/exams/rrb-technician-photo-and-signature-size-2026) · [Oliveboard, NTPC](https://www.oliveboard.in/blog/rrb-ntpc-photo-and-signature-details/)
- TNPSC: [ExamDetail, Group 2](https://www.examdetail.in/tools/exam-photo-resizer/tnpsc-group-2)
- AdMob: [Banner guidance](https://support.google.com/admob/answer/6128877?hl=en) · [Discouraged banner implementations](https://support.google.com/admob/answer/6275345?hl=en)
