# Event theme refresh — design

_2026-12-01. Owner: Omar. Status: approved._

## Intent

Pull-to-refresh on events home and on an event's home must reload event
themes from the backend like every other provider, so a theme edited in
the dashboard shows after a refresh instead of up to 10 min later. Same
cache and throttling as the rest of the app; no bypass.

## Today

- `ThemeRepository` reads through `CachedResource` / `ApiCache`: disk
  cache (`CachePolicies.eventTheme`, fresh 10 min, kept 30 days), shared
  in-flight requests, 10 s floor (`ApiCache.minRequestInterval`) between
  identical GETs even when forced, plus `RequestThrottleInterceptor`.
- `EventsProvider` calls `EventThemesProvider.prefetch(themeIds)` on every
  load, refresh included: never forced, so a fresh theme is not refetched.
- The event home refresh (`home_content_page.dart`, `FwzRefreshWrapper`)
  refreshes ~12 providers, not themes.
- `EventThemesProvider.load(id, force: true)` joins a load already in
  flight for that id even when that load was not forced.

## Goals / non-goals

- Goal: a refresh forces one theme request per distinct `themeId`,
  inside the existing cache rules (10 s floor, shared requests).
- Non-goal: new throttling, new cache policy, theme refresh on app resume
  or on a timer.
- Anti-goal: a refresh that sends more than one request per theme, or a
  refresh that hides the current theme (fallback flash) while loading.

## Approaches

1. **Chosen:** `EventThemesProvider.refresh(themeIds)` forcing each id
   through the repository, called from the two refreshes. Cache and
   throttle come for free from `ApiCache`.
2. Bypass (`live`) fetch on refresh: rejected, skips the throttle the
   request asks to keep.
3. Shorten `CachePolicies.eventTheme.freshFor`: rejected, more requests on
   every open and still not immediate on refresh.

## Design

- `EventThemesProvider.refresh(Iterable<String?> themeIds)`: distinct,
  non-empty ids → `load(id, force: true)`; returns when all finish.
- `load(id, force: true)` while a non-forced load of `id` is in flight:
  waits for it, then runs its own forced load (shared by later forced
  callers). A forced load in flight is joined by everyone.
- `EventsProvider._fetch`: `apply` calls `refresh(ids)` when `force`
  (pull-to-refresh / retry), else `prefetch(ids)`.
- Event home refresh list: add
  `EventThemesProvider.instance.refresh([EventProvider.instance.event?.themeId])`.
- Errors: logged, the current theme stays (as today).
