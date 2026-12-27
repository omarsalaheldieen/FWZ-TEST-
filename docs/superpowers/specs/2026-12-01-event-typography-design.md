# Event typography system — design

_2026-12-01. Owner: Omar. Status: implemented. Casing (`caps`, `text()`, theme `uppercase`) dropped afterwards — see DECISIONS 2026-12-01b._

## Intent

Event screens must render text exactly as the Figma ESS frames do (size, line
height, letter spacing, case, display vs body face, weight) **and** stay
dynamic: the face and weight come from the event's backend theme
(`GET /themes/{id}` → `typography.en|ar`: `displayFont`, `bodyFont`,
`displayHeavy`, `displayBold`, `bodyRegular`, `bodyMedium`, `bodyBold`,
`uppercase`). Today each widget picks a Material slot and hard-codes size and
weight (485 literal weights, 192× `w900`), so sizes drift from Figma and the
backend weights never apply. The 2026-11-30d `eventDisplay` / `eventBody`
helpers only fixed the face; this replaces them.

## Goals

- One named type scale for event screens, taken from the Figma frames.
- Every text on every event screen uses a scale style that matches its Figma
  text; sizes change to Figma's.
- Face + weight from the theme role, per UI language; uppercase only when the
  theme's `uppercase` is true.

## Non-goals

- FWZ screens (events home, auth, onboarding, staff, app prompts): unchanged.
- Colours, radius, spacing, layout (except what a size change forces).
- `context.appColors` / Material `TextTheme` for FWZ.

## Anti-goals

- A style per widget (the scale must stay ~22 entries).
- Any hard-coded font family or weight left on a migrated event text.
- Breaking FWZ look in shared widgets.

## Approaches

1. **Named event type scale as a theme extension (chosen).** `EventTextKind`
   enum with a spec per Figma treatment; styles built from the theme. Clear
   names, one source of truth, FWZ untouched.
2. Map Figma treatments onto Material `TextTheme` slots. Rejected: 15 slots for
   22 treatments, names don't fit, FWZ shares the slots.
3. Keep per-widget styles and only swap face/weight (2026-11-30d). Rejected:
   sizes / spacing / case stay off-Figma.

## The scale (from Figma, page FWZ, all ESS sections except Auth, Onboarding, App Prompts)

Role → face + weight from the theme. Line height as a multiple. Letter
spacing in logical px (Latin only; 0 in Arabic). Caps = uppercase when the
theme's `uppercase` is true.

| Kind | Role | Size | Line h. | Spacing | Caps | Figma use (count) |
|---|---|---|---|---|---|---|
| `displayXl` | displayBold | 42 | 1.0 | −0.5 | ✓ | "You Won!", prize hero (10) |
| `displayLg` | displayBold | 32 | 1.0 | −0.4 | ✓ | event title, big prices / points (44) |
| `displayMd` | displayBold | 28 | 1.0 | −0.4 | ✓ | page titles (205) |
| `displaySm` | displayBold | 26 | 0.92 | −0.4 | ✓ | sheet titles, countdown values, section intros (67) |
| `titleLg` | displayBold | 22 | 1.05 | −0.3 | ✓ | card / section titles, prices (166) |
| `titleMd` | displayBold | 18 | 1.06 | −0.2 | ✓ | card titles, totals, row titles (344) |
| `heroHeavy` | displayHeavy | 24 | 0.83 | 0 | | quest hero heading (1) |
| `heroHeavySm` | displayHeavy | 12 | auto | 0.3 | | quest hero labels, Highlights badge (4) |
| `bodyLg` | bodyRegular | 16 | 1.5 | 0 | | field values, descriptions (91) |
| `bodyMd` | bodyRegular | 14 | 1.45 | 0 | | rows, chips, body (695) |
| `bodySmLoose` | bodyRegular | 13 | 1.5 | 0 | | intros, tooltips (33) |
| `bodySm` | bodyRegular | 12 | 1.4 | 0 | | subtitles, dates, feature labels (580) |
| `bodyLgMedium` | bodyMedium | 16 | 1.25 | 0 | | counts, placeholders, ranks (198) |
| `metaMedium` | bodyMedium | 11 | 1.4 | 0 | | meta, helper, status bar, "was" price (815) |
| `labelLg` | bodyBold | 14 | 1.3 | 0 | | prices, names, values (459) |
| `labelMd` | bodyBold | 13 | 1.3 | 0 | | step labels, actions, points (951) |
| `buttonLg` | bodyMedium | 16 | 1.0 | 1.4 | ✓ | primary CTA labels (125) |
| `buttonMd` | bodyMedium | 14 | 1.0 | 1.4 | ✓ | segments, secondary buttons (135) |
| `buttonSm` | bodyMedium | 12 | 1.0 | 1.4 | ✓ | small buttons (26) |
| `eyebrow` | bodyBold | 12 | auto | 2.5 | ✓ | labels above titles (43) |
| `badge` | bodyBold | 10 | 1.2 | 1.0 | ✓ | tier, status, discount, tags (677) |
| `badgeWide` | bodyBold | 10 | 1.2 | 2.0 | ✓ | step / countdown units, wide caps (313) |

Folded rare variants: SemiBold 16 → `bodyLgMedium`; Bold 26 spacing 0 →
`displaySm`; Bold 12 caps 1.4 → `buttonSm`; SemiBold 12 → `bodySm`.

## Design

- `lib/core/theme/event_text.dart`:
  - `enum EventTextKind` with the table above as data (role, size, height,
    letterSpacing, caps).
  - `EventTextStyles` (built per theme × brightness × language, cached):
    `TextStyle style(EventTextKind)`: face from `typographyFor(lang)` display
    or body; weight from the role; `fontSize: size.sp`; `height`; letter
    spacing (0 when Arabic); colour = palette `textPrimary`; fallback faces =
    the other language's face, then Cairo.
  - `String text(EventTextKind, String)`: upper-cases when the kind is caps
    and the theme's `uppercase` is true (no-op for Arabic script).
  - `context.eventText` → `EventTextStyles` (theme in scope, or the fallback
    theme on FWZ / outside a scope).
  - `EventText` widget: `EventText(text, kind:, color:, maxLines:, overflow:,
    textAlign:, …)` = `Text(styles.text(kind, text), style: styles.style(kind)
    .copyWith(color: …))`. Used for plain texts; `context.eventText.style()` /
    `.text()` for `Text.rich`, `TextSpan`, button labels, painters.
- Shared widgets used by FWZ and events (`AppPageHeader`, `EventEmptyState`,
  `CustomButton`, sheets, …): use the scale only when `!context.appColors.isFwz`;
  FWZ branch keeps today's style.
- Remove `EventFontStyle` (`eventDisplay` / `eventBody`) once every call is
  migrated; keep `MixedScriptText` (it receives the scale style) and the text
  theme fallbacks.
- Existing `.toUpperCase()` on event texts move to `styles.text(kind, …)` so
  the theme flag decides.

## Assigning styles (the migration)

Per Figma section → app features:

| Figma section | Features |
|---|---|
| Guest flow | home (event home, banners, highlights, agenda strip, profile guest) |
| Activations | activations, my_queues |
| Prizes | prizes |
| Raffles | raffles |
| Quests | quests |
| Notifications | notifications |
| Account | settings, home/profile |
| Ticket Management | my_tickets |
| Cart & Redemption | cart, payment, my_orders |
| Ticket Browsing | tickets, tickets_hub |
| Leaderboard & Agenda | leaderboard, home agenda |

For each section: export its texts (component path `parent>layer`, content,
Figma treatment → kind), read each feature file, and give every `Text` /
`TextSpan` / label the kind of its Figma counterpart, matched by l10n string
first, then by component (e.g. `Ticket Card>price` → `titleLg`). A text with no
Figma counterpart gets the kind nearest its current size + weight, and is listed
in the per-feature report. Hard-coded `fontSize`, `fontWeight`, `fontFamily`,
`letterSpacing`, `height` on migrated texts are removed; colour stays.

## Constraints

- No Flutter SDK in the agent session: Omar runs `dart format`, `flutter
  analyze`, device checks. Agent checks: tree-sitter parse, `context` in
  scope, no `const` around non-const calls, imports, every `EventTextKind` use
  valid.
- Files keep their own line endings (CRLF / LF).
- Comment rules in `.claude/COMMENTS.md`; Omar commits (`.claude/COMMITS.md`).
- No unit tests (project rule).

## Builder's calls (marked, correctable)

- Kind names and the folding of rare variants (above).
- Arabic letter spacing forced to 0 (letter spacing breaks Arabic joining).
- Arabic line height at least 1.25 (Figma's 1.0 display heights clip tall
  Arabic glyphs); same sizes as English (no Arabic frames in Figma).
- Default colour `textPrimary`; callers keep their colour override.
- Where Figma shows the same component at two treatments in different frames,
  the most frequent wins.
- Line heights as Figma (`auto` → null).

## Done when

- Every event text uses `EventText` / `context.eventText`; no `eventDisplay` /
  `eventBody`, no literal weight / family on event texts.
- Per-feature report: Figma text → kind → widget, and texts without a Figma
  counterpart.
- `.claude` docs (DECISIONS, STATUS, CONTEXT, EVENT_THEMES_REFERENCE,
  BACKEND_THEME_REFERENCE) updated.
