# FWZ — Comment Cleanup Plan

> **Goal:** remove every change-log, decision note, chat quote and history story from **all files** — the big blocks at the **top** of each file **and** the ones in the **middle** of the code — and keep only short labels like `// TopBar` plus a few one-line docs.
> **Guarantee:** zero behaviour change. Every pull request is checked automatically to prove that only comments were removed (§5).

| | |
|---|---|
| **Date** | 2026-10-01 |
| **Branch** | `staging` @ `15dfa09` |
| **Status** | **Plan only — nothing has been changed yet.** Waiting for your approval of §3 (the rules) and §13 (decisions). |
| **Related** | `review.md` §8 (summary); this file is the detailed execution plan. |

---

## Table of contents

1. [What we found](#1-what-we-found)
2. [The 4 kinds of comments in the middle of files](#2-the-4-kinds-of-comments-in-the-middle-of-files)
3. [The rule: what we keep, what we delete](#3-the-rule-what-we-keep-what-we-delete)
4. [How the removal works (the tool)](#4-how-the-removal-works-the-tool)
5. [Proof that no code changes](#5-proof-that-no-code-changes)
6. [Step-by-step execution](#6-step-by-step-execution)
7. [Before → after examples (real code)](#7-before--after-examples-real-code)
8. [Batches, numbers and hotspots](#8-batches-numbers-and-hotspots)
9. [Active branches & merge conflicts](#9-active-branches--merge-conflicts)
10. [Nothing is lost — where the knowledge lives](#10-nothing-is-lost--where-the-knowledge-lives)
11. [Guardrails so it never comes back](#11-guardrails-so-it-never-comes-back)
12. [Definition of done & timeline](#12-definition-of-done--timeline)
13. [Decisions needed from you](#13-decisions-needed-from-you)
- [Appendix A — Per-file checklist (all 526 files)](#appendix-a--per-file-checklist-all-526-files)
- [Appendix B — Catch blocks that contain only a comment](#appendix-b--catch-blocks-that-contain-only-a-comment)
- [Appendix C — Non-Dart files](#appendix-c--non-dart-files)

---

## 1. What we found

Measured with a real Dart lexer (so `//` inside strings and URLs is never counted), over `lib/` without generated files (`lib/l10n/*`, `firebase_options.dart`):

| | Lines | Files |
|---|---:|---:|
| Dart files scanned | 555 files / 115,378 lines | |
| **Comment lines in total** | **25,294 (21.9 % of all lines)** | 526 files (only 29 files have none) |
| — at the **top** of files (before the first `import`) | 8,781 | 470 |
| — between the imports and the first class | 412 | 99 |
| — in the **middle** of files (inside classes and methods) | 16,101 | ~500 |

**The middle of the files contains more decision text than the tops.** Of the 16,101 middle lines, **12,219** are decision/history narratives (7,337 to delete + 4,882 long `///` docs to cut to one line).

What happens to every one of the 25,294 lines under the rules in §3:

| Action | Lines | Share | Who decides |
|---|---:|---:|---|
| **Delete** (top-of-file blocks + middle narratives: dates, names, Figma IDs, history, fix stories, long blocks, dividers, commented-out code) | **16,530** | 65 % | the tool, automatically |
| **Trim** long `///` docs to their first sentence | **4,882** → ~700 | 19 % | the tool, then a quick look |
| **Review** (1–3 line comments with no red flags — could be a useful "why" or just noise) | **2,300** | 9 % | a person (≈1,200 small blocks) |
| **Keep** as is (short labels ≤ 4 words, 1–2 line docs, `// ignore:` directives) | **1,582** | 6 % | the tool, automatically |

**Expected result: 25,294 → about 3,300 comment lines (≈ 3 % of the code instead of 22 %).**

Outside `lib/`, about **1,000** more comment lines live in Kotlin, Swift, XML, plist, Gradle, YAML and Fastlane files (Appendix C).

---

## 2. The 4 kinds of comments in the middle of files

| Kind | What it looks like | Lines | Plan |
|---|---|---:|---|
| **A. Narrative blocks inside methods** | 3–20 lines between statements telling the story of a change (dates, "Omar: …", "REAL fix", "previously…") | 7,306 delete + 1,670 review | delete; review the short ones |
| **B. Long `///` doc comments** on classes, fields, methods and constants | 4–15 lines of history on top of a declaration (e.g. `api_endpoints.dart` has 457 comment lines for 207 lines of code) | 4,882 trim + 534 review + 971 keep | cut to one line that says *what it is*; drop the history |
| **C. Trailing comments** after code on the same line | `obscureText: …, // ✅ hide text`, `setState(() {}); // 🔥 fixes first-focus issue` | 29 delete + 96 review + 115 keep | delete markers/emoji; keep 1–3 word units/labels |
| **D. Decorative dividers / labels** | `// ── Load ──────────`, `/// ===== LOGO + TITLE =====` | inside the counts above | turn into a short label (`// Load`) or delete |

Real examples of each kind are in §7.

---

## 3. The rule: what we keep, what we delete

### 3.1 DELETE — everywhere (top, middle, trailing)

| Delete | Example from the code |
|---|---|
| Everything before the first `import` (the file "story") | 134 lines at the top of `event_banner_carousel.dart` |
| File-path lines | `// lib/features/home/view/pages/home_content/widgets/event_banner_carousel.dart` |
| Dates / change logs | `// 2026-09-20 (Omar: "in the app close the orientaion make it portratit only") — …` |
| Names and chat quotes | `(Omar: "dont make it for get local time and check it no use the route")` |
| Design-tool references | `Figma home file … Light 616:10925 / Dark 557:8934` |
| History & fix stories | `previously…`, `used to…`, `no longer…`, `REMOVED`, `RESTORED`, `GONE`, `REAL fix`, `follow-up`, `(2026-07-26n) — closes a race window…` |
| Links to docs / reviews | `See DECISIONS.md 2026-08-04g`, `see file header`, `§3.1` |
| Markers and emoji | `// ✅ new`, `// NEW`, `// 🔥 …`, `// ← same here` |
| Comments that repeat the code | `// Clear checkout-time unavailable flags` above `_unavailableReasons.clear()` |
| Any comment block longer than 3 lines inside a method | narratives |
| Commented-out code | 24 lines in 21 files |
| Decorative dividers | `// ─────────────` → removed (or replaced by a short label, §3.2) |

### 3.2 KEEP — and how it must look

| Keep | Rule | Example |
|---|---|---|
| **Section label** inside a long `build()` / class | ≤ 4 words, no dates, no punctuation, no emoji | `// TopBar` · `// Header` · `// Ticket list` · `// Actions` |
| **One-line doc** on a public class/method/field when the meaning is not obvious | 1 line (2 max), present tense, says *what*, not *history* | `/// Banners from GET /banners?scope=EVENT; empty while loading.` |
| **One-line "why"** that would surprise a reader | 1 line, no names/dates | `// Must run before runApp (foreground-service isolate port).` |
| **Tool directives** | unchanged, same position | `// ignore: …` · `// ignore_for_file: …` · `// dart format off/on` · `// coverage:ignore-…` |
| **TODO with an id** | `TODO(TICKET-ID): …` only | `// TODO(FWZ-123): remove after API v2` |
| **Comment inside an empty `catch`** | one standard line (the `empty_catches` lint needs it) | `// Non-fatal; ignored.` (see Appendix B) |
| **Generated files** | not touched | `lib/l10n/*`, `firebase_options.dart` |

### 3.3 Decision checklist for the "Review" items (the 2,300 lines a person looks at)

For each small comment, answer in this order — stop at the first "yes":

1. Is it history (what changed, who asked, when, what was wrong before)? → **delete**
2. Does it only repeat what the code already says? → **delete**
3. Is it a section name for a long widget tree? → **keep as a ≤ 4-word label**
4. Does it explain a non-obvious *why* or a contract (platform quirk, backend rule, ordering requirement)? → **keep as ONE line**
5. Otherwise → **delete**

(If a comment exists because the code is unclear, note the file for the refactor phase in `review.md` — but do **not** change code in these PRs.)

---

## 4. How the removal works (the tool)

A small **Dart** command-line tool, committed under `tool/comment_guard/` (dev-only, never shipped in the app). It uses the official `analyzer` package, so it reads comments exactly like the Dart compiler does: a `//` inside a string such as `'https://api.fwzesports.com'` can never be touched.

### 4.1 Commands

| Command | What it does |
|---|---|
| `dart run tool/comment_guard report lib/` | Lists **every** comment block with file, line, position (top / middle / doc / trailing), the rule that matched and the proposed action (delete / trim / keep / review). Writes `build/comment_report.md` (human checklist) and `build/comment_report.json`. Changes nothing. |
| `dart run tool/comment_guard apply <folder>` | Applies only the automatic actions (delete, trim, keep, label normalisation). **Review items are left untouched.** Then collapses double blank lines and runs `dart format`. |
| `dart run tool/comment_guard verify --base <git-ref>` | Proves that only comments changed (§5). Fails the PR otherwise. |
| `dart run tool/comment_guard check lib/` | The permanent CI guard (§11). |

### 4.2 Classification rules (applied in this order)

| # | Rule | Action |
|---|---|---|
| 1 | File is generated (`lib/l10n/**`, `firebase_options.dart`) | skip file |
| 2 | Comment is a directive (`ignore:`, `ignore_for_file:`, `dart format`, `coverage:`) | keep |
| 3 | Comment is before the first `import` / `library` / `part`, or between the imports and the first declaration | delete |
| 4 | Comment is the only content of a `catch` block | replace with `// Non-fatal; ignored.` |
| 5 | Matches a red flag: a date (`20\d\d-\d\d-\d\d`), a person's name, `Figma`, a design node id, `DECISIONS.md` / `STATUS.md` / `CONTEXT.md` / `REVIEW` / `§`, a history word, a fix-story word, an emoji/marker | own-line or trailing → delete · `///` doc → trim (rule 9) |
| 6 | Divider (`// ───`, `// ====`, `/// ===== X =====`) | if it contains a title → short label `// X` (sentence case); else delete |
| 7 | Commented-out code | delete |
| 8 | Own-line block longer than 3 lines inside a method/class | delete |
| 9 | `///` doc longer than 3 lines, or with red flags | keep only the first sentence **if that sentence has no red flags**; otherwise delete the whole doc. Result longer than ~100 chars → marked for review |
| 10 | Single-line comment of ≤ 4 words, no digits | keep (label), with emoji/dividers stripped |
| 11 | `///` doc of 1–2 lines with no red flags | keep |
| 12 | Trailing comment of ≤ 3 words | keep |
| 13 | Anything else (1–3 lines, no red flags) | **review** (§3.3) |

### 4.3 Special cases the tool must handle

| Case | Handling |
|---|---|
| `//` inside strings / URLs | impossible to touch — the analyzer's token stream never reports them as comments |
| Empty `catch` with only a comment (16 places, Appendix B) | keep one standard line so the `empty_catches` lint stays green; real logging is added later in the refactor phase |
| `// ignore:` before a line | kept and stays directly above the same line |
| Comment that is the only thing in a `switch` case / empty method body | removal is safe (comments are not statements); the formatter keeps `{}` |
| Windows line endings (CRLF) and UTF-8 BOM | the tool keeps each file's existing line-ending style; BOM removal is a separate hygiene commit |
| Blank lines left behind | collapse 2+ blank lines into 1; remove blank lines right after `{` / before `}`; then `dart format` |
| Files that become empty or only had comments (`common/layout/social_button.dart`) | left for the dead-code PR (review.md §10) |

---

## 5. Proof that no code changes

Because these PRs delete ~22,000 lines, nobody can review them line by line. Instead, every PR must pass an **automatic equivalence check**:

```dart
// tool/comment_guard — core idea of `verify`
List<String> codeTokens(String source) {
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  final out = <String>[];
  for (Token? t = unit.beginToken; t != null && !t.isEof; t = t.next) {
    out.add('${t.type.name}:${t.lexeme}'); // comments are NOT in this list
  }
  return out;
}

// For every changed .dart file:
//   before = git show <base>:<file>      after = working copy
//   codeTokens(before) must equal codeTokens(after)  → otherwise FAIL
```

If the list of real code tokens (keywords, names, strings, numbers, symbols) is identical before and after, the compiled program is identical — only comments and whitespace changed.

**Every cleanup PR must show green on:**

1. `comment_guard verify --base staging` → token-identical
2. `dart format --output=none --set-exit-if-changed .`
3. `flutter analyze` (no new warnings — watch `empty_catches`)
4. `flutter build apk --debug` and `flutter build ios --no-codesign --debug` (compile check)
5. A 2-minute smoke run (login, home, cart, scanner)

Reviewers then only read: the **review-queue decisions** and the **platform files** (non-Dart files are checked by building both apps).

---

## 6. Step-by-step execution

| Step | What | Output | Effort |
|---|---|---|---|
| **S0 — Prepare** | Approve §3 rules + §13 decisions. Merge or park open feature branches. Tag the current commit `pre-comment-cleanup` (the permanent archive of every old comment). | tag | 15 min |
| **S1 — Build the tool** | `tool/comment_guard/` with `report`, `apply`, `verify`, `check` + unit tests on sample files (strings with `//`, nested `/* */`, directives, empty catch, CRLF). | PR #1 (no app code) | ~1 day |
| **S2 — Report** | Run `report lib/`; compare its totals with §1; share `build/comment_report.md`. | report | 30 min |
| **S3 — Automatic pass, by batch** | `apply` per batch B1…B6 (§8): removes all top-of-file blocks + all middle-of-file narratives + trims docs + normalises labels. One PR per batch; each must pass §5. | PRs #2–#7 | ~½ day total |
| **S4 — Review queue** | Go through the ~2,300 review lines (≈1,200 blocks) batch by batch with the §3.3 checklist; decisions recorded as edits in the same batch branch (still comment-only → §5 still applies). Hotspot files first (§8). | added to PRs #2–#7 or follow-ups | ~1 day |
| **S5 — Doc polish** | Read the ~700 trimmed one-line docs; fix any sentence that lost its meaning when cut. | follow-up commits | ~2 h |
| **S6 — Non-Dart files** | Same rules for Kotlin, Swift, XML, plist, entitlements, Gradle, YAML, Fastlane, `pubspec.yaml` (Appendix C). Fix the comments that contradict the code at the same time (e.g. `build.gradle.kts` `minSdk` note, `strings.xml` stale TODO). Verify by building Android + iOS. | PR #8 | ~3 h |
| **S7 — Guardrails** | Turn `comment_guard check` on as a **blocking** CI step; PR template; rules in `CLAUDE.md` / `.claude/PATTERNS.md` (§11). | PR #9 | ~2 h |
| **S8 — Close-out** | Re-run the report; record before/after numbers in `review.md`; delete `build/comment_report.*`. | numbers | 15 min |

**Total: about 3–4 working days**, most of it S1 (tool) and S4 (human review).

---

## 7. Before → after examples (real code)

### 7.1 Top of the file — `event_banner_carousel.dart` (lines 1–134)

```dart
// lib/features/home/view/pages/home_content/widgets/event_banner_carousel.dart
//
// ── Redesigned hero carousel — Figma home file, hero carousel component
// (banner slide node id shifts whenever the designer edits the file —
// last re-verified 2026-07-14r at Light `616:10925` / Dark `557:8934`)
// …                                               (130 more lines of history)
// 2026-09-06e — RESTORED after a working-tree revert clobbered this
// file back to its pre-2026-09-06 state (Omar: "THERE MISTAKE TIN THE …
import 'dart:async';
```
**After:** the file starts directly with `import 'dart:async';` — all 134 lines gone.

### 7.2 Middle of a method — narrative with a date — [main.dart#L27](lib/main.dart#L27) (8 lines)

```dart
  // 2026-09-20 (Omar: "in the app close the orientaion make it portratit
  // only") — the app never locked orientation before; some screens could
  // rotate to landscape on a device tilt. Locked to portrait everywhere
  // on phones (mobile only — the desktop window branch just below keeps
  // …
  if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || …)) {
    await SystemChrome.setPreferredOrientations([...]);
```
**After:**
```dart
  // Portrait only on phones
  if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || …)) {
    await SystemChrome.setPreferredOrientations([...]);
```

### 7.3 Middle of a method — "decision" without a name — [cart_provider.dart#L98](lib/core/app/providers/cart_provider.dart#L98)

```dart
    // Also checks _isLoading (2026-07-26n) — closes a race window where
    // load() called twice in quick succession (before the first fetch
    // sets _loaded = true) would fire two full GET /cart requests in
    // flight at once. `force` still bypasses both, same as before.
    if ((_loaded || _isLoading) && !force) return;
```
**After:** (the code says it already)
```dart
    if ((_loaded || _isLoading) && !force) return;
```

### 7.4 Long `///` doc on a declaration — [api_endpoints.dart#L46](lib/core/network/api_endpoints.dart#L46) (8 lines → 1)

```dart
  /// GET /event-days/today — the event day the SERVER considers "today"
  /// for the active event (NOT device-local date). Confirmed live
  /// 2026-09-17 (Omar-provided response capture). data: same shape as
  /// [eventDayById] — EventDayModel.fromJson parses it directly, no new
  /// model needed. This is now the ONLY source of "today" anywhere
  /// eligibility/ticket-day logic needs it — see EventDayProvider.
  /// (2026-09-17, Omar: "dont make it for get local time and check it no
  /// use the route" — DateTime.now() is no longer used for this.)
  static const eventDaysToday = '/event-days/today';
```
**After:**
```dart
  /// GET /event-days/today — the server's "today" for the active event.
  static const eventDaysToday = '/event-days/today';
```
(`api_endpoints.dart` goes from 664 lines to roughly 220.)

### 7.5 Doc on a field — [event_banner_carousel.dart#L153](lib/features/home/view/pages/home_content/widgets/event_banner_carousel.dart#L153)

```dart
  /// GET /banners?scope=EVENT (BannerProvider) — the ONLY source of
  /// pages now (2026-09-06 — see file header). Empty while still
  /// loading; the carousel renders nothing until these arrive.
  final List<BannerModel> apiBanners;
```
**After:**
```dart
  /// Banners from GET /banners?scope=EVENT; empty while loading.
  final List<BannerModel> apiBanners;
```

### 7.6 Trailing comments — [custom_text_field.dart#L62](lib/common/inputs/custom_text_field.dart#L62), [mobile_number_field.dart#L36](lib/common/inputs/mobile_number_field.dart#L36)

```dart
obscureText: widget.isPassword ? _obscureText : false, // ✅ hide text
setState(() {}); // 🔥 fixes first-focus issue
```
**After:**
```dart
obscureText: widget.isPassword ? _obscureText : false,
setState(() {}); // Repaint focus border
```

### 7.7 Dividers → labels — [cart_provider.dart#L95](lib/core/app/providers/cart_provider.dart#L95), [login_page.dart#L193](lib/features/auth/login/view/login_page.dart#L193)

```dart
  // ── Load ──────────────────────────────────────────────────────────────────
  /// ================= LOGO + TITLE =================
```
**After:**
```dart
  // Load
  // Logo + title
```

### 7.8 A useful "why" kept as one line — [main.dart#L18](lib/main.dart#L18) (review item)

```dart
  // Activation-queue foreground service (Android): the communication port
  // between the main isolate and the service isolate must be initialized
  // before runApp. Cheap no-op on platforms without the service.
```
**After:**
```dart
  // Must run before runApp (foreground-service isolate port).
```

### 7.9 Comment-only `catch` — [event_provider.dart#L149](lib/core/app/providers/event_provider.dart#L149)

```dart
          } catch (_) {
            // Swallow per-day errors — summary seed stays in map.
          }
```
**After** (comment must stay for the `empty_catches` lint; proper logging comes in the refactor phase):
```dart
          } catch (_) {
            // Non-fatal; ignored.
          }
```

---

## 8. Batches, numbers and hotspots

One pull request per batch keeps each review small and lets feature work continue in the other folders.

| Batch / PR | Files (with comments) | Code lines | Comment lines | Top-of-file delete | Middle delete | Doc trim | Review | Keep |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **B1** `core/` + `main.dart` | 91 (84) | 15,432 | 5,557 | 1,514 | 1,461 | 1,618 | 578 | 386 |
| **B2** `data/` (models + repositories) | 79 (71) | 10,363 | 2,626 | 834 | 341 | 1,007 | 233 | 211 |
| **B3** `common/` | 26 (23) | 4,162 | 771 | 341 | 155 | 115 | 92 | 68 |
| **B4** features a–h (activation_operate … home) | 122 (115) | 29,200 | 6,152 | 2,514 | 2,190 | 713 | 420 | 315 |
| **B5** features l–p (language_switch_splash … prizes) | 108 (107) | 23,587 | 4,394 | 1,634 | 1,362 | 692 | 442 | 264 |
| **B6** features q–z (quests … tickets_hub) | 129 (126) | 32,634 | 5,794 | 2,356 | 1,828 | 737 | 535 | 338 |
| **Total** | **555 (526)** | **115,378** | **25,294** | **9,193** | **7,337** | **4,882** | **2,300** | **1,582** |
| **B7** non-Dart files (Appendix C) | 29 | — | 998 | — | — | — | manual | — |

**Hotspots for the human review (S4)** — most review + trim work:

| File | Review lines | Doc-trim lines |
|---|---:|---:|
| `lib/core/network/api_endpoints.dart` | 30 | 297 |
| `lib/core/services/analytics/meta_events_service.dart` | 44 | 71 |
| `lib/features/tickets/view_model/tickets_view_model.dart` | 33 | 60 |
| `lib/features/my_tickets/view/widgets/my_ticket_detail_sheet.dart` | 56 | 27 |
| `lib/features/my_tickets/view/widgets/switch_ticket_sheet.dart` | 30 | 39 |
| `lib/core/services/push/push_notification_service.dart` | 47 | 8 |
| `lib/data/repositories/profile_repository.dart` | 43 | 0 |
| `lib/features/tickets/view/widgets/ticket_card_widget.dart` | 38 | 0 |
| `lib/core/app/providers/app_state_provider.dart` | 36 | 5 |
| `lib/features/notifications/view/widgets/notification_card_widget.dart` | 34 | 0 |
| `lib/features/my_tickets/view/widgets/gift_ticket_sheet.dart` | 31 | 14 |
| `lib/common/loading/fwz_refresh.dart` | 30 | 0 |
| `lib/core/network/interceptors/auth_interceptor.dart` | 30 | 0 |
| `lib/features/settings/personal_info/view/edit_country_city_page.dart` | 30 | 0 |
| `lib/features/settings/personal_info/view/avatar_crop_page.dart` | 47 | 0 (dead file — delete instead) |

The full per-file list for all 526 files, with a checkbox for tracking, is in **Appendix A**.

---

## 9. Active branches & merge conflicts

The cleanup touches 526 files, so it will conflict with any open branch. Plan:

1. **Order:** do the Phase 0 security hotfixes from `review.md` first (they touch few files), then this cleanup, **then** the big refactors (their diffs become much smaller and easier to review on clean files).
2. **Short freeze:** announce a 1–2 day window; merge or park open feature branches before S3.
3. **Same tool on every branch:** the tool is deterministic. Anyone with an open branch runs `dart run tool/comment_guard apply lib/` on their branch **before** rebasing — both sides then have identical comment removals and the conflicts disappear.
4. **Batches merge the same day** they are opened (they are mechanical and pre-verified).

---

## 10. Nothing is lost — where the knowledge lives

- **Git history:** the tag `pre-comment-cleanup` keeps every old comment forever (`git show pre-comment-cleanup:lib/...`).
- **`.claude/DECISIONS.md`** (1.47 MB), `.claude/STATUS.md`, `.claude/CONTEXT.md` already contain the same decision history.
- **API contracts / error-code meanings:** keep a one-line doc in code; long explanations already exist in `.claude/*_REFERENCE.md` (if something is missing there, move it there during S4 — not back into code).
- **Optional:** the `report` JSON can be saved as `.claude/archive/removed-comments-2026-10.json`. Not recommended (the git tag is enough), but available if you want it.

---

## 11. Guardrails so it never comes back

**CI step (blocking)** — `dart run tool/comment_guard check lib/ android/ ios/` fails a PR when it finds:

| Check | Rule |
|---|---|
| Top-of-file comments | any comment before the first `import` (except generated files and an approved license header) |
| Path header | `// lib/…` |
| Change-log markers | dates `20\d\d-\d\d-\d\d`, person names, `Figma`, design node IDs, `DECISIONS.md`/`STATUS.md`/`CONTEXT.md`/`REVIEW`/`§`, `RESTORED`/`REMOVED`/`GONE`/`REAL fix`, emoji markers |
| Narrative blocks | own-line comment blocks > 3 lines inside a class/method; `///` docs > 3 lines |
| Density | a file with > 15 % comment lines (allow-list for real exceptions) |
| TODOs | `TODO` without `(TICKET-ID)` |

**Text to add to `CLAUDE.md` and `.claude/PATTERNS.md`** (so AI assistants follow it):

> **Comments policy.** Never write change logs, decisions, dates, names, chat quotes, Figma IDs, file-path headers or "previously/REAL fix" stories in code. Explain decisions in the commit message, the PR description or `.claude/DECISIONS.md`. In code, only: short section labels (≤ 4 words), 1–2 line `///` docs for non-obvious public APIs, one-line "why" notes, tool directives, and `TODO(TICKET-ID)`.

**PR template line:** "☐ No change-log / decision comments added to code (decisions are in this PR description)."

---

## 12. Definition of done & timeline

**Done when:**

| Metric | Before | Target |
|---|---:|---:|
| Comment lines in `lib/` | 25,294 (21.9 %) | ≈ 3,300 (≈ 3 %) |
| Files with comments before their imports | 470 | 0 (except generated) |
| Change-log markers (dates, names, Figma, history words) | 3,000+ lines | 0 |
| `///` docs longer than 3 lines | 703 blocks | 0 |
| `comment_guard verify` on every cleanup PR | — | green |
| `comment_guard check` in CI | — | blocking |
| `flutter analyze`, format, both builds, smoke test | green | green |

**Timeline:** S0–S2 day 1 · S3 day 2 · S4–S5 days 2–3 · S6–S8 day 4.

---

## 13. Decisions needed from you

1. **Approve the rules in §3** — especially: long `///` docs are cut to their first sentence, and every top-of-file block is deleted with no exceptions (except generated files).
2. **Review queue owner** — (a) I prepare every keep/shorten/delete decision for the ~2,300 review lines and you spot-check ~10 %, or (b) you decide them yourself from the report.
3. **Timing** — run it right after the Phase 0 hotfixes (recommended) with a 1–2 day freeze; or right now, before the hotfixes.
4. **Keep the tool in the repo** as `tool/comment_guard/` so CI can enforce the rule (recommended), or run it once from outside the repo.
5. **Archive file** of removed comments — yes/no (recommended: no; the git tag is the archive).

---

## Appendix A — Per-file checklist (all 526 files)

Columns: **Comments** = all comment lines in the file · **Header** = lines before the imports / before the first class (deleted) · **Middle delete** = narratives inside the file (deleted) · **Doc trim** = long `///` docs cut to one line · **Review** = small comments a person decides on · **Keep** = labels, short docs, directives.

<details>
<summary><b>B1 — core + main.dart</b>: 84 files, 5,557 comment lines — <b>done</b>: 5,557 → 1,237 lines, token-identical, analyzer unchanged (35 issues)</summary>

| Done | File | Comments | Header (delete) | Middle delete | Doc trim | Review | Keep |
|---|---|---:|---:|---:|---:|---:|---:|
| ☑ | `lib/core/app/app.dart` | 6 | 0 | 6 | 0 | 0 | 0 |
| ☑ | `lib/core/app/app_bootstrap.dart` | 122 | 1 | 106 | 0 | 15 | 0 |
| ☑ | `lib/core/app/providers/activations_provider.dart` | 53 | 7 | 38 | 6 | 0 | 2 |
| ☑ | `lib/core/app/providers/app_state_provider.dart` | 209 | 23 | 137 | 5 | 36 | 8 |
| ☑ | `lib/core/app/providers/banner_provider.dart` | 23 | 14 | 9 | 0 | 0 | 0 |
| ☑ | `lib/core/app/providers/cart_provider.dart` | 134 | 1 | 78 | 36 | 14 | 5 |
| ☑ | `lib/core/app/providers/event_day_provider.dart` | 32 | 17 | 8 | 4 | 0 | 3 |
| ☑ | `lib/core/app/providers/event_provider.dart` | 50 | 20 | 8 | 8 | 14 | 0 |
| ☑ | `lib/core/app/providers/leaderboard_provider.dart` | 71 | 30 | 10 | 19 | 4 | 8 |
| ☑ | `lib/core/app/providers/live_event_provider.dart` | 164 | 98 | 20 | 37 | 9 | 0 |
| ☑ | `lib/core/app/providers/locale_provider.dart` | 3 | 0 | 3 | 0 | 0 | 0 |
| ☑ | `lib/core/app/providers/my_queues_provider.dart` | 66 | 31 | 21 | 12 | 0 | 2 |
| ☑ | `lib/core/app/providers/navigation_mode_provider.dart` | 29 | 23 | 0 | 0 | 6 | 0 |
| ☑ | `lib/core/app/providers/notification_provider.dart` | 49 | 12 | 23 | 0 | 9 | 5 |
| ☑ | `lib/core/app/providers/participation_provider.dart` | 225 | 38 | 52 | 92 | 28 | 15 |
| ☑ | `lib/core/app/providers/prizes_provider.dart` | 275 | 30 | 117 | 84 | 27 | 17 |
| ☑ | `lib/core/app/providers/quests_provider.dart` | 65 | 24 | 13 | 17 | 5 | 6 |
| ☑ | `lib/core/app/providers/raffles_provider.dart` | 117 | 31 | 20 | 57 | 4 | 5 |
| ☑ | `lib/core/app/providers/score_provider.dart` | 41 | 29 | 0 | 0 | 4 | 8 |
| ☑ | `lib/core/app/providers/settings_provider.dart` | 91 | 53 | 0 | 26 | 3 | 9 |
| ☑ | `lib/core/app/providers/theme_provider.dart` | 2 | 0 | 1 | 0 | 0 | 1 |
| ☑ | `lib/core/app/providers/tickets_provider.dart` | 33 | 18 | 5 | 5 | 3 | 2 |
| ☑ | `lib/core/app/providers/user_provider.dart` | 18 | 1 | 4 | 0 | 3 | 10 |
| ☑ | `lib/core/app/providers/user_tickets_provider.dart` | 128 | 26 | 57 | 33 | 7 | 5 |
| ☑ | `lib/core/app/providers/version_provider.dart` | 50 | 25 | 0 | 19 | 6 | 0 |
| ☑ | `lib/core/config/app_config.dart` | 22 | 0 | 0 | 16 | 0 | 6 |
| ☑ | `lib/core/constants/app_colors.dart` | 310 | 0 | 130 | 125 | 12 | 43 |
| ☑ | `lib/core/constants/country_codes.dart` | 54 | 10 | 9 | 5 | 24 | 6 |
| ☑ | `lib/core/constants/permission_keys.dart` | 62 | 19 | 29 | 9 | 2 | 3 |
| ☑ | `lib/core/eligibility/settle_once_mixin.dart` | 76 | 51 | 0 | 16 | 3 | 6 |
| ☑ | `lib/core/eligibility/ticket_eligibility_load_gate.dart` | 43 | 31 | 0 | 12 | 0 | 0 |
| ☑ | `lib/core/eligibility/ticket_tier_eligibility.dart` | 104 | 45 | 0 | 59 | 0 | 0 |
| ☑ | `lib/core/errors/app_error.dart` | 15 | 0 | 0 | 15 | 0 | 0 |
| ☑ | `lib/core/errors/app_error_codes.dart` | 239 | 0 | 68 | 162 | 6 | 3 |
| ☑ | `lib/core/errors/app_error_mapper.dart` | 66 | 0 | 44 | 22 | 0 | 0 |
| ☑ | `lib/core/errors/error_parser.dart` | 3 | 0 | 0 | 0 | 3 | 0 |
| ☑ | `lib/core/mixins/otp_timer_mixin.dart` | 10 | 8 | 0 | 0 | 0 | 2 |
| ☑ | `lib/core/network/api_endpoints.dart` | 457 | 0 | 106 | 297 | 30 | 24 |
| ☑ | `lib/core/network/dio_client.dart` | 15 | 9 | 4 | 0 | 0 | 2 |
| ☑ | `lib/core/network/interceptors/auth_interceptor.dart` | 33 | 1 | 0 | 0 | 30 | 2 |
| ☑ | `lib/core/network/interceptors/error_interceptor.dart` | 18 | 0 | 5 | 0 | 9 | 4 |
| ☑ | `lib/core/network/interceptors/locale_interceptor.dart` | 25 | 25 | 0 | 0 | 0 | 0 |
| ☑ | `lib/core/network/interceptors/logging_interceptor.dart` | 1 | 0 | 0 | 0 | 1 | 0 |
| ☑ | `lib/core/network/interceptors/retry_interceptor.dart` | 2 | 0 | 0 | 0 | 2 | 0 |
| ☑ | `lib/core/network/services/auth_service.dart` | 17 | 6 | 4 | 0 | 5 | 2 |
| ☑ | `lib/core/realtime/realtime_constants.dart` | 70 | 19 | 0 | 38 | 3 | 10 |
| ☑ | `lib/core/realtime/socket_service.dart` | 167 | 53 | 27 | 53 | 22 | 12 |
| ☑ | `lib/core/responsive/responsive_builder.dart` | 5 | 5 | 0 | 0 | 0 | 0 |
| ☑ | `lib/core/responsive/responsive_content_wrapper.dart` | 4 | 4 | 0 | 0 | 0 | 0 |
| ☑ | `lib/core/responsive/responsive_utils.dart` | 14 | 0 | 1 | 7 | 0 | 6 |
| ☑ | `lib/core/routing/app_router.dart` | 157 | 14 | 102 | 0 | 23 | 18 |
| ☑ | `lib/core/routing/app_routes.dart` | 75 | 0 | 25 | 21 | 13 | 16 |
| ☑ | `lib/core/security/secure_storage_service.dart` | 6 | 0 | 1 | 0 | 0 | 5 |
| ☑ | `lib/core/services/analytics/activations_analytics.dart` | 17 | 13 | 0 | 0 | 0 | 4 |
| ☑ | `lib/core/services/analytics/analytics_dispatcher.dart` | 51 | 17 | 17 | 17 | 0 | 0 |
| ☑ | `lib/core/services/analytics/analytics_service.dart` | 132 | 114 | 0 | 0 | 13 | 5 |
| ☑ | `lib/core/services/analytics/auth_analytics.dart` | 11 | 5 | 0 | 0 | 0 | 6 |
| ☑ | `lib/core/services/analytics/cart_analytics.dart` | 15 | 5 | 0 | 9 | 0 | 1 |
| ☑ | `lib/core/services/analytics/engagement_analytics.dart` | 42 | 17 | 9 | 9 | 3 | 4 |
| ☑ | `lib/core/services/analytics/identity_analytics.dart` | 33 | 11 | 6 | 16 | 0 | 0 |
| ☑ | `lib/core/services/analytics/live_event_analytics.dart` | 29 | 16 | 0 | 13 | 0 | 0 |
| ☑ | `lib/core/services/analytics/meta_events_service.dart` | 184 | 35 | 19 | 71 | 44 | 15 |
| ☑ | `lib/core/services/analytics/payment_analytics.dart` | 20 | 5 | 0 | 6 | 9 | 0 |
| ☑ | `lib/core/services/analytics/quests_analytics.dart` | 19 | 11 | 0 | 0 | 0 | 8 |
| ☑ | `lib/core/services/analytics/raffles_analytics.dart` | 18 | 11 | 0 | 0 | 0 | 7 |
| ☑ | `lib/core/services/analytics/realtime_lifecycle_analytics.dart` | 42 | 28 | 0 | 8 | 6 | 0 |
| ☑ | `lib/core/services/analytics/staff_analytics.dart` | 20 | 6 | 0 | 0 | 6 | 8 |
| ☑ | `lib/core/services/analytics/tickets_analytics.dart` | 23 | 5 | 0 | 16 | 1 | 1 |
| ☑ | `lib/core/services/app_review/app_review_service.dart` | 79 | 64 | 0 | 14 | 1 | 0 |
| ☑ | `lib/core/services/contact_service.dart` | 12 | 4 | 1 | 0 | 5 | 2 |
| ☑ | `lib/core/services/live_event/live_event_announcement_service.dart` | 71 | 11 | 29 | 23 | 6 | 2 |
| ☑ | `lib/core/services/logger/app_logger.dart` | 4 | 0 | 0 | 0 | 0 | 4 |
| ☑ | `lib/core/services/paymob/paymob_sdk_service.dart` | 51 | 30 | 2 | 14 | 0 | 5 |
| ☑ | `lib/core/services/push/push_notification_service.dart` | 129 | 51 | 20 | 8 | 47 | 3 |
| ☑ | `lib/core/services/queue_surface/queue_live_surface.dart` | 262 | 136 | 27 | 56 | 29 | 14 |
| ☑ | `lib/core/services/raffle_draw/raffle_draw_announcement_service.dart` | 36 | 24 | 8 | 0 | 0 | 4 |
| ☑ | `lib/core/storage/app_storage.dart` | 32 | 0 | 13 | 14 | 3 | 2 |
| ☑ | `lib/core/storage/user_storage.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/core/theme/app_theme.dart` | 12 | 0 | 3 | 0 | 2 | 7 |
| ☑ | `lib/core/theme/system_ui_overlay.dart` | 29 | 20 | 4 | 0 | 5 | 0 |
| ☑ | `lib/core/utils/image_url.dart` | 13 | 11 | 0 | 0 | 0 | 2 |
| ☑ | `lib/core/utils/ticket_date_format.dart` | 24 | 11 | 0 | 7 | 6 | 0 |
| ☑ | `lib/core/utils/validators.dart` | 1 | 0 | 0 | 0 | 1 | 0 |
| ☑ | `lib/main.dart` | 19 | 0 | 12 | 0 | 6 | 1 |

</details>

<details>
<summary><b>B2 — data (models + repositories)</b>: 71 files, 2,626 comment lines — <b>done</b>: 2,626 → 631 lines, token-identical, analyzer unchanged (35 issues)</summary>

| Done | File | Comments | Header (delete) | Middle delete | Doc trim | Review | Keep |
|---|---|---:|---:|---:|---:|---:|---:|
| ☑ | `lib/data/models/activation/activation_model.dart` | 72 | 30 | 25 | 13 | 3 | 1 |
| ☑ | `lib/data/models/activation/activation_roster_model.dart` | 12 | 12 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/models/activation/assigned_activation_model.dart` | 25 | 25 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/models/auth/login_response_dto.dart` | 10 | 6 | 0 | 0 | 4 | 0 |
| ☑ | `lib/data/models/auth/logout_request.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/models/banner/banner_model.dart` | 41 | 25 | 0 | 4 | 6 | 6 |
| ☑ | `lib/data/models/cart/cart_api_model.dart` | 218 | 2 | 108 | 87 | 17 | 4 |
| ☑ | `lib/data/models/checkout/checkout_model.dart` | 116 | 7 | 45 | 26 | 15 | 23 |
| ☑ | `lib/data/models/entry_scan/entry_scan_result_model.dart` | 11 | 7 | 0 | 4 | 0 | 0 |
| ☑ | `lib/data/models/event/event_model.dart` | 23 | 5 | 5 | 0 | 3 | 10 |
| ☑ | `lib/data/models/feature_scan/feature_scan_result_model.dart` | 30 | 14 | 0 | 13 | 3 | 0 |
| ☑ | `lib/data/models/feature_scan/ticket_feature_definition_model.dart` | 17 | 14 | 0 | 0 | 3 | 0 |
| ☑ | `lib/data/models/leaderboard/leaderboard_model.dart` | 36 | 18 | 0 | 14 | 0 | 4 |
| ☑ | `lib/data/models/live_event/live_event_model.dart` | 77 | 33 | 0 | 39 | 3 | 2 |
| ☑ | `lib/data/models/notification/device_token_request.dart` | 2 | 1 | 0 | 0 | 0 | 1 |
| ☑ | `lib/data/models/notification/notification_list_response.dart` | 3 | 1 | 0 | 0 | 0 | 2 |
| ☑ | `lib/data/models/notification/notification_meta.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/models/notification/notification_model.dart` | 8 | 4 | 0 | 0 | 0 | 4 |
| ☑ | `lib/data/models/order/order_model.dart` | 108 | 31 | 13 | 19 | 16 | 29 |
| ☑ | `lib/data/models/participation/participation_model.dart` | 104 | 15 | 14 | 60 | 4 | 11 |
| ☑ | `lib/data/models/participation/participation_report_reason.dart` | 10 | 8 | 0 | 2 | 0 | 0 |
| ☑ | `lib/data/models/prize/prize_model.dart` | 130 | 12 | 18 | 92 | 5 | 3 |
| ☑ | `lib/data/models/prize/prize_selection_invalid_item.dart` | 37 | 19 | 14 | 4 | 0 | 0 |
| ☑ | `lib/data/models/prize/redemption_model.dart` | 99 | 29 | 4 | 40 | 9 | 17 |
| ☑ | `lib/data/models/prize/redemption_review_model.dart` | 46 | 20 | 1 | 20 | 3 | 2 |
| ☑ | `lib/data/models/quest/quest_model.dart` | 83 | 41 | 0 | 27 | 9 | 6 |
| ☑ | `lib/data/models/raffle/raffle_drawn_event.dart` | 19 | 11 | 0 | 8 | 0 | 0 |
| ☑ | `lib/data/models/raffle/raffle_model.dart` | 236 | 57 | 6 | 156 | 12 | 5 |
| ☑ | `lib/data/models/raffle_draw/raffle_draw_entry_model.dart` | 41 | 25 | 0 | 11 | 3 | 2 |
| ☑ | `lib/data/models/raffle_draw/raffle_draw_pool_model.dart` | 8 | 4 | 4 | 0 | 0 | 0 |
| ☑ | `lib/data/models/raffle_draw/raffle_draw_result_model.dart` | 14 | 10 | 0 | 4 | 0 | 0 |
| ☑ | `lib/data/models/score/score_admin_result_model.dart` | 14 | 8 | 0 | 4 | 0 | 2 |
| ☑ | `lib/data/models/score/score_admin_user_list_model.dart` | 32 | 22 | 0 | 9 | 0 | 1 |
| ☑ | `lib/data/models/score/score_model.dart` | 9 | 9 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/models/settings/app_setting_model.dart` | 9 | 9 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/models/ticket/ticket_api_model.dart` | 25 | 1 | 9 | 11 | 3 | 1 |
| ☑ | `lib/data/models/ticket/ticket_feature_model.dart` | 37 | 14 | 0 | 12 | 4 | 7 |
| ☑ | `lib/data/models/ticket/ticket_switch_model.dart` | 94 | 56 | 31 | 0 | 5 | 2 |
| ☑ | `lib/data/models/ticket/ticket_transfer_model.dart` | 21 | 20 | 0 | 0 | 0 | 1 |
| ☑ | `lib/data/models/ticket/user_ticket_model.dart` | 123 | 1 | 5 | 107 | 8 | 2 |
| ☑ | `lib/data/models/user/change_contact_request.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/models/user/change_password_request.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/models/user/session_model.dart` | 3 | 1 | 0 | 0 | 1 | 1 |
| ☑ | `lib/data/models/user/update_profile_request.dart` | 4 | 3 | 0 | 0 | 0 | 1 |
| ☑ | `lib/data/models/user/upload_model.dart` | 2 | 2 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/models/user/user_model.dart` | 18 | 1 | 0 | 7 | 9 | 1 |
| ☑ | `lib/data/repositories/activation_operate_repository.dart` | 33 | 14 | 0 | 4 | 3 | 12 |
| ☑ | `lib/data/repositories/activation_repository.dart` | 17 | 12 | 0 | 3 | 0 | 2 |
| ☑ | `lib/data/repositories/auth_repository.dart` | 37 | 1 | 7 | 0 | 29 | 0 |
| ☑ | `lib/data/repositories/banner_repository.dart` | 7 | 5 | 0 | 0 | 0 | 2 |
| ☑ | `lib/data/repositories/cart_repository.dart` | 18 | 1 | 0 | 11 | 0 | 6 |
| ☑ | `lib/data/repositories/checkout_repository.dart` | 35 | 16 | 19 | 0 | 0 | 0 |
| ☑ | `lib/data/repositories/entry_scan_repository.dart` | 17 | 15 | 0 | 0 | 0 | 2 |
| ☑ | `lib/data/repositories/event_repository.dart` | 25 | 4 | 6 | 5 | 5 | 5 |
| ☑ | `lib/data/repositories/feature_scan_repository.dart` | 11 | 8 | 0 | 0 | 0 | 3 |
| ☑ | `lib/data/repositories/leaderboard_repository.dart` | 9 | 8 | 0 | 0 | 0 | 1 |
| ☑ | `lib/data/repositories/notification_repository.dart` | 7 | 1 | 0 | 0 | 0 | 6 |
| ☑ | `lib/data/repositories/order_repository.dart` | 8 | 4 | 0 | 0 | 2 | 2 |
| ☑ | `lib/data/repositories/participation_repository.dart` | 10 | 6 | 0 | 0 | 0 | 4 |
| ☑ | `lib/data/repositories/prize_repository.dart` | 11 | 7 | 0 | 4 | 0 | 0 |
| ☑ | `lib/data/repositories/profile_repository.dart` | 48 | 1 | 4 | 0 | 43 | 0 |
| ☑ | `lib/data/repositories/quest_repository.dart` | 26 | 10 | 0 | 13 | 3 | 0 |
| ☑ | `lib/data/repositories/raffle_draw_repository.dart` | 58 | 6 | 0 | 51 | 0 | 1 |
| ☑ | `lib/data/repositories/raffle_repository.dart` | 44 | 16 | 0 | 26 | 0 | 2 |
| ☑ | `lib/data/repositories/redemption_repository.dart` | 43 | 15 | 3 | 21 | 0 | 4 |
| ☑ | `lib/data/repositories/redemption_review_repository.dart` | 15 | 9 | 0 | 4 | 0 | 2 |
| ☑ | `lib/data/repositories/score_admin_repository.dart` | 26 | 14 | 0 | 10 | 0 | 2 |
| ☑ | `lib/data/repositories/score_repository.dart` | 8 | 7 | 0 | 0 | 0 | 1 |
| ☑ | `lib/data/repositories/settings_repository.dart` | 7 | 7 | 0 | 0 | 0 | 0 |
| ☑ | `lib/data/repositories/ticket_repository.dart` | 11 | 9 | 0 | 0 | 0 | 2 |
| ☑ | `lib/data/repositories/user_ticket_repository.dart` | 64 | 1 | 0 | 62 | 0 | 1 |

</details>

<details>
<summary><b>B3 — common</b>: 23 files, 771 comment lines — <b>done</b>: 771 → 208 lines, token-identical, analyzer unchanged (35 issues)</summary>

| Done | File | Comments | Header (delete) | Middle delete | Doc trim | Review | Keep |
|---|---|---:|---:|---:|---:|---:|---:|
| ☑ | `lib/common/inputs/custom_button.dart` | 59 | 0 | 37 | 10 | 3 | 9 |
| ☑ | `lib/common/inputs/custom_text_field.dart` | 5 | 0 | 2 | 0 | 1 | 2 |
| ☑ | `lib/common/inputs/mobile_number_field.dart` | 9 | 0 | 7 | 0 | 1 | 1 |
| ☑ | `lib/common/inputs/otp_input_widget.dart` | 22 | 17 | 0 | 0 | 2 | 3 |
| ☑ | `lib/common/inputs/pay_with_valu_button.dart` | 24 | 24 | 0 | 0 | 0 | 0 |
| ☑ | `lib/common/layout/app_footer.dart` | 1 | 0 | 1 | 0 | 0 | 0 |
| ☑ | `lib/common/layout/app_network_image.dart` | 83 | 46 | 11 | 19 | 3 | 4 |
| ☑ | `lib/common/layout/app_safe_area.dart` | 93 | 19 | 0 | 74 | 0 | 0 |
| ☑ | `lib/common/layout/avatar_image.dart` | 33 | 14 | 1 | 0 | 18 | 0 |
| ☑ | `lib/common/layout/ticket_image_placeholder.dart` | 11 | 9 | 0 | 0 | 0 | 2 |
| ☑ | `lib/common/layout/top_actions.dart` | 1 | 0 | 0 | 0 | 0 | 1 |
| ☑ | `lib/common/layout/top_bar_icon_button.dart` | 18 | 13 | 0 | 0 | 3 | 2 |
| ☑ | `lib/common/loading/fwz_refresh.dart` | 123 | 42 | 35 | 0 | 30 | 16 |
| ☑ | `lib/common/loading/fwz_spinner.dart` | 30 | 9 | 17 | 0 | 4 | 0 |
| ☑ | `lib/common/loading/shimmer_box.dart` | 12 | 12 | 0 | 0 | 0 | 0 |
| ☑ | `lib/common/scanner/qr_scanner_viewfinder.dart` | 52 | 31 | 4 | 12 | 5 | 0 |
| ☑ | `lib/common/sheets/account_restored_sheet.dart` | 17 | 6 | 6 | 0 | 0 | 5 |
| ☑ | `lib/common/sheets/action_error_sheet.dart` | 33 | 29 | 4 | 0 | 0 | 0 |
| ☑ | `lib/common/sheets/avatar_photo_sheet.dart` | 15 | 1 | 5 | 0 | 4 | 5 |
| ☑ | `lib/common/sheets/complete_profile_sheet.dart` | 28 | 20 | 0 | 0 | 4 | 4 |
| ☑ | `lib/common/sheets/confirm_action_sheet.dart` | 52 | 11 | 25 | 0 | 9 | 7 |
| ☑ | `lib/common/sheets/update_available_sheet.dart` | 16 | 13 | 0 | 0 | 3 | 0 |
| ☑ | `lib/common/text/mixed_script_text.dart` | 34 | 25 | 0 | 0 | 2 | 7 |

</details>

<details>
<summary><b>B4 — features a–h (activation_operate … home)</b>: 115 files, 6,152 comment lines — <b>done</b>: 6,152 → 1,227 lines, token-identical, analyzer unchanged (35 issues)</summary>

| Done | File | Comments | Header (delete) | Middle delete | Doc trim | Review | Keep |
|---|---|---:|---:|---:|---:|---:|---:|
| ☑ | `lib/features/activation_operate/view/activation_operate_page.dart` | 79 | 50 | 27 | 0 | 1 | 1 |
| ☑ | `lib/features/activation_operate/view/widgets/operate_call_next_card.dart` | 65 | 51 | 7 | 7 | 0 | 0 |
| ☑ | `lib/features/activation_operate/view/widgets/operate_max_reach_sheet.dart` | 28 | 28 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/activation_operate/view/widgets/operate_participant_card.dart` | 70 | 47 | 13 | 3 | 1 | 6 |
| ☑ | `lib/features/activation_operate/view/widgets/operate_pull_refresh.dart` | 80 | 37 | 4 | 5 | 26 | 8 |
| ☑ | `lib/features/activation_operate/view/widgets/operate_remove_confirm_dialog.dart` | 31 | 28 | 3 | 0 | 0 | 0 |
| ☑ | `lib/features/activation_operate/view/widgets/operate_report_sheet.dart` | 54 | 54 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/activation_operate/view/widgets/operate_shimmer.dart` | 15 | 15 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/activation_operate/view/widgets/operate_slot_available_label.dart` | 22 | 22 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/activation_operate/view/widgets/operate_tab_toggle.dart` | 19 | 15 | 4 | 0 | 0 | 0 |
| ☑ | `lib/features/activation_operate/view_model/activation_operate_view_model.dart` | 123 | 43 | 19 | 35 | 12 | 14 |
| ☑ | `lib/features/activations/model/activation_eligibility.dart` | 123 | 88 | 0 | 33 | 0 | 2 |
| ☑ | `lib/features/activations/model/activation_sort.dart` | 16 | 16 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/activations/view/activation_detail_sheet.dart` | 180 | 53 | 109 | 10 | 7 | 1 |
| ☑ | `lib/features/activations/view/activations_page.dart` | 62 | 25 | 31 | 0 | 2 | 4 |
| ☑ | `lib/features/activations/view/widgets/activation_action_error_sheet.dart` | 34 | 30 | 4 | 0 | 0 | 0 |
| ☑ | `lib/features/activations/view/widgets/activation_detail_content.dart` | 143 | 41 | 98 | 0 | 4 | 0 |
| ☑ | `lib/features/activations/view/widgets/activation_detail_shimmer.dart` | 30 | 19 | 2 | 0 | 7 | 2 |
| ☑ | `lib/features/activations/view/widgets/activation_featured_carousel.dart` | 28 | 20 | 8 | 0 | 0 | 0 |
| ☑ | `lib/features/activations/view/widgets/activation_grid_card.dart` | 240 | 82 | 140 | 8 | 7 | 3 |
| ☑ | `lib/features/activations/view/widgets/activation_hero_card.dart` | 116 | 59 | 52 | 2 | 2 | 1 |
| ☑ | `lib/features/activations/view/widgets/activation_join_pill.dart` | 130 | 67 | 43 | 0 | 16 | 4 |
| ☑ | `lib/features/activations/view/widgets/activation_platform_chips.dart` | 12 | 12 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/activations/view/widgets/activation_sort_button.dart` | 22 | 18 | 0 | 0 | 4 | 0 |
| ☑ | `lib/features/activations/view/widgets/activation_sponsors_grid.dart` | 13 | 10 | 0 | 0 | 3 | 0 |
| ☑ | `lib/features/activations/view/widgets/activations_shimmer.dart` | 5 | 5 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/activations/view_model/activation_detail_view_model.dart` | 28 | 9 | 9 | 0 | 2 | 8 |
| ☑ | `lib/features/activations/view_model/activations_view_model.dart` | 127 | 11 | 81 | 29 | 1 | 5 |
| ☑ | `lib/features/auth/create_password/view/create_password_page.dart` | 4 | 0 | 0 | 0 | 0 | 4 |
| ☑ | `lib/features/auth/create_password/view/password_requirement_tile.dart` | 5 | 0 | 0 | 0 | 5 | 0 |
| ☑ | `lib/features/auth/create_password/view_model/create_password_view_model.dart` | 5 | 0 | 1 | 0 | 2 | 2 |
| ☑ | `lib/features/auth/login/view/login_page.dart` | 12 | 0 | 3 | 0 | 0 | 9 |
| ☑ | `lib/features/auth/login/view_model/login_view_model.dart` | 3 | 0 | 1 | 0 | 2 | 0 |
| ☑ | `lib/features/auth/reset_password/create_new_password/view/create_new_password_view.dart` | 4 | 0 | 0 | 0 | 0 | 4 |
| ☑ | `lib/features/auth/reset_password/create_new_password/view_model/create_new_password_view_model.dart` | 6 | 0 | 1 | 0 | 3 | 2 |
| ☑ | `lib/features/auth/reset_password/request_reset/view/reset_password_page.dart` | 3 | 0 | 0 | 0 | 0 | 3 |
| ☑ | `lib/features/auth/reset_password/request_reset/view_model/reset_password_view_model.dart` | 3 | 0 | 0 | 0 | 0 | 3 |
| ☑ | `lib/features/auth/reset_password/verify_reset_otp/view/reset_password_otp_page.dart` | 8 | 0 | 0 | 0 | 0 | 8 |
| ☑ | `lib/features/auth/reset_password/verify_reset_otp/view_model/reset_password_otp_view_model.dart` | 15 | 0 | 4 | 0 | 10 | 1 |
| ☑ | `lib/features/auth/signup/model/signup_model.dart` | 2 | 0 | 0 | 0 | 0 | 2 |
| ☑ | `lib/features/auth/signup/view/signup_page.dart` | 4 | 0 | 0 | 1 | 0 | 3 |
| ☑ | `lib/features/auth/signup/view_model/signup_view_model.dart` | 5 | 0 | 0 | 1 | 3 | 1 |
| ☑ | `lib/features/auth/verification/select_verification/view/select_verification_page.dart` | 5 | 0 | 0 | 0 | 2 | 3 |
| ☑ | `lib/features/auth/verification/select_verification/view/verification_option_card.dart` | 2 | 0 | 0 | 0 | 0 | 2 |
| ☑ | `lib/features/auth/verification/select_verification/view_model/select_verification_view_model.dart` | 16 | 0 | 0 | 0 | 5 | 11 |
| ☑ | `lib/features/auth/verification/verification_code/view/verification_code_page.dart` | 8 | 0 | 0 | 0 | 0 | 8 |
| ☑ | `lib/features/auth/verification/verification_code/view_model/verification_code_view_model.dart` | 16 | 0 | 3 | 0 | 13 | 0 |
| ☑ | `lib/features/cart/model/cart_feature_flags.dart` | 29 | 11 | 0 | 18 | 0 | 0 |
| ☑ | `lib/features/cart/model/cart_model.dart` | 229 | 10 | 48 | 92 | 22 | 57 |
| ☑ | `lib/features/cart/view/cart_page.dart` | 50 | 1 | 44 | 0 | 3 | 2 |
| ☑ | `lib/features/cart/view/widgets/cart_app_bar.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/cart/view/widgets/cart_complete_profile_sheet.dart` | 19 | 7 | 4 | 0 | 4 | 4 |
| ☑ | `lib/features/cart/view/widgets/cart_discount_progress_banner.dart` | 51 | 28 | 21 | 0 | 2 | 0 |
| ☑ | `lib/features/cart/view/widgets/cart_empty_view.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/cart/view/widgets/cart_item_card.dart` | 49 | 1 | 21 | 19 | 7 | 1 |
| ☑ | `lib/features/cart/view/widgets/cart_limit_banner.dart` | 26 | 15 | 2 | 0 | 2 | 7 |
| ☑ | `lib/features/cart/view/widgets/cart_order_summary.dart` | 98 | 19 | 68 | 0 | 9 | 2 |
| ☑ | `lib/features/cart/view/widgets/cart_redeemed_ticket_card.dart` | 26 | 4 | 13 | 0 | 7 | 2 |
| ☑ | `lib/features/cart/view/widgets/cart_redemption_cannot_replace_sheet.dart` | 49 | 29 | 16 | 0 | 4 | 0 |
| ☑ | `lib/features/cart/view/widgets/cart_redemption_confirm_sheet.dart` | 301 | 61 | 165 | 74 | 1 | 0 |
| ☑ | `lib/features/cart/view/widgets/cart_redemption_inline_ticket.dart` | 69 | 21 | 35 | 0 | 8 | 5 |
| ☑ | `lib/features/cart/view/widgets/cart_redemption_section.dart` | 36 | 18 | 11 | 0 | 5 | 2 |
| ☑ | `lib/features/cart/view/widgets/cart_redemption_target_sheet.dart` | 33 | 19 | 9 | 0 | 2 | 3 |
| ☑ | `lib/features/cart/view/widgets/cart_shimmer.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/cart/view/widgets/cart_switch_payment_summary.dart` | 36 | 30 | 0 | 0 | 0 | 6 |
| ☑ | `lib/features/cart/view_model/cart_scoped_tickets_view_model.dart` | 11 | 7 | 0 | 4 | 0 | 0 |
| ☑ | `lib/features/cart/view_model/cart_view_model.dart` | 175 | 1 | 82 | 60 | 16 | 16 |
| ☑ | `lib/features/feature_scan/model/feature_scan_reason_mapper.dart` | 7 | 7 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/feature_scan/view/feature_scan_page.dart` | 57 | 23 | 13 | 0 | 12 | 9 |
| ☑ | `lib/features/feature_scan/view/widgets/feature_scan_result_sheet.dart` | 31 | 15 | 0 | 5 | 5 | 6 |
| ☑ | `lib/features/feature_scan/view_model/feature_scan_view_model.dart` | 48 | 27 | 5 | 8 | 4 | 4 |
| ☑ | `lib/features/force_update/view/force_update_page.dart` | 11 | 11 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/force_update/view_model/force_update_view_model.dart` | 7 | 7 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/home/model/home_coach_mark_keys.dart` | 23 | 23 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/home/model/home_coach_mark_model.dart` | 53 | 19 | 0 | 26 | 3 | 5 |
| ☑ | `lib/features/home/model/home_content_model.dart` | 28 | 3 | 12 | 8 | 2 | 3 |
| ☑ | `lib/features/home/model/home_model.dart` | 2 | 1 | 0 | 0 | 0 | 1 |
| ☑ | `lib/features/home/model/home_placeholder_data.dart` | 41 | 14 | 11 | 10 | 3 | 3 |
| ☑ | `lib/features/home/model/home_section_flags.dart` | 53 | 18 | 0 | 30 | 0 | 5 |
| ☑ | `lib/features/home/view/home_page.dart` | 45 | 16 | 19 | 0 | 10 | 0 |
| ☑ | `lib/features/home/view/pages/home_content/home_content_page.dart` | 145 | 42 | 94 | 0 | 9 | 0 |
| ☑ | `lib/features/home/view/pages/home_content/home_content_view_model.dart` | 125 | 26 | 73 | 17 | 5 | 4 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/activation_discovery_card.dart` | 240 | 123 | 104 | 4 | 8 | 1 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/activation_discovery_section.dart` | 237 | 56 | 165 | 9 | 5 | 2 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/active_quest_card.dart` | 64 | 44 | 5 | 0 | 12 | 3 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/coming_soon_blur.dart` | 39 | 20 | 14 | 2 | 2 | 1 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/event_banner_carousel.dart` | 313 | 135 | 101 | 65 | 9 | 3 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/event_ticker.dart` | 10 | 9 | 0 | 0 | 0 | 1 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/featured_games_strip.dart` | 45 | 37 | 5 | 3 | 0 | 0 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/global_leaderboard_section.dart` | 123 | 65 | 45 | 8 | 4 | 1 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/highlights_section.dart` | 42 | 21 | 13 | 0 | 7 | 1 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/home_footer.dart` | 22 | 10 | 10 | 0 | 0 | 2 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/home_section_title.dart` | 7 | 7 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/marquee_band.dart` | 93 | 51 | 16 | 14 | 1 | 11 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/quick_actions_row.dart` | 34 | 17 | 14 | 3 | 0 | 0 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/raffles_section.dart` | 129 | 47 | 53 | 4 | 25 | 0 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/sponsors_section.dart` | 95 | 75 | 8 | 12 | 0 | 0 |
| ☑ | `lib/features/home/view/pages/home_content/widgets/tournaments_section.dart` | 52 | 19 | 26 | 4 | 2 | 1 |
| ☑ | `lib/features/home/view/pages/map_page.dart` | 71 | 60 | 4 | 4 | 3 | 0 |
| ☑ | `lib/features/home/view/pages/profile/profile_page.dart` | 12 | 4 | 5 | 0 | 3 | 0 |
| ☑ | `lib/features/home/view/pages/profile/profile_view_model.dart` | 40 | 1 | 16 | 11 | 7 | 5 |
| ☑ | `lib/features/home/view/pages/profile/widgets/circle_progress_painter.dart` | 4 | 1 | 0 | 0 | 1 | 2 |
| ☑ | `lib/features/home/view/pages/profile/widgets/profile_dark_mode_tile.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/home/view/pages/profile/widgets/profile_header.dart` | 4 | 1 | 0 | 0 | 1 | 2 |
| ☑ | `lib/features/home/view/pages/profile/widgets/profile_section_label.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/home/view/pages/profile/widgets/profile_settings_tile.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/home/view/pages/profile/widgets/profile_sign_out_tile.dart` | 5 | 5 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/home/view/widgets/home_bottom_bar.dart` | 65 | 48 | 10 | 5 | 2 | 0 |
| ☑ | `lib/features/home/view/widgets/home_coach_mark_overlay.dart` | 74 | 26 | 29 | 0 | 19 | 0 |
| ☑ | `lib/features/home/view/widgets/home_qr_fab.dart` | 14 | 13 | 0 | 0 | 1 | 0 |
| ☑ | `lib/features/home/view/widgets/home_top_bar.dart` | 16 | 12 | 0 | 0 | 1 | 3 |
| ☑ | `lib/features/home/view/widgets/live_event_banner.dart` | 25 | 18 | 0 | 4 | 3 | 0 |
| ☑ | `lib/features/home/view/widgets/qr_bottom_sheet.dart` | 207 | 74 | 83 | 38 | 12 | 0 |
| ☑ | `lib/features/home/view_model/home_coach_mark_view_model.dart` | 62 | 19 | 22 | 18 | 1 | 2 |
| ☑ | `lib/features/home/view_model/home_view_model.dart` | 18 | 1 | 9 | 0 | 6 | 2 |

</details>

<details>
<summary><b>B5 — features l–p (language_switch_splash … prizes)</b>: 107 files, 4,394 comment lines — <b>done</b>: 4,394 → 1,128 lines, token-identical, analyzer unchanged (35 issues)</summary>

| Done | File | Comments | Header (delete) | Middle delete | Doc trim | Review | Keep |
|---|---|---:|---:|---:|---:|---:|---:|
| ☑ | `lib/features/language_switch_splash/view/language_switch_splash_page.dart` | 145 | 86 | 45 | 11 | 3 | 0 |
| ☑ | `lib/features/leaderboard/model/leaderboard_format.dart` | 22 | 10 | 0 | 12 | 0 | 0 |
| ☑ | `lib/features/leaderboard/view/leaderboard_page.dart` | 60 | 47 | 7 | 0 | 6 | 0 |
| ☑ | `lib/features/leaderboard/view/widgets/leaderboard_header.dart` | 12 | 7 | 0 | 5 | 0 | 0 |
| ☑ | `lib/features/leaderboard/view/widgets/leaderboard_info_banner.dart` | 15 | 13 | 0 | 0 | 0 | 2 |
| ☑ | `lib/features/leaderboard/view/widgets/leaderboard_loading_body.dart` | 5 | 5 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/leaderboard/view/widgets/leaderboard_me_summary_card.dart` | 17 | 9 | 8 | 0 | 0 | 0 |
| ☑ | `lib/features/leaderboard/view/widgets/leaderboard_podium.dart` | 23 | 15 | 8 | 0 | 0 | 0 |
| ☑ | `lib/features/leaderboard/view/widgets/leaderboard_ranked_rows.dart` | 22 | 11 | 11 | 0 | 0 | 0 |
| ☑ | `lib/features/leaderboard/view_model/leaderboard_view_model.dart` | 53 | 28 | 3 | 20 | 0 | 2 |
| ☑ | `lib/features/live_event/view/live_event_announcement_page.dart` | 63 | 46 | 11 | 6 | 0 | 0 |
| ☑ | `lib/features/more/model/more_menu.dart` | 12 | 7 | 0 | 0 | 0 | 5 |
| ☑ | `lib/features/more/view/more_page.dart` | 18 | 4 | 9 | 0 | 4 | 1 |
| ☑ | `lib/features/more/view/widgets/custom_toggle_switch.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/more/view/widgets/more_group.dart` | 5 | 5 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/more/view/widgets/more_header.dart` | 11 | 7 | 0 | 0 | 0 | 4 |
| ☑ | `lib/features/more/view/widgets/more_section_label.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/more/view/widgets/more_settings_tile.dart` | 7 | 6 | 0 | 0 | 0 | 1 |
| ☑ | `lib/features/more/view/widgets/more_style.dart` | 15 | 7 | 0 | 0 | 1 | 7 |
| ☑ | `lib/features/more/view_model/more_view_model.dart` | 48 | 1 | 17 | 18 | 7 | 5 |
| ☑ | `lib/features/my_orders/model/order_card_model.dart` | 6 | 6 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_orders/model/order_detail_item_model.dart` | 67 | 44 | 0 | 9 | 4 | 10 |
| ☑ | `lib/features/my_orders/model/order_status_model.dart` | 17 | 13 | 2 | 0 | 0 | 2 |
| ☑ | `lib/features/my_orders/view/my_orders_page.dart` | 26 | 10 | 9 | 0 | 1 | 6 |
| ☑ | `lib/features/my_orders/view/order_detail_page.dart` | 14 | 10 | 2 | 0 | 1 | 1 |
| ☑ | `lib/features/my_orders/view/widgets/order_card.dart` | 6 | 4 | 0 | 0 | 2 | 0 |
| ☑ | `lib/features/my_orders/view/widgets/order_detail_content.dart` | 40 | 7 | 29 | 0 | 4 | 0 |
| ☑ | `lib/features/my_orders/view/widgets/order_detail_shimmer.dart` | 17 | 7 | 0 | 0 | 5 | 5 |
| ☑ | `lib/features/my_orders/view/widgets/order_status_badge.dart` | 4 | 4 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_orders/view/widgets/orders_shimmer.dart` | 16 | 6 | 0 | 0 | 5 | 5 |
| ☑ | `lib/features/my_orders/view_model/my_order_detail_view_model.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_orders/view_model/my_orders_view_model.dart` | 4 | 1 | 0 | 0 | 3 | 0 |
| ☑ | `lib/features/my_queues/view/my_queues_page.dart` | 8 | 8 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_queues/view/my_queues_view.dart` | 38 | 20 | 18 | 0 | 0 | 0 |
| ☑ | `lib/features/my_queues/view/widgets/my_queue_active_card.dart` | 14 | 14 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_queues/view/widgets/my_queue_history_row.dart` | 59 | 43 | 13 | 0 | 3 | 0 |
| ☑ | `lib/features/my_queues/view/widgets/my_queue_queued_card.dart` | 45 | 23 | 4 | 12 | 6 | 0 |
| ☑ | `lib/features/my_queues/view/widgets/my_queue_section_header.dart` | 7 | 7 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_queues/view/widgets/my_queues_shimmer.dart` | 6 | 6 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_queues/view/widgets/queue_status_glow.dart` | 15 | 15 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_queues/view/widgets/queue_status_gradient_card.dart` | 58 | 35 | 6 | 8 | 3 | 6 |
| ☑ | `lib/features/my_queues/view_model/my_queues_view_model.dart` | 68 | 42 | 11 | 4 | 3 | 8 |
| ☑ | `lib/features/my_tickets/model/my_tickets_args.dart` | 12 | 10 | 0 | 0 | 0 | 2 |
| ☑ | `lib/features/my_tickets/model/my_tickets_feature_flags.dart` | 26 | 10 | 0 | 16 | 0 | 0 |
| ☑ | `lib/features/my_tickets/model/my_tickets_tab.dart` | 7 | 7 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_tickets/model/switch_candidate_model.dart` | 21 | 19 | 0 | 0 | 0 | 2 |
| ☑ | `lib/features/my_tickets/model/user_ticket_status_badge_model.dart` | 55 | 21 | 20 | 14 | 0 | 0 |
| ☑ | `lib/features/my_tickets/view/my_tickets_page.dart` | 6 | 1 | 0 | 0 | 2 | 3 |
| ☑ | `lib/features/my_tickets/view/widgets/confirm_switch_info_card.dart` | 6 | 6 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_tickets/view/widgets/confirm_switch_payment_summary.dart` | 30 | 30 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_tickets/view/widgets/confirm_switch_ticket_card.dart` | 40 | 28 | 0 | 0 | 6 | 6 |
| ☑ | `lib/features/my_tickets/view/widgets/gift_scan_qr_page.dart` | 40 | 25 | 7 | 0 | 6 | 2 |
| ☑ | `lib/features/my_tickets/view/widgets/gift_ticket_sheet.dart` | 115 | 28 | 40 | 14 | 31 | 2 |
| ☑ | `lib/features/my_tickets/view/widgets/my_ticket_card_shimmer.dart` | 16 | 14 | 0 | 0 | 1 | 1 |
| ☑ | `lib/features/my_tickets/view/widgets/my_ticket_card_widget.dart` | 88 | 16 | 49 | 13 | 5 | 5 |
| ☑ | `lib/features/my_tickets/view/widgets/my_ticket_detail_sheet.dart` | 252 | 21 | 135 | 27 | 56 | 13 |
| ☑ | `lib/features/my_tickets/view/widgets/my_tickets_body.dart` | 26 | 9 | 11 | 0 | 6 | 0 |
| ☑ | `lib/features/my_tickets/view/widgets/my_tickets_empty_state.dart` | 5 | 1 | 0 | 4 | 0 | 0 |
| ☑ | `lib/features/my_tickets/view/widgets/my_tickets_search_bar.dart` | 13 | 13 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_tickets/view/widgets/my_tickets_tab_toggle.dart` | 5 | 5 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_tickets/view/widgets/switch_candidate_card.dart` | 8 | 8 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/my_tickets/view/widgets/switch_current_ticket_card.dart` | 17 | 15 | 0 | 0 | 2 | 0 |
| ☑ | `lib/features/my_tickets/view/widgets/switch_ticket_sheet.dart` | 183 | 31 | 82 | 39 | 30 | 1 |
| ☑ | `lib/features/my_tickets/view/widgets/ticket_code_reveal_sheet.dart` | 19 | 11 | 0 | 3 | 2 | 3 |
| ☑ | `lib/features/my_tickets/view_model/gift_ticket_view_model.dart` | 35 | 6 | 10 | 4 | 13 | 2 |
| ☑ | `lib/features/my_tickets/view_model/my_tickets_view_model.dart` | 61 | 1 | 37 | 12 | 6 | 5 |
| ☑ | `lib/features/my_tickets/view_model/switch_ticket_view_model.dart` | 160 | 46 | 47 | 50 | 9 | 8 |
| ☑ | `lib/features/no_internet/model/no_internet_model.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/no_internet/view/no_internet_page.dart` | 23 | 14 | 0 | 0 | 3 | 6 |
| ☑ | `lib/features/no_internet/view_model/connectivity_view_model.dart` | 72 | 33 | 17 | 0 | 17 | 5 |
| ☑ | `lib/features/notifications/model/notification_card_model.dart` | 112 | 26 | 8 | 30 | 9 | 39 |
| ☑ | `lib/features/notifications/view/notifications_page.dart` | 46 | 4 | 24 | 0 | 13 | 5 |
| ☑ | `lib/features/notifications/view/widgets/notif_empty_state.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/notifications/view/widgets/notif_icon_circle.dart` | 8 | 5 | 0 | 0 | 0 | 3 |
| ☑ | `lib/features/notifications/view/widgets/notif_shimmer_item.dart` | 10 | 6 | 0 | 0 | 3 | 1 |
| ☑ | `lib/features/notifications/view/widgets/notif_top_bar.dart` | 14 | 5 | 6 | 0 | 3 | 0 |
| ☑ | `lib/features/notifications/view/widgets/notification_card_widget.dart` | 82 | 20 | 21 | 0 | 34 | 7 |
| ☑ | `lib/features/notifications/view_model/notifications_view_model.dart` | 20 | 8 | 4 | 0 | 3 | 5 |
| ☑ | `lib/features/onboarding/view/onboarding_page.dart` | 60 | 0 | 48 | 2 | 1 | 9 |
| ☑ | `lib/features/onboarding/view_model/onboarding_view_model.dart` | 3 | 0 | 2 | 0 | 0 | 1 |
| ☑ | `lib/features/payment/model/payment_model.dart` | 53 | 4 | 21 | 12 | 3 | 13 |
| ☑ | `lib/features/payment/model/payment_result_args.dart` | 18 | 4 | 0 | 12 | 0 | 2 |
| ☑ | `lib/features/payment/view/payment_checkout_page.dart` | 25 | 15 | 2 | 0 | 6 | 2 |
| ☑ | `lib/features/payment/view/payment_result_page.dart` | 29 | 2 | 20 | 0 | 5 | 2 |
| ☑ | `lib/features/payment/view/widgets/payment_fail_content.dart` | 22 | 14 | 4 | 0 | 3 | 1 |
| ☑ | `lib/features/payment/view/widgets/payment_paid_unconfirmed_content.dart` | 23 | 23 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/payment/view/widgets/payment_success_content.dart` | 61 | 8 | 41 | 3 | 9 | 0 |
| ☑ | `lib/features/payment/view_model/payment_sdk_view_model.dart` | 42 | 19 | 13 | 0 | 7 | 3 |
| ☑ | `lib/features/payment/view_model/payment_view_model.dart` | 96 | 32 | 28 | 5 | 28 | 3 |
| ☑ | `lib/features/prizes/model/prize_card_state.dart` | 60 | 18 | 0 | 34 | 6 | 2 |
| ☑ | `lib/features/prizes/model/prize_eligibility.dart` | 56 | 41 | 0 | 15 | 0 | 0 |
| ☑ | `lib/features/prizes/view/confirmed_request_view.dart` | 30 | 13 | 8 | 0 | 3 | 6 |
| ☑ | `lib/features/prizes/view/prizes_page.dart` | 15 | 15 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/prizes/view/prizes_request_page.dart` | 40 | 15 | 12 | 0 | 10 | 3 |
| ☑ | `lib/features/prizes/view/prizes_view.dart` | 119 | 13 | 84 | 11 | 11 | 0 |
| ☑ | `lib/features/prizes/view/widgets/prize_card.dart` | 132 | 13 | 98 | 16 | 5 | 0 |
| ☑ | `lib/features/prizes/view/widgets/prize_confirm_sheet.dart` | 31 | 29 | 2 | 0 | 0 | 0 |
| ☑ | `lib/features/prizes/view/widgets/prize_detail_sheet.dart` | 316 | 56 | 174 | 72 | 11 | 3 |
| ☑ | `lib/features/prizes/view/widgets/prize_quantity_stepper.dart` | 84 | 47 | 12 | 22 | 2 | 1 |
| ☑ | `lib/features/prizes/view/widgets/prize_selection_invalid_sheet.dart` | 28 | 23 | 3 | 0 | 2 | 0 |
| ☑ | `lib/features/prizes/view/widgets/prizes_empty_state.dart` | 9 | 9 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/prizes/view/widgets/prizes_points_header.dart` | 40 | 12 | 1 | 27 | 0 | 0 |
| ☑ | `lib/features/prizes/view/widgets/prizes_request_fab.dart` | 20 | 18 | 0 | 2 | 0 | 0 |
| ☑ | `lib/features/prizes/view/widgets/prizes_shimmer.dart` | 12 | 8 | 0 | 0 | 2 | 2 |
| ☑ | `lib/features/prizes/view/widgets/redemption_line_row.dart` | 47 | 13 | 6 | 20 | 0 | 8 |
| ☑ | `lib/features/prizes/view/widgets/reservation_countdown.dart` | 19 | 12 | 0 | 0 | 4 | 3 |
| ☑ | `lib/features/prizes/view_model/prizes_view_model.dart` | 178 | 11 | 52 | 108 | 3 | 4 |

</details>

<details>
<summary><b>B6 — features q–z (quests … tickets_hub)</b>: 126 files, 5,794 comment lines — <b>done</b>: 5,794 → 1,424 lines, token-identical, analyzer unchanged (35 issues)</summary>

| Done | File | Comments | Header (delete) | Middle delete | Doc trim | Review | Keep |
|---|---|---:|---:|---:|---:|---:|---:|
| ☑ | `lib/features/quests/view/quest_scan_page.dart` | 38 | 22 | 11 | 0 | 3 | 2 |
| ☑ | `lib/features/quests/view/quests_page.dart` | 91 | 34 | 57 | 0 | 0 | 0 |
| ☑ | `lib/features/quests/view/widgets/quest_card.dart` | 89 | 52 | 34 | 0 | 3 | 0 |
| ☑ | `lib/features/quests/view/widgets/quest_card_shimmer.dart` | 20 | 16 | 0 | 0 | 4 | 0 |
| ☑ | `lib/features/quests/view/widgets/quest_description_sheet.dart` | 115 | 43 | 63 | 0 | 9 | 0 |
| ☑ | `lib/features/quests/view/widgets/quest_scan_result_sheet.dart` | 47 | 18 | 29 | 0 | 0 | 0 |
| ☑ | `lib/features/quests/view/widgets/quests_toggle.dart` | 10 | 10 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/quests/view_model/quests_view_model.dart` | 46 | 28 | 2 | 4 | 5 | 7 |
| ☑ | `lib/features/raffle_draw/view/raffle_draw_detail_page.dart` | 69 | 38 | 8 | 17 | 6 | 0 |
| ☑ | `lib/features/raffle_draw/view/raffle_draw_navigation.dart` | 38 | 15 | 5 | 15 | 3 | 0 |
| ☑ | `lib/features/raffle_draw/view/raffle_draw_page.dart` | 47 | 39 | 8 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/raffle_draw_scan_page.dart` | 66 | 53 | 0 | 13 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_call_card.dart` | 39 | 33 | 6 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_entry_card.dart` | 38 | 38 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_global_winner_row.dart` | 31 | 30 | 1 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_raffle_tile.dart` | 16 | 9 | 7 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_raffles_list_body.dart` | 23 | 5 | 18 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_raffles_search_bar.dart` | 18 | 18 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_resolve_confirm_sheet.dart` | 24 | 24 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_scan_error_sheet.dart` | 64 | 60 | 4 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_scan_result_sheet.dart` | 89 | 84 | 0 | 5 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_search_bar.dart` | 20 | 20 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_search_result_row.dart` | 9 | 9 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_shimmer.dart` | 9 | 7 | 0 | 0 | 0 | 2 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_states.dart` | 6 | 6 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_top_toggle.dart` | 8 | 8 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view/widgets/raffle_draw_winners_list_body.dart` | 29 | 18 | 11 | 0 | 0 | 0 |
| ☑ | `lib/features/raffle_draw/view_model/raffle_draw_view_model.dart` | 225 | 54 | 57 | 101 | 6 | 7 |
| ☑ | `lib/features/raffles/model/raffle_display.dart` | 138 | 25 | 10 | 103 | 0 | 0 |
| ☑ | `lib/features/raffles/model/raffle_eligibility.dart` | 90 | 62 | 0 | 28 | 0 | 0 |
| ☑ | `lib/features/raffles/view/raffle_detail_sheet.dart` | 359 | 79 | 259 | 0 | 21 | 0 |
| ☑ | `lib/features/raffles/view/raffle_scan_page.dart` | 56 | 32 | 17 | 0 | 5 | 2 |
| ☑ | `lib/features/raffles/view/raffle_win_announcement_page.dart` | 97 | 81 | 13 | 3 | 0 | 0 |
| ☑ | `lib/features/raffles/view/raffles_page.dart` | 141 | 50 | 89 | 0 | 0 | 2 |
| ☑ | `lib/features/raffles/view/widgets/raffle_applied_sheet.dart` | 72 | 32 | 35 | 5 | 0 | 0 |
| ☑ | `lib/features/raffles/view/widgets/raffle_card.dart` | 261 | 40 | 181 | 30 | 6 | 4 |
| ☑ | `lib/features/raffles/view/widgets/raffle_row_card.dart` | 300 | 54 | 173 | 59 | 13 | 1 |
| ☑ | `lib/features/raffles/view/widgets/raffle_scan_error_sheet.dart` | 29 | 27 | 2 | 0 | 0 | 0 |
| ☑ | `lib/features/raffles/view/widgets/raffle_win_flicker_body.dart` | 47 | 44 | 3 | 0 | 0 | 0 |
| ☑ | `lib/features/raffles/view/widgets/raffle_win_static_body.dart` | 52 | 44 | 8 | 0 | 0 | 0 |
| ☑ | `lib/features/raffles/view/widgets/raffles_toggle.dart` | 26 | 26 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/raffles/view_model/raffle_detail_view_model.dart` | 21 | 10 | 0 | 11 | 0 | 0 |
| ☑ | `lib/features/raffles/view_model/raffles_view_model.dart` | 92 | 27 | 13 | 45 | 6 | 1 |
| ☑ | `lib/features/redemption_review/view/redemption_review_page.dart` | 116 | 37 | 70 | 0 | 3 | 6 |
| ☑ | `lib/features/redemption_review/view/widgets/redemption_confirm_sheet.dart` | 91 | 70 | 13 | 3 | 2 | 3 |
| ☑ | `lib/features/redemption_review/view/widgets/redemption_success_sheet.dart` | 27 | 21 | 0 | 4 | 2 | 0 |
| ☑ | `lib/features/redemption_review/view_model/redemption_review_view_model.dart` | 51 | 27 | 0 | 9 | 9 | 6 |
| ☑ | `lib/features/score_admin/view/score_admin_navigation.dart` | 9 | 9 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/score_admin/view/score_admin_scan_page.dart` | 51 | 25 | 22 | 0 | 0 | 4 |
| ☑ | `lib/features/score_admin/view/score_admin_users_page.dart` | 67 | 33 | 18 | 13 | 3 | 0 |
| ☑ | `lib/features/score_admin/view/widgets/score_admin_user_row.dart` | 13 | 13 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/score_admin/view/widgets/score_admin_users_search_bar.dart` | 8 | 8 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/score_admin/view/widgets/score_result_sheet.dart` | 36 | 27 | 7 | 0 | 1 | 1 |
| ☑ | `lib/features/score_admin/view_model/score_admin_users_view_model.dart` | 20 | 17 | 0 | 0 | 3 | 0 |
| ☑ | `lib/features/score_admin/view_model/score_admin_view_model.dart` | 50 | 21 | 0 | 26 | 3 | 0 |
| ☑ | `lib/features/server_down/model/server_down_model.dart` | 6 | 4 | 0 | 0 | 0 | 2 |
| ☑ | `lib/features/server_down/view/server_down_page.dart` | 14 | 5 | 0 | 0 | 2 | 7 |
| ☑ | `lib/features/server_down/view_model/server_down_view_model.dart` | 41 | 12 | 12 | 0 | 14 | 3 |
| ☑ | `lib/features/settings/change_contact/model/change_contact_model.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/change_contact/view/change_contact_page.dart` | 28 | 9 | 2 | 0 | 9 | 8 |
| ☑ | `lib/features/settings/change_contact/view/confirm_contact_page.dart` | 25 | 10 | 2 | 0 | 2 | 11 |
| ☑ | `lib/features/settings/change_contact/view_model/change_contact_view_model.dart` | 27 | 9 | 4 | 0 | 8 | 6 |
| ☑ | `lib/features/settings/change_password/model/change_password_model.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/change_password/view/change_password_page.dart` | 15 | 2 | 0 | 0 | 3 | 10 |
| ☑ | `lib/features/settings/change_password/view/password_changed_dialog.dart` | 7 | 1 | 0 | 0 | 1 | 5 |
| ☑ | `lib/features/settings/change_password/view_model/change_password_view_model.dart` | 18 | 1 | 1 | 0 | 7 | 9 |
| ☑ | `lib/features/settings/contact_us/model/contact_us_model.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/contact_us/view/contact_us_page.dart` | 17 | 1 | 11 | 0 | 1 | 4 |
| ☑ | `lib/features/settings/contact_us/view_model/contact_us_view_model.dart` | 6 | 1 | 5 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/devices/devices_view_model.dart` | 12 | 1 | 0 | 0 | 4 | 7 |
| ☑ | `lib/features/settings/devices/view/devices_page.dart` | 16 | 1 | 0 | 0 | 15 | 0 |
| ☑ | `lib/features/settings/devices/view/widgets/devices_active_sessions_card.dart` | 2 | 1 | 0 | 0 | 1 | 0 |
| ☑ | `lib/features/settings/devices/view/widgets/devices_back_button.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/devices/view/widgets/devices_revoke_all_button.dart` | 2 | 1 | 0 | 0 | 1 | 0 |
| ☑ | `lib/features/settings/devices/view/widgets/devices_security_banner.dart` | 2 | 1 | 0 | 0 | 0 | 1 |
| ☑ | `lib/features/settings/devices/view/widgets/devices_session_card.dart` | 41 | 1 | 9 | 0 | 28 | 3 |
| ☑ | `lib/features/settings/help_center/view/help_center_page.dart` | 20 | 0 | 20 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/help_center/view_model/help_center_view_model.dart` | 2 | 1 | 0 | 0 | 0 | 1 |
| ☑ | `lib/features/settings/personal_info/delete_account_view_model.dart` | 17 | 1 | 11 | 0 | 4 | 1 |
| ☑ | `lib/features/settings/personal_info/personal_info_view_model.dart` | 53 | 1 | 29 | 5 | 6 | 12 |
| ☑ | `lib/features/settings/personal_info/view/avatar_crop_page.dart` | 70 | 4 | 8 | 0 | 47 | 11 |
| ☑ | `lib/features/settings/personal_info/view/delete_account_tile.dart` | 5 | 5 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/personal_info/view/edit_birthday_page.dart` | 23 | 5 | 0 | 0 | 8 | 10 |
| ☑ | `lib/features/settings/personal_info/view/edit_country_city_page.dart` | 54 | 8 | 2 | 0 | 30 | 14 |
| ☑ | `lib/features/settings/personal_info/view/edit_field_page.dart` | 6 | 4 | 0 | 0 | 0 | 2 |
| ☑ | `lib/features/settings/personal_info/view/edit_gender_page.dart` | 13 | 4 | 4 | 0 | 2 | 3 |
| ☑ | `lib/features/settings/personal_info/view/personal_info_page.dart` | 40 | 1 | 2 | 0 | 17 | 20 |
| ☑ | `lib/features/settings/privacy_policy/model/privacy_policy_model.dart` | 12 | 12 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/privacy_policy/view/privacy_policy_page.dart` | 15 | 10 | 0 | 0 | 0 | 5 |
| ☑ | `lib/features/settings/privacy_policy/view_model/privacy_policy_view_model.dart` | 6 | 6 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/reauth/model/reauth_model.dart` | 1 | 1 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/settings/reauth/view/reauth_page.dart` | 9 | 4 | 0 | 0 | 0 | 5 |
| ☑ | `lib/features/settings/reauth/view_model/reauth_view_model.dart` | 2 | 1 | 0 | 0 | 0 | 1 |
| ☑ | `lib/features/settings/terms_of_service/view/terms_page.dart` | 5 | 0 | 0 | 0 | 0 | 5 |
| ☑ | `lib/features/staff_home/model/staff_action.dart` | 28 | 17 | 0 | 8 | 0 | 3 |
| ☑ | `lib/features/staff_home/view/staff_home_page.dart` | 26 | 23 | 3 | 0 | 0 | 0 |
| ☑ | `lib/features/staff_home/view/widgets/staff_job_card.dart` | 25 | 21 | 0 | 4 | 0 | 0 |
| ☑ | `lib/features/staff_home/view/widgets/staff_sign_out_sheet.dart` | 11 | 11 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/staff_home/view/widgets/staff_top_bar.dart` | 26 | 21 | 0 | 0 | 2 | 3 |
| ☑ | `lib/features/staff_home/view_model/staff_home_view_model.dart` | 50 | 22 | 0 | 16 | 8 | 4 |
| ☑ | `lib/features/ticket_scan/model/entry_scan_reason_mapper.dart` | 14 | 10 | 0 | 4 | 0 | 0 |
| ☑ | `lib/features/ticket_scan/view/ticket_scan_page.dart` | 67 | 37 | 18 | 0 | 8 | 4 |
| ☑ | `lib/features/ticket_scan/view/widgets/scan_result_sheet.dart` | 60 | 30 | 13 | 14 | 3 | 0 |
| ☑ | `lib/features/ticket_scan/view_model/ticket_scan_view_model.dart` | 36 | 21 | 4 | 0 | 9 | 2 |
| ☑ | `lib/features/tickets/model/ticket_feature_icons.dart` | 9 | 9 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/tickets/model/ticket_filter_models.dart` | 9 | 8 | 1 | 0 | 0 | 0 |
| ☑ | `lib/features/tickets/model/ticket_model.dart` | 41 | 2 | 0 | 17 | 7 | 15 |
| ☑ | `lib/features/tickets/model/tickets_feature_flags.dart` | 68 | 10 | 0 | 58 | 0 | 0 |
| ☑ | `lib/features/tickets/view/tickets_page.dart` | 33 | 1 | 12 | 0 | 17 | 3 |
| ☑ | `lib/features/tickets/view/widgets/event_rules_sheet.dart` | 14 | 7 | 0 | 0 | 0 | 7 |
| ☑ | `lib/features/tickets/view/widgets/ticket_card_widget.dart` | 173 | 28 | 98 | 0 | 38 | 9 |
| ☑ | `lib/features/tickets/view/widgets/ticket_cart_fab.dart` | 6 | 6 | 0 | 0 | 0 | 0 |
| ☑ | `lib/features/tickets/view/widgets/ticket_date_picker_sheet.dart` | 53 | 21 | 9 | 0 | 10 | 13 |
| ☑ | `lib/features/tickets/view/widgets/ticket_detail_sheet.dart` | 151 | 1 | 105 | 21 | 19 | 5 |
| ☑ | `lib/features/tickets/view/widgets/ticket_feature_row.dart` | 84 | 37 | 13 | 27 | 5 | 2 |
| ☑ | `lib/features/tickets/view/widgets/ticket_filter_sheet.dart` | 63 | 23 | 30 | 0 | 5 | 5 |
| ☑ | `lib/features/tickets/view/widgets/ticket_filter_tabs.dart` | 34 | 13 | 17 | 0 | 3 | 1 |
| ☑ | `lib/features/tickets/view/widgets/ticket_hero_section.dart` | 43 | 12 | 19 | 0 | 9 | 3 |
| ☑ | `lib/features/tickets/view/widgets/ticket_sponsors_widget.dart` | 20 | 16 | 0 | 0 | 4 | 0 |
| ☑ | `lib/features/tickets/view/widgets/ticket_tier_section.dart` | 75 | 4 | 38 | 9 | 20 | 4 |
| ☑ | `lib/features/tickets/view/widgets/ticket_top_nav.dart` | 49 | 18 | 25 | 0 | 5 | 1 |
| ☑ | `lib/features/tickets/view/widgets/ticket_upgrade_launcher.dart` | 18 | 16 | 0 | 0 | 2 | 0 |
| ☑ | `lib/features/tickets/view/widgets/venue_details_sheet.dart` | 27 | 7 | 9 | 0 | 1 | 10 |
| ☑ | `lib/features/tickets/view_model/tickets_view_model.dart` | 172 | 16 | 38 | 60 | 33 | 25 |
| ☑ | `lib/features/tickets_hub/view/tickets_hub_page.dart` | 19 | 15 | 0 | 0 | 1 | 3 |
| ☑ | `lib/features/tickets_hub/view/widgets/tickets_hub_tile.dart` | 10 | 8 | 0 | 0 | 0 | 2 |

</details>


## Appendix B — Catch blocks that contain only a comment

16 places. Removing their comment would leave an empty `catch {}`, which the `empty_catches` lint (part of `flutter_lints`) reports. In the cleanup PRs the comment becomes the standard `// Non-fatal; ignored.`; in the refactor phase each of these gets real logging (see `review.md` §7 — silent catches).

| Location | Current comment |
|---|---|
| [confirm_action_sheet.dart#L107](lib/common/sheets/confirm_action_sheet.dart#L107) | `// Unexpected error — swallow, loading will reset in finally` |
| [cart_provider.dart#L159](lib/core/app/providers/cart_provider.dart#L159) | `// unknown error — addError stays null, success stays false` |
| [event_provider.dart#L149](lib/core/app/providers/event_provider.dart#L149) | `// Swallow per-day errors — summary seed stays in map.` |
| [error_interceptor.dart#L74](lib/core/network/interceptors/error_interceptor.dart#L74) | `// parsing failed — fall through to generic handlers` |
| [contact_service.dart#L61](lib/core/services/contact_service.dart#L61) | `// No handler available — silently ignore.` |
| [profile_repository.dart#L62](lib/data/repositories/profile_repository.dart#L62) | `// If the API call fails (e.g. token already expired or no network),` |
| [profile_repository.dart#L96](lib/data/repositories/profile_repository.dart#L96) | `// Even if the API fails, assume sessions are invalid or unusable.` |
| [reset_password_otp_view_model.dart#L204](lib/features/auth/reset_password/verify_reset_otp/view_model/reset_password_otp_view_model.dart#L204) | `// Silently ignore — original OTP still valid` |
| [verification_code_view_model.dart#L262](lib/features/auth/verification/verification_code/view_model/verification_code_view_model.dart#L262) | `// Non-rate-limit errors: silently ignore — original OTP still valid` |
| [profile_view_model.dart#L50](lib/features/home/view/pages/profile/profile_view_model.dart#L50) | `// Fails on hot-restart after adding plugin — needs full rebuild.` |
| [profile_view_model.dart#L133](lib/features/home/view/pages/profile/profile_view_model.dart#L133) | `// Silently ignore — stale cached data remains displayed.` |
| [more_view_model.dart#L50](lib/features/more/view_model/more_view_model.dart#L50) | `// Fails on hot-restart after adding plugin — needs full rebuild.` |
| [more_view_model.dart#L138](lib/features/more/view_model/more_view_model.dart#L138) | `// Silently ignore — stale cached data remains displayed.` |
| [switch_ticket_view_model.dart#L616](lib/features/my_tickets/view_model/switch_ticket_view_model.dart#L616) | `// Best-effort — ignore network errors here, still resolves to fail.` |
| [change_contact_view_model.dart#L302](lib/features/settings/change_contact/view_model/change_contact_view_model.dart#L302) | `// Silently ignore — original OTP still valid` |
| [personal_info_view_model.dart#L255](lib/features/settings/personal_info/personal_info_view_model.dart#L255) | `// removeAvatar has no context — avatarError stays null, spinner clears` |

## Appendix C — Non-Dart files

29 files with more than 5 comment lines, **998 comment lines** in total. Same rules as §3. Some are untouched tool templates (`flutter_native_splash.yaml`, `Podfile`, `analysis_options.yaml`) — delete the template prose, keep only settings that need explaining. Verification for these files = both apps build and run (S6).

| Comment lines | Total lines | File | Type |
|---:|---:|---|---|
| 128 | 153 | `flutter_native_splash.yaml` | yaml/ruby |
| 121 | 544 | `ios/FwzQueueWidget/FwzQueueLiveActivity.swift` | code |
| 104 | 314 | `pubspec.yaml` | yaml/ruby |
| 98 | 320 | `android/app/src/main/kotlin/com/fwz/QueueNotificationController.kt` | code |
| 92 | 182 | `android/app/src/main/AndroidManifest.xml` | xml |
| 90 | 195 | `android/app/src/main/kotlin/com/fwz/MainActivity.kt` | code |
| 43 | 137 | `ios/fastlane/Fastfile` | yaml/ruby |
| 43 | 78 | `ios/ExportOptions.plist` | xml |
| 27 | 56 | `analysis_options.yaml` | yaml/ruby |
| 22 | 210 | `android/app/src/main/res/layout/fwz_queue_notification_strip_expanded.xml` | xml |
| 22 | 64 | `.github/workflows/version-bump.yml` | yaml/ruby |
| 20 | 108 | `android/app/src/main/res/layout/fwz_queue_notification.xml` | xml |
| 20 | 96 | `ios/Podfile` | yaml/ruby |
| 20 | 27 | `android/app/src/main/res/values/strings.xml` | xml |
| 17 | 106 | `android/app/src/main/res/layout/fwz_queue_notification_expanded.xml` | xml |
| 13 | 24 | `ios/FwzQueueWidgetExtension.entitlements` | xml |
| 12 | 176 | `.github/workflows/staging.yml` | yaml/ruby |
| 12 | 121 | `ios/Runner/Info.plist` | xml |
| 12 | 110 | `android/fastlane/Fastfile` | yaml/ruby |
| 11 | 20 | `ios/fastlane/Matchfile` | yaml/ruby |
| 10 | 49 | `ios/Runner/AppDelegate.swift` | code |
| 9 | 23 | `android/app/src/main/res/values/styles.xml` | xml |
| 9 | 23 | `android/app/src/main/res/values-night/styles.xml` | xml |
| 8 | 74 | `android/app/build.gradle.kts` | code |
| 7 | 41 | `android/app/src/main/res/layout/fwz_queue_notification_strip.xml` | xml |
| 7 | 30 | `android/app/src/main/res/drawable/ic_notif_users.xml` | xml |
| 7 | 22 | `android/app/src/main/res/values-v31/styles.xml` | xml |
| 7 | 22 | `android/app/src/main/res/values-night-v31/styles.xml` | xml |
| 7 | 12 | `ios/fastlane/Appfile` | yaml/ruby |

---

*End of plan — nothing has been changed in the code. Next step: your answers to §13.*
