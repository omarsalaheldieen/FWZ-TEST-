# Event theme refresh Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Pull-to-refresh on events home and on an event's home refetches event themes, inside the existing cache and throttle.

**Architecture:** A forced `refresh(themeIds)` on `EventThemesProvider` goes through `ThemeRepository` → `ApiCache` (10 s floor, shared requests). `EventsProvider` calls it on forced loads; the event home refresh list calls it for the open event.

**Tech Stack:** Flutter, ChangeNotifier providers, `ApiCache` / `CachedResource`.

**Spec:** `docs/superpowers/specs/2026-12-01-theme-refresh-design.md`

## Global Constraints

- No new cache policy or throttle; `CachePolicies.eventTheme` and `ApiCache.minRequestInterval` (10 s) stay as they are.
- No unit tests (project rule). Gate per task: tree-sitter parse of every changed file + `flutter analyze` in CI.
- Code comments follow `.claude/COMMENTS.md` (no dates, names, history). Keep each file's line endings (CRLF).
- Omar pushes; commits under `omar <omarsalah56er@gmail.com>`, no Claude trailer.

## Review Focus

- Pulling twice within 10 s → one theme request (ApiCache floor), no error.
- Refresh while the first background theme load is running → the forced load still reaches the network after it.
- Event with no `themeId` → refresh is a no-op, fallback theme stays.
- Theme request fails on refresh → logged, current theme stays (no fallback flash).
- Events list refresh with a new event's `themeId` → that theme loads too.

---

### Task 1: `EventThemesProvider.refresh` and forced load after a running one

**Files:**
- Modify: `lib/core/app/providers/event_themes_provider.dart`

**Interfaces:**
- Produces: `Future<void> refresh(Iterable<String?> themeIds)` — distinct, trimmed, non-empty ids → `load(id, force: true)`.
- Produces: `load(String id, {bool force = false})` — a forced call while a non-forced load of `id` is in flight waits for it, then runs its own forced `_load`; forced loads in flight are shared (`_forced` map).

- [ ] **Step 1:** Add `_forced` map; in `load`, when `force` return `_forced[id] ??= (_inFlight[id] ?? Future.value()).then((_) => _load(id, true)).whenComplete(() => _forced.remove(id))`, ignoring the earlier load's error (it already logged it).
- [ ] **Step 2:** Add `refresh` using the same id cleaning as `prefetch` (extract `_ids(Iterable<String?>)`).
- [ ] **Step 3:** Gate: tree-sitter parse OK.

### Task 2: Call it from the two refreshes

**Files:**
- Modify: `lib/core/app/providers/events_provider.dart` (`_fetch` `apply`)
- Modify: `lib/features/home/view/pages/home_content/home_content_page.dart` (`onRefresh` list)

**Interfaces:**
- Consumes: `EventThemesProvider.instance.refresh(Iterable<String?>)` from Task 1.

- [ ] **Step 1:** `EventsProvider._fetch`: `force ? refresh(ids) : prefetch(ids)` (both `unawaited`).
- [ ] **Step 2:** `home_content_page.dart`: add `EventThemesProvider.instance.refresh([EventProvider.instance.event?.themeId])` to the `Future.wait` list + import.
- [ ] **Step 3:** Gate: tree-sitter parse OK on both files; then commit Tasks 1–2 + spec/plan: `feat(theme): refetch event themes on pull-to-refresh`.
