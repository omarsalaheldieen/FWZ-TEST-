# Event Typography Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every event-screen text uses one of 22 Figma-derived type styles whose face, weight and case come from the event's backend theme.

**Architecture:** `EventTextKind` (enum = the Figma scale) + `EventTextStyles` (builds a `TextStyle` per kind from the theme in scope) + `EventText` widget. Each Figma section is exported (component path, content → kind) and its features are migrated text by text; shared FWZ/event widgets branch on `isFwz`.

**Tech Stack:** Flutter (Dart 3.10), flutter_screenutil (`.sp`), existing `EventThemeModel` / `EventThemeExtension`, figma-console MCP (`figma_execute`), Python + tree-sitter-dart for static checks.

**Spec:** `docs/superpowers/specs/2026-12-01-event-typography-design.md`

## Global Constraints

- The scale is exactly the spec's 22 kinds with the spec's role, size, line height, letter spacing, caps.
- FWZ screens (events_home, auth, onboarding, staff_*, ticket_scan, feature_scan, activation_operate, raffle_draw, redemption_review, score_admin, app prompts) are not touched.
- Arabic: letter spacing 0, line height ≥ 1.25.
- No hard-coded `fontFamily` / `fontWeight` / `fontSize` / `letterSpacing` / `height` on a migrated event text; colour overrides stay.
- No unit tests (project rule). No Flutter SDK in the session: every task ends with the static check (below); Omar runs `dart format` + `flutter analyze` and commits.
- Each edited file keeps its own line endings; comments follow `.claude/COMMENTS.md`.

**Static check** (`/home/claude/scripts/check_event_text.py <lib>`), run after every task: every changed file parses (tree-sitter, no ERROR); every `context.eventText` / `EventText(` sits where `context` is in scope and not inside a `const` expression; every file using them imports `package:fwz/core/theme/event_text.dart`; every `EventTextKind.x` is one of the 22; migrated files contain no `FontWeight.w`, `fontFamily:` in event text styles. Expected: `OK`.

## Review Focus

- Arabic UI on display kinds (line height 1.0 in Figma): text must not clip; check `ar` on `displayMd`, `titleMd`, buttons. Pinned in Task 1 (min height rule).
- Shared widgets on FWZ screens (page header, empty state, buttons, sheets) must look exactly as today. Pinned in Task 3 (`isFwz` branch, verified by diff that FWZ branch is the old style).
- Bigger Figma sizes on long strings (event titles, ticket names, AR text): existing `maxLines` / `overflow` / `FittedBox` must stay. Pinned in every migration task (never drop those params).
- Theme `uppercase: false`: caps kinds show the l10n string as written; existing `.toUpperCase()` calls move into `styles.text`. Pinned in Tasks 4–13 (grep: no `.toUpperCase()` left on migrated event texts).
- Theme not loaded yet / no `themeId`: `context.eventText` uses the fallback theme (Roboto / Cairo), never throws. Pinned in Task 1.

---

### Task 1: Type scale core

**Files:**
- Create: `lib/core/theme/event_text.dart`
- Create (session only): `/home/claude/scripts/check_event_text.py`

**Interfaces:**
- Consumes: `EventThemeModel` (`typographyFor`, `en`, `ar`, `uppercase`, `paletteFor`), `EventThemeExtension`, `AppThemeController.instance.value.eventTheme` (core/theme/event_theme.dart, app_theme_controller.dart).
- Produces:
  - `enum EventTextKind { displayXl, displayLg, displayMd, displaySm, titleLg, titleMd, heroHeavy, heroHeavySm, bodyLg, bodyMd, bodySmLoose, bodySm, bodyLgMedium, metaMedium, labelLg, labelMd, buttonLg, buttonMd, buttonSm, eyebrow, badge, badgeWide }` with fields `role` (`EventTextRole { displayHeavy, displayBold, bodyRegular, bodyMedium, bodyBold }`), `double size`, `double? height`, `double letterSpacing`, `bool caps` — values from the spec table.
  - `class EventTextStyles { TextStyle style(EventTextKind kind); String text(EventTextKind kind, String value); }`
  - `extension EventTextContext on BuildContext { EventTextStyles get eventText; }`
  - `class EventText extends StatelessWidget` — `EventText(String data, {required EventTextKind kind, Color? color, int? maxLines, TextOverflow? overflow, TextAlign? textAlign, TextDirection? textDirection, bool? softWrap, TextStyle? style})` (`style` merged on top, for decoration / shadows).

- [ ] **Step 1: Write `event_text.dart`** — `style()`: family = display/body face of `typographyFor(lang)`; weight = the role's weight; `fontSize: size.sp`; `height`: Figma value, Arabic `max(height ?? 1.25, 1.25)`; `letterSpacing`: Arabic 0; colour `paletteFor(brightness).textPrimary`; `fontFamilyFallback: [other language face, 'Cairo']`. Theme = `EventThemeExtension` in scope ?? controller event theme ?? `EventThemeModel.fallback`. `text()`: `kind.caps && theme.uppercase ? value.toUpperCase() : value`.
- [ ] **Step 2: Write the static check script** (rules in Global Constraints).
- [ ] **Step 3: Run** `python3 /home/claude/scripts/check_event_text.py fwz/lib` — Expected: `OK`.
- [ ] **Step 4: Commit (Omar):** `feat(theme): add the event type scale`

### Task 2: Figma export per section

**Files:**
- Create (session only): `/home/claude/figma_text/<section>.json`

**Interfaces:**
- Produces: per section, rows `{frame, path: "parent>layer", text, style, size, letterSpacing, case, lineHeight, kind}`; `kind` from the spec table (folds applied).

- [ ] **Step 1:** `figma_execute` per section (all except Auth, Onboarding, App Prompts), output saved to file; map each row to a kind; rows with no kind listed.
- [ ] **Step 2: Verify:** every row has a kind; counts per kind match the spec's Figma counts ±5%.

### Task 3: Shared widgets

**Files (modify):** `common/layout/app_page_header.dart` (title, `appButtonTextStyle`), `common/layout/event_empty_state.dart`, `common/inputs/custom_button.dart`, `common/sheets/action_error_sheet.dart`, `features/tickets/view/widgets/ticket_sheet_header.dart` (wherever `TicketSheetHeader` lives), `features/home/view/pages/home_content/widgets/home_section_title.dart`, `common/text/mixed_script_text.dart` (accepts scale style, unchanged logic), other `common/` texts shown on event screens.

**Interfaces:** Consumes Task 1. Each shared widget: `context.appColors.isFwz ? <old style> : context.eventText.style(kind)`.

- [ ] **Step 1:** migrate each shared widget to its Figma kind (page title → `displayMd`, sheet title → `displaySm`, section title → `titleLg`, empty-state title → `titleLg`, button label → `buttonLg` / `buttonMd`); FWZ branch byte-identical to today's style.
- [ ] **Step 2: Run** static check — `OK`; diff review: FWZ branch unchanged.
- [ ] **Step 3: Commit (Omar):** `refactor(ui): shared widgets on the event type scale`

### Tasks 4–13: Feature migration (one task per Figma section)

| Task | Figma section | Feature folders |
|---|---|---|
| 4 | Activations | `features/activations`, `features/my_queues` |
| 5 | Prizes | `features/prizes` |
| 6 | Raffles | `features/raffles` |
| 7 | Quests | `features/quests` |
| 8 | Notifications | `features/notifications` |
| 9 | Account | `features/settings`, `features/home/view/pages/profile` |
| 10 | Ticket Management | `features/my_tickets` |
| 11 | Cart & Redemption | `features/cart`, `features/payment`, `features/my_orders` |
| 12 | Ticket Browsing | `features/tickets`, `features/tickets_hub` |
| 13 | Leaderboard & Agenda + Guest flow | `features/leaderboard`, `features/home` (rest) |

**Interfaces:** Consumes Task 1 (`EventText`, `context.eventText`) and Task 2 (`figma_text/<section>.json`).

Each task:
- [ ] **Step 1:** For each file in the folders, map every `Text` / `Text.rich` / `TextSpan` / label style to its Figma row (l10n string match first, then component path, then nearest kind by current size + weight); record `file:line → kind (match type)` in the report.
- [ ] **Step 2:** Rewrite: plain `Text(x, style: …)` → `EventText(x, kind: …, color: …)` keeping `maxLines` / `overflow` / `textAlign` / `textDirection`; rich / painter / button cases → `context.eventText.style(kind).copyWith(color: …)` and `context.eventText.text(kind, x)`; remove literal size / weight / family / spacing / height; move `.toUpperCase()` into `text()`; remove `eventDisplay` / `eventBody` calls.
- [ ] **Step 3: Run** static check — `OK`; `grep -n "FontWeight.w\|eventDisplay\|eventBody\|toUpperCase" <folders>` shows only non-text uses (listed in report).
- [ ] **Step 4:** Report: matched by string / by component / nearest; texts without a Figma counterpart.
- [ ] **Step 5: Commit (Omar):** `refactor(<feature>): texts on the event type scale`

### Task 14: Clean-up and docs

**Files:** `lib/core/theme/event_theme.dart` (remove `EventFontStyle`), `.claude/DECISIONS.md`, `STATUS.md`, `CONTEXT.md`, `EVENT_THEMES_REFERENCE.md`, `BACKEND_THEME_REFERENCE.md`.

- [ ] **Step 1:** `grep -rn "eventDisplay\|eventBody" lib` → none; remove the extension.
- [ ] **Step 2:** Static check over all of `lib` — `OK`.
- [ ] **Step 3:** Docs: DECISIONS 2026-12-01a (scale table, rules, reports summary), STATUS device checks (EN + AR, dark + light, theme with two distinct fonts and `uppercase` true/false, FWZ screens unchanged), EVENT_THEMES_REFERENCE "Fonts" section → "use `EventText` / `context.eventText` with a kind; never a literal size / weight / family".
- [ ] **Step 4: Omar:** `dart format lib`, `flutter analyze`, device checks, commit `docs: event type scale`.
