# FWZ Flutter App — Senior Tech-Lead Code Review (v2, written from scratch)

| | |
|---|---|
| **Date** | 2026-10-01 |
| **Branch / commit** | `staging` @ `15dfa09` |
| **Scope** | All of `lib/` (556 hand-written Dart files, 115,447 lines — generated `lib/l10n/*` excluded), `pubspec.yaml`, `analysis_options.yaml`, `test/`, Android/iOS config, Firebase rules, CI workflows, Fastlane, assets |
| **Method** | Every Dart file read (from a comment-stripped copy that keeps the original line numbers) + automated scans: comment classification, import graph (dead files), duplicate-widget inventory, l10n parity/usage, asset usage, anti-pattern counts + a dedicated security pass (auth/session, network, storage, routing, platform config, Firebase, CI/CD, git history) |
| **Rule** | **No code was changed.** This file is the plan. Nothing should be edited before the plan is agreed. |

**Severity:** 🔴 Critical (security / money / data loss — fix before the next release) · 🟠 High (user-visible bug or serious risk) · 🟡 Medium (maintainability / consistency) · 🟢 Low (polish)

**IDs** used everywhere in this document: `SEC-xx` security · `BUG-xx` correctness · `DUP-W/DUP-L` duplication · `INC-xx` inconsistency · `ARC-xx` architecture/MVVM · `CMT` comment cleanup.

---

## Table of contents

0. [Executive summary](#0-executive-summary)
1. [Security review](#1-security-review)
2. [Critical & high bugs](#2-critical--high-bugs)
3. [Duplicated widgets (same UI built many times)](#3-duplicated-widgets)
4. [Duplicated logic (non-UI)](#4-duplicated-logic-non-ui)
5. [Inconsistencies — same need, different implementation](#5-inconsistencies)
6. [MVVM & architecture violations](#6-mvvm--architecture)
7. [Other bad approaches & code smells](#7-other-bad-approaches--code-smells)
8. [Comment cleanup plan (over-commented code)](#8-comment-cleanup-plan)
9. [Target standards — what "professional" looks like here](#9-target-standards)
10. [Dead code, dependencies & assets](#10-dead-code-dependencies--assets)
11. [Execution roadmap](#11-execution-roadmap)
12. [What is already good (keep it)](#12-what-is-already-good)
- [Appendix A — Comment hotspots](#appendix-a--comment-hotspots)
- [Appendix B — Hardcoded user-facing English](#appendix-b--hardcoded-user-facing-english)
- [Appendix C — Status of the previous review (June 2026)](#appendix-c--status-of-the-previous-review-june-2026)

---

## 0. Executive summary

| Metric | Value |
|---|---|
| Hand-written Dart files / lines | **556 / 115,447** (the June review covered 271 / 52K — the app doubled since) |
| Comment lines | **25,065 = 21.7 % of all lines** (1 line in 5 is a comment) |
| Files that start with a comment block *before* their imports | **471 of 556** (8,783 lines) |
| Dated changelog lines inside code (`2026-xx-xx …`) | **1,611** in 312 files |
| Comment lines quoting chat requests (`Omar: "…"`) | **928** in 238 files |
| Widget classes | 717 — with **18 duplicated UI families** (§3) |
| ViewModels that depend on `BuildContext` | **33** |
| Dead Dart files (never imported) | **17 files (~2,600 lines)** + the rest of `features/more` (~620 lines) |
| Unused translation keys | **≈200** (in both `app_en.arb` and `app_ar.arb`) |
| Completely silent `catch (_)` blocks | **77** in 42 files |
| Tests | **1** — the stock Flutter "counter" test, which cannot pass |
| Bundled assets | images **46 MB** (35 MB are 5 uncompressed photos), fonts 9.8 MB, an unused 5.6 MB video |

**Verdict.** The app works and several foundations are solid (§12). But five systemic problems block it from being "professional":

1. **Session security has critical holes** — staff "Sign out" does not sign out, the token-refresh interceptor can deadlock, session expiry is never handled, the route guard lets logged-out users open protected and staff screens, and Firebase rules allow broadcasting a fake full-screen announcement to every user (§1).
2. **Money flows can lie** — a successful payment can be shown as "Failed" without asking the server; checkout and most auth screens fail silently (§2).
3. **Copy-paste instead of components** — the same UI/flow is implemented 2–8 times (OTP pages, password pages, scanners, top bars, empty/error states, receipts, payment flow, logout…), and each copy has drifted (§3–§5).
4. **MVVM boundaries are not respected** — ViewModels navigate, show sheets and read l10n/theme; Views call repositories and global singletons; models import Flutter, l10n and global providers (§6).
5. **The comments are noise and already wrong** — dated change logs, chat quotes and Figma IDs on top of almost every file; at least four comments now contradict the code (§8).

### Top 15 to fix first

| # | ID | Sev | Problem | Where |
|---|---|---|---|---|
| 1 | SEC-01 | 🔴 | Staff "Sign out" keeps tokens + server session → next launch auto-logs the previous staff member back in | [staff_home_view_model.dart#L208](lib/features/staff_home/view_model/staff_home_view_model.dart#L208) |
| 2 | SEC-02 | 🔴 | Token refresh can deadlock (all requests hang) and crash on concurrent 401s | [auth_interceptor.dart#L101](lib/core/network/interceptors/auth_interceptor.dart#L101) |
| 3 | BUG-01 | 🔴 | Paid order can be shown as "Payment failed" (SDK `unknown`/`failure` not verified with server) | [payment_sdk_view_model.dart#L201](lib/features/payment/view_model/payment_sdk_view_model.dart#L201) |
| 4 | SEC-06 | 🟠 | RTDB rules: any Firebase-authenticated identity can push a full-screen takeover to all users; presence writable by anyone | [database.rules.json#L7](database.rules.json#L7) |
| 5 | SEC-05 | 🟠 | Route guard is a deny-list of 4 routes → staff/cart/orders/profile screens open while logged out; deep linking on by default | [app_router.dart#L278](lib/core/routing/app_router.dart#L278) |
| 6 | SEC-04 | 🟠 | `AUTH_SESSION_EXPIRED` is never handled → user stuck in a broken "logged-in" UI | [auth_interceptor.dart#L106](lib/core/network/interceptors/auth_interceptor.dart#L106) |
| 7 | SEC-03 | 🟠 | Two independent refresh-token paths race (HTTP + socket/boot) → random logouts | [socket_service.dart#L321](lib/core/realtime/socket_service.dart#L321) |
| 8 | SEC-07 | 🟠 | Push token never unregistered on logout → logged-out device receives the previous user's notifications | `push_notification_service.dart` |
| 9 | SEC-08 | 🟠 | "Log out of all devices" shows success even when the server call failed | [profile_repository.dart#L93](lib/data/repositories/profile_repository.dart#L93) |
| 10 | BUG-02/03 | 🟠 | Checkout, login, sign-up, registration and password reset fail **silently** on network/server errors | §2 |
| 11 | BUG-06 | 🟠 | Force-update blocks every user on every release (and during staged rollouts) | [version_provider.dart#L63](lib/core/app/providers/version_provider.dart#L63) |
| 12 | BUG-04 | 🟠 | `markRead` still POSTs twice (open since June) | [notification_provider.dart#L143](lib/core/app/providers/notification_provider.dart#L143) |
| 13 | SEC-20 | 🟠 | No crash reporting in production — all of the above is invisible in the field | `app_logger.dart` |
| 14 | SEC-17 | 🟡 | CI "quality gate" can never fail (format without check, no analyze, no tests) | [production.yml#L20](.github/workflows/production.yml#L20) |
| 15 | CMT | 🟡 | 21.7 % of the code is comments; remove change logs (plan in §8) | §8 |

---

## 1. Security review

### Summary table

| ID | Sev | Finding |
|---|---|---|
| SEC-01 | 🔴 | Staff sign-out does not clear tokens or revoke the server session |
| SEC-02 | 🔴 | `AuthInterceptor` refresh: deadlock + `ConcurrentModificationError` |
| SEC-03 | 🟠 | Two refresh-token implementations race; network errors treated as invalid session |
| SEC-04 | 🟠 | Session expiry not handled globally |
| SEC-05 | 🟠 | Router auth guard is a deny-list; Flutter deep linking enabled by default |
| SEC-06 | 🟠 | Firebase RTDB rules: live-event broadcast & presence writable too broadly |
| SEC-07 | 🟠 | FCM token not unregistered on logout |
| SEC-08 | 🟠 | "Log out all devices" swallows the server error |
| SEC-09 | 🟡 | Static identity QR, no screenshot protection |
| SEC-10 | 🟡 | `allowBackup` default + PII cached in plain SharedPreferences |
| SEC-11 | 🟡 | Release builds not obfuscated |
| SEC-12 | 🟡 | Payment SDK pulled from Git without a pinned ref |
| SEC-13 | 🟡 | Log redaction is shallow (tokens in debug logs) |
| SEC-14 | 🟡 | `isStaff = permissions.isNotEmpty` |
| SEC-15 | 🟡 | "Server down → Retry" replays non-idempotent requests |
| SEC-16 | 🟡 | Analytics privacy: shared dev/prod key, PII to PostHog, AD_ID without consent |
| SEC-17 | 🟡 | CI/CD: no-op quality gate, secret interpolation, unpinned actions |
| SEC-18 | 🟢 | Repo hygiene: keystore in working dir, `pepk.jar`, cache files, test secret in docs |
| SEC-19 | 🟢 | Path parameters not URL-encoded |
| SEC-20 | 🟠 | No crash/error reporting in production |

---

### SEC-01 🔴 Staff "Sign out" does not sign out

- **Where:** [staff_home_view_model.dart#L208](lib/features/staff_home/view_model/staff_home_view_model.dart#L208) `onLogout() => _appState.signOut()`, called from [staff_sign_out_sheet.dart#L34](lib/features/staff_home/view/widgets/staff_sign_out_sheet.dart#L34).
- **What:** [`AppStateProvider.signOut()`](lib/core/app/providers/app_state_provider.dart#L314) only resets in-memory providers. It never calls `POST /auth/logout` and never clears `SecureStorageService`. Only `ProfileRepository.logout()` does that, and the staff shell never calls it. `HomeViewModel.onLogout()` has the same bug (currently unused).
- **Impact:** scanners are shared devices. After "Sign out", the next launch runs `initialize()` → finds the stored access token → `validateToken()` succeeds → **the previous staff member is logged straight back in** with ticket-scan / score-adjust / raffle-draw permissions. The server session is never revoked.
- **Fix:** one logout entry point (`AuthSession.logout({bool allDevices = false})`) that: calls the server logout (best effort) → unregisters the push token (SEC-07) → clears secure storage → clears the user cache → resets per-user state → disconnects the socket → clears analytics identity → routes to login. Every screen calls only that.

### SEC-02 🔴 Token refresh can deadlock and can crash

- **Where:** [auth_interceptor.dart#L101](lib/core/network/interceptors/auth_interceptor.dart#L101) (`_doRefresh`), [#L112](lib/core/network/interceptors/auth_interceptor.dart#L112) (refresh via the same `dio`), [#L124](lib/core/network/interceptors/auth_interceptor.dart#L124) (loop over `_queue`).
- **Deadlock:** the refresh request goes through this same interceptor. If `/auth/refresh` returns **401** (expired/revoked refresh token — e.g. after "log out all devices") with any code not in `_noRefreshCodes`, `onError` adds the refresh request to `_queue` and waits on a completer that only `_doRefresh` can complete — but `_doRefresh` is waiting for that same request. `_isRefreshing` stays `true` forever, so every later 401 also waits forever → infinite spinners until the app is killed.
- **Crash:** `_doRefresh` iterates `_queue` with `await` inside the loop. Any 401 arriving meanwhile (very likely on Home, where ~10 requests start together) calls `_queue.add(...)` → `ConcurrentModificationError` → caught → `_failAll()` completes completers that were already completed → `StateError`; entries added after the loop are removed by `finally` without being completed → those requests hang.
- **Fix:** single-flight refresh — `Future<bool>? _refreshing;` and every 401 does `final ok = await (_refreshing ??= _refresh().whenComplete(() => _refreshing = null));` then retries itself once. Refresh with a **separate bare Dio** (no auth interceptor) and never apply refresh logic to the refresh endpoint. Alternative: extend `QueuedInterceptor`. This class deserves the first unit tests in the project.

### SEC-03 🟠 Two refresh-token implementations race each other

- **Where:** `AuthInterceptor._doRefresh` **and** [auth_service.dart#L79](lib/core/network/services/auth_service.dart#L79) `AuthService.refreshToken()`, used at boot by `AppStateProvider` and on socket `UNAUTHENTICATED` by [socket_service.dart#L321](lib/core/realtime/socket_service.dart#L321).
- **Impact:** with rotating refresh tokens, the socket and the HTTP layer can send the **same** refresh token at the same moment → backend reuse-detection revokes the family → random logouts in the middle of an event. In addition, `AuthService.refreshToken()` catches *everything* ([#L100](lib/core/network/services/auth_service.dart#L100)) → on a weak network at app start, a valid session is treated as invalid and the user lands on the login screen while offline.
- **Fix:** one `TokenRefresher` (single-flight, shared by HTTP, socket and boot). Network errors must keep the session and retry later; only an explicit server rejection ends it.

### SEC-04 🟠 Session expiry is never handled globally

- **Where:** `AUTH_SESSION_EXPIRED` is produced only in [auth_interceptor.dart#L106](lib/core/network/interceptors/auth_interceptor.dart#L106) and `#L144`; nothing listens for it. Only `ChangePasswordViewModel` reacts (it pops a page).
- **Impact:** when refresh fails the user stays inside the logged-in UI, every screen shows generic errors, and the dead tokens stay stored until a restart.
- **Fix:** `TokenRefresher` emits `sessionExpired` → `AuthSession` performs the full logout (SEC-01 path) → router redirects to login with a localized "Your session expired" message.

### SEC-05 🟠 Route guard is a deny-list; deep linking enabled by default

- **Where:** [app_router.dart#L278](lib/core/routing/app_router.dart#L278) `protectedRoutes = [home, tickets, staffHome, languageSplash]`; unauthenticated branch [#L293](lib/core/routing/app_router.dart#L293); while `loading` every route is allowed [#L272](lib/core/routing/app_router.dart#L272); permission checks exist only inside the authenticated branch [#L319](lib/core/routing/app_router.dart#L319).
- **Impact:** while logged out (or still loading), every other route renders — `/cart`, `/orders`, `/personal-info`, `/devices`, `/payment/checkout` and **all `/staff/*` admin screens**. The API still rejects calls (data is protected server-side), but screens open, and routes that hard-cast `state.extra` crash (BUG-11). Flutter ≥ 3.27 enables deep linking by default; this project sets neither `FlutterDeepLinkingEnabled` (iOS) nor `flutter_deeplinking_enabled` (Android), and iOS registers the `fb2318596778884155://` URL scheme — so an external link can push a path into the router.
- **Fix:** **allow-list** — define `publicRoutes` (onboarding, login, sign-up, verification, create-password, reset-password ×3, privacy, terms, help, contact, force-update); everything else requires `authenticated`; staff routes require `authenticated && permission`. While `loading`, redirect to a splash route instead of returning `null`. Explicitly disable Flutter deep linking until a real deep-link feature exists (then allow-list its paths).

### SEC-06 🟠 Firebase Realtime Database rules

- **Where:** [database.rules.json#L7](database.rules.json#L7), [#L11](database.rules.json#L11), [#L17](database.rules.json#L17) (and the same for `production` at L25/L29/L35).
  - `liveEvents/{env}/current` and `history`: `".write": "auth != null"`
  - `liveEvents/{env}/presence/$sessionId`: `".write": true` (no auth at all)
- **Impact:** `current` drives `LiveEventAnnouncementService`, which pushes a **full-screen takeover** (title, description, colors) onto every running app. Any Firebase-authenticated identity can write it — if Anonymous or Email/Password auth is (or ever becomes) enabled in the Firebase project, anyone holding the public API key from the app can broadcast a fake announcement to all users. `presence` accepts unauthenticated writes → anyone can flood it (database cost, fake "watching now" numbers).
- **Fix:** if the backend writes with the Admin SDK (rules are bypassed anyway), set `.write: false` on `current`/`history`; otherwise require a custom claim (`auth.token.liveEventAdmin === true`). For presence, require `auth != null`, key nodes by `auth.uid`, and validate shape. Verify which Firebase Auth providers are enabled in the console today.

### SEC-07 🟠 Push token is never unregistered

- **Where:** `push_notification_service.dart` registers the device (`POST /me/device-tokens`) but there is no delete call anywhere and no `FirebaseMessaging.deleteToken()`; `resetSession()` only resets a flag.
- **Impact:** after logout the device keeps receiving the previous user's notifications (order confirmed, raffle won, "you've been called") — a privacy leak on shared or resold phones.
- **Fix:** in `AuthSession.logout()`: `DELETE /me/device-tokens/{deviceId}` (backend endpoint needed) + `FirebaseMessaging.instance.deleteToken()`.

### SEC-08 🟠 "Log out of all devices" reports success when it failed

- **Where:** [profile_repository.dart#L93](lib/data/repositories/profile_repository.dart#L93) swallows the `POST /auth/logout/all` error, then clears local tokens; `DevicesViewModel` therefore always treats it as success.
- **Impact:** a user who wants to kill a stolen/unknown session believes it worked — it did not.
- **Fix:** propagate the error; clear local state only after the server confirms; show `devicesRevokeAllFailed` otherwise.

### SEC-09 🟡 Static identity QR without screenshot protection

- **Where:** [qr_bottom_sheet.dart#L430](lib/features/home/view/widgets/qr_bottom_sheet.dart#L430) renders `user.qrCode` (cached in SharedPreferences). The same code is used for entry check-in, prize redemption review, score admin and ticket gifting.
- **Impact:** a screenshot can be forwarded and used by someone else (enter before the owner, redeem prizes on their behalf). Server `ALREADY_USED` / `DUPLICATE_SCAN` stop repeats, not the first use.
- **Fix (product + backend decision):** rotating signed QR (TTL 30–60 s, server-verifiable), `FLAG_SECURE` on Android for the QR sheet, screenshot/recording detection on iOS, and staff scan results showing avatar + name for a visual check.

### SEC-10 🟡 Android backup + PII at rest

- **Where:** [AndroidManifest.xml#L35](android/app/src/main/AndroidManifest.xml#L35) has no `android:allowBackup` (defaults to `true`); `UserStorage` stores the full profile JSON (email, phone, birthday, address, roles, permissions) in plain prefs; `ResetPasswordStorage` keeps the email/phone until a *successful* reset.
- **Impact:** profile data goes into cloud backups; restoring `flutter_secure_storage` data on a new device fails to decrypt (crash or forced logout). Cached `permissions` drive client-side staff UI (tampering opens staff screens — server must stay the real guard).
- **Fix:** `android:allowBackup="false"` (or `dataExtractionRules` excluding prefs + secure storage); cache only what offline UI needs; clear the reset identifier when the flow is abandoned.

### SEC-11 🟡 Release builds are not obfuscated

- **Where:** [android/fastlane/Fastfile#L42](android/fastlane/Fastfile#L42), [#L60](android/fastlane/Fastfile#L60); [ios/fastlane/Fastfile#L77](ios/fastlane/Fastfile#L77), [#L102](ios/fastlane/Fastfile#L102).
- **Fix:** add `--obfuscate --split-debug-info=build/symbols` and archive/upload the symbols (needed for crash reports — SEC-20).

### SEC-12 🟡 Payment SDK from Git without a pinned ref

- **Where:** [pubspec.yaml#L85](pubspec.yaml#L85) `flutter_paymob_sdk: git: url: …` (no `ref:`).
- **Fix:** pin `ref:` to a tag/commit and review diffs on every bump — this is the payment path.

### SEC-13 🟡 Log redaction is shallow

- **Where:** [logging_interceptor.dart#L30](lib/core/network/interceptors/logging_interceptor.dart#L30) redacts only top-level keys, but auth responses are `{ data: { accessToken, refreshToken, user } }` → printed in full in debug ([#L65](lib/core/network/interceptors/logging_interceptor.dart#L65)). The key list also misses `newPassword`, `currentPassword`, `transactionalToken`, `token` (FCM), `paymentClientSecret`, `qrCode`.
- **Fix:** recursive redaction, extended key list, never log bodies of `/auth/*`, `/checkout`, `/orders/*/retry-payment`.

### SEC-14 🟡 Fragile staff detection

- **Where:** [user_model.dart#L207](lib/data/models/user/user_model.dart#L207) `bool get isStaff => permissions.isNotEmpty;`
- **Impact:** the day any harmless permission is granted to normal users, they are routed into the staff shell and lose the consumer app.
- **Fix:** explicit `isStaff`/role from the API, or `roles.any(staffRoles.contains)`.

### SEC-15 🟡 "Server down → Retry" replays the failed request

- **Where:** [server_down_view_model.dart#L111](lib/features/server_down/view_model/server_down_view_model.dart#L111) `await client.fetch(requestOptions);`
- **Impact:** a `POST` that returned 500 after partially succeeding (checkout, join queue, apply raffle, adjust score) is sent again → duplicate side effects. The result is thrown away anyway (the original caller already got its error).
- **Fix:** Retry should ping a health endpoint (`GET /settings` or `/health`); the screen then re-runs its own action.

### SEC-16 🟡 Analytics & privacy

- Same PostHog key for dev and prod ([app_config.dart#L43](lib/core/config/app_config.dart#L43)) → QA traffic pollutes production analytics.
- `PostHog.identify` sends the username as the person's `name`; Meta App Events collects AD_ID on Android without a consent step ([meta_events_service.dart#L57](lib/core/services/analytics/meta_events_service.dart#L57)) → must be declared in Play Data-safety and the privacy policy (Egypt PDPL considerations for cross-border transfer).
- **Fix:** separate projects/keys per environment, identify with `userId` only, add a consent toggle.

### SEC-17 🟡 CI/CD

- The "quality-gate" job runs `dart format .` ([production.yml#L20](.github/workflows/production.yml#L20), [staging.yml#L21](.github/workflows/staging.yml#L21)) — it rewrites files on the runner and exits 0. No `flutter analyze`, no `flutter test`. **It can never fail.**
- Secrets are interpolated straight into shell scripts and an **unquoted heredoc** (`<<EOF2`) — a `$` in a password is expanded by the shell.
- Third-party actions are pinned by tag (`@v2`, `@v4`), not SHA, in jobs that decode the keystore and hold store credentials.
- iOS job selects "latest available Xcode" → non-reproducible builds.
- **Fix:** `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`, `flutter test`; secrets via `env:` + quoted heredoc `<<'EOF'`; pin actions by SHA; pin Xcode.

### SEC-18 🟢 Repository hygiene

- `FWZKey` (the PKCS#12 upload keystore) sits in the project root. It is git-ignored and was **never committed** (verified in full history) — still, keep it outside the project folder (password manager / secure drive).
- Committed: `pepk.jar` (9 MB), `.firebase/hosting.*.cache`; untracked `nul` file in the root (Windows redirect artefact).
- `.claude/PAYMENT_SDK_FLOW.md` contains a Paymob **test** client secret + public key — low risk, but don't keep real-looking values in docs.
- The old hardcoded Paymob **secret key** is not in this repository's history (the repo was re-initialised on 2026-06-18). Confirm it was **rotated** in the Paymob dashboard, because it existed in the previous repository.

### SEC-19 🟢 Path parameters are not URL-encoded

`'/cart/codes/$code'`, `'${ApiEndpoints.sessions}/$sessionId'`, `ApiEndpoints.*ById(id)` … Today the values come from the server, so risk is low; still wrap every interpolated segment with `Uri.encodeComponent`.

### SEC-20 🟠 No crash/error reporting in production

`AppLogger` writes to the console only ([app_logger.dart](lib/core/services/logger/app_logger.dart)); there is no Crashlytics/Sentry and no `FlutterError.onError` / `PlatformDispatcher.instance.onError` hook. Every production failure in this document is invisible. **Fix:** add Crashlytics (Firebase is already integrated), route `AppLogger.error` to it, upload the obfuscation symbols from SEC-11.

### What is already right (security)

Tokens in Keychain/Keystore (`flutter_secure_storage`) · HTTPS-only base URLs · socket token sent in the `auth` payload (not in the URL) · Paymob secret no longer in the app · OTP transactional token kept in secure storage · request/response bodies logged only in debug builds.

---

## 2. Critical & high bugs

### BUG-01 🔴 A paid order can be shown as "Payment failed"

- [payment_sdk_view_model.dart#L201](lib/features/payment/view_model/payment_sdk_view_model.dart#L201): SDK result `unknown` → `shouldVerify: false` → [payment_view_model.dart#L74](lib/features/payment/view_model/payment_view_model.dart#L74) shows the fail screen **without asking the server**.
- SDK `failure` → [payment_view_model.dart#L138](lib/features/payment/view_model/payment_view_model.dart#L138) verifies once but **always** shows fail, even if the server answers `PAID`.
- The same logic is copied in [switch_ticket_view_model.dart#L547](lib/features/my_tickets/view_model/switch_ticket_view_model.dart#L547) and [#L553](lib/features/my_tickets/view_model/switch_ticket_view_model.dart#L553).
- **Impact:** a user who paid (e.g. closed the SDK sheet after paying) sees "failed" → pays again / opens a support ticket.
- **Fix:** the server is the source of truth. Whatever the SDK returns, poll `verify-payment` and render the server state ("processing" while `AWAITING_PAYMENT`). Implement once in a `PaymentFlowService` (DUP-L14).

### BUG-02 🟠 Checkout fails silently

[cart_view_model.dart#L527](lib/features/cart/view_model/cart_view_model.dart#L527) returns `null` on network/server errors without setting any message, and [cart_order_summary.dart#L101](lib/features/cart/view/widgets/cart_order_summary.dart#L101) just `return`s. The button stops loading and nothing happens.

### BUG-03 🟠 Auth screens swallow errors

| Screen | Where | What the user sees on network / server / unknown error |
|---|---|---|
| Login | [login_view_model.dart#L105](lib/features/auth/login/view_model/login_view_model.dart#L105) + the View's validator `switch` [login_page.dart#L82](lib/features/auth/login/view/login_page.dart#L82) has no `default` | **nothing** |
| Sign-up | [signup_view_model.dart#L148](lib/features/auth/signup/view_model/signup_view_model.dart#L148) — `generalServerError` is never rendered by the page | **nothing** |
| Create password (registration) | [create_password_view_model.dart#L197](lib/features/auth/create_password/view_model/create_password_view_model.dart#L197) — `errorMessage` never rendered | **nothing** |
| Reset → new password | [create_new_password_view_model.dart#L207](lib/features/auth/reset_password/create_new_password/view_model/create_new_password_view_model.dart#L207) `errorMessage = e.toString()` — never rendered | **nothing** (raw exception text if it were) |
| Reset → request code | only `user_not_found` is mapped | nothing for rate-limit / network |
| OTP "Resend" (3 ViewModels) | `catch (_) {}` | nothing |

### BUG-04 🟠 `markRead` sends the same POST twice (open since the June review)

[notification_provider.dart#L143](lib/core/app/providers/notification_provider.dart#L143) and [#L145](lib/core/app/providers/notification_provider.dart#L145).

### BUG-05 🟠 Three auth pages leak their ViewModel and running timers

[select_verification_page.dart#L27](lib/features/auth/verification/select_verification/view/select_verification_page.dart#L27), [verification_code_page.dart#L24](lib/features/auth/verification/verification_code/view/verification_code_page.dart#L24), [reset_password_otp_page.dart#L24](lib/features/auth/reset_password/verify_reset_otp/view/reset_password_otp_page.dart#L24) create the VM in `initState` and expose it with `ChangeNotifierProvider.value` (which never disposes) and have no `dispose()` → the `Timer.periodic` keeps calling `notifyListeners()` after the page is gone; text controllers and focus nodes leak.

### BUG-06 🟠 Force update blocks everyone on every release

[version_provider.dart#L63](lib/core/app/providers/version_provider.dart#L63): `mustForceUpdate = installed < storeLatest`. Every release hard-blocks all users immediately, and during Play staged rollouts users who cannot get the update yet are stuck on the force-update screen. **Fix:** backend setting `app.minSupportedVersion.{android,ios}` → force only below it; soft prompt otherwise.

### BUG-07 🟠 `RetryInterceptor` never runs; offline/timeout errors are unmapped

- [dio_client.dart#L50](lib/core/network/dio_client.dart#L50): `ErrorInterceptor` always calls `handler.reject(...)`, which skips every later error interceptor → `RetryInterceptor` (L51) is dead code.
- `ErrorInterceptor` emits `'TIMEOUT'` / `'NO_INTERNET'` ([error_interceptor.dart#L85](lib/core/network/interceptors/error_interceptor.dart#L85), [#L96](lib/core/network/interceptors/error_interceptor.dart#L96)) — codes that exist nowhere in `AppErrorCode` / `AppErrorMapper` → users see "Something went wrong" instead of "No internet". The rebuilt exceptions also drop `type` and `response`.
- **Fix:** order `Locale → Auth → Retry (idempotent GETs only) → Error → Logging`; add the codes to `AppErrorCode` + mapper.

### BUG-08 🟠 Startup couples unrelated failures

[app_bootstrap.dart#L91-L103](lib/core/app/app_bootstrap.dart#L91): an exception thrown by `AnalyticsService.init()` or `MetaEventsService.init()` reaches `forceUnauthenticated()` → **an analytics failure logs the user out**. `fetchSettings()` is awaited before anything else ([#L82](lib/core/app/app_bootstrap.dart#L82)) → the native splash can hang for the full network timeout on a bad connection.

### BUG-09 🟠 Post-login start-up is implemented 3 times and has drifted

[app_bootstrap.dart#L152-L201](lib/core/app/app_bootstrap.dart#L152), [app_state_provider.dart#L129](lib/core/app/providers/app_state_provider.dart#L129) (`retryAuth`) and [#L240](lib/core/app/providers/app_state_provider.dart#L240) (`signIn`). After sign-in, `ActivationsProvider.load()` ignores the `activationsEnabled` flag ([#L164](lib/core/app/providers/app_state_provider.dart#L164), [#L298](lib/core/app/providers/app_state_provider.dart#L298)), and raffles/quests flags are read before the un-awaited `fetchSettings()` returns. **Fix:** `SessionBootstrapper.onAuthenticated()` used by all three.

### BUG-10 🟡 Server "today" is never retried after a failure

[event_day_provider.dart#L84](lib/core/app/providers/event_day_provider.dart#L84) sets `_loaded = true` even when the request failed; `load()` then never fetches again → ticket/activation/prize eligibility (which depends on server "today") is wrong for the whole session. The same "mark loaded on error" pattern exists in the Activations, Prizes, Quests and Raffles providers.

### BUG-11 🟡 Crash risks from casting/parsing

- Router hard casts: `state.extra as EditFieldArgs` / `as ChangeContactViewModel` / `as CheckoutResponse` ([app_router.dart#L450](lib/core/routing/app_router.dart#L450), [#L513](lib/core/routing/app_router.dart#L513), [#L670](lib/core/routing/app_router.dart#L670)) → `TypeError` when a route is opened without `extra` (deep link, state restoration, SEC-05). `orderDetail`/`questScan` default to `''` ([#L610](lib/core/routing/app_router.dart#L610), [#L651](lib/core/routing/app_router.dart#L651)) → API calls with an empty id.
- `int.parse` on server hex colors (`TicketTypeModel.color`, `UserTicketTypeModel.color`, `RedemptionTicketTypeRef.color`, `SwitchTicketViewModel.sourceTierColor/targetTierColor`) → `FormatException` on one malformed color.
- Strict casts in some models (`json['description'] as String`, `DateTime.parse(...)` in `EventModel`, `VenueModel`, `LoginResponseDto`, `VerifyResponseDto`) → one missing field crashes Home or OTP, while other models are lenient (INC-11).

### BUG-12 🟡 Socket events cause request storms

Each `participation.updated` / `queue.updated` can trigger a full `GET /participations/me` in **both** `MyQueuesProvider` and `ParticipationProvider` → up to 2 requests per event per connected client — multiplied by thousands of clients during the event. **Fix:** one participation store, apply socket payloads locally, debounce reconciliation (2–5 s).

### BUG-13 🟡 Half-logged-in state after login

[auth_repository.dart#L134](lib/data/repositories/auth_repository.dart#L134) stores the tokens **before** `GET /me`; if `/me` fails the UI shows an error, yet the next launch is logged in.

### BUG-14 🟡 Validation / localisation bugs

- Email regex [validators.dart#L34](lib/core/utils/validators.dart#L34) rejects `name+tag@gmail.com` and TLDs longer than 4 letters (`.online`, `.solutions`).
- Passwords are `.trim()`-ed in login, registration, reset and change-password → a password containing a leading/trailing space is silently changed.
- `QuestModel.localizedFallback` ([quest_model.dart#L136](lib/data/models/quest/quest_model.dart#L136)) always prefers English over Arabic, whatever the app language.
- Ticket filters (today / tomorrow / weekend) and raffle open/ended states use the **device clock**, while the rest of the app insists on **server "today"** (INC-15).

### BUG-15 🟡 Comments already contradict the code

- Banner carousel header says "20-second auto-rotate"; the code is `Duration(seconds: 200)` ([event_banner_carousel.dart#L150](lib/features/home/view/pages/home_content/widgets/event_banner_carousel.dart#L150)) — bug or stale comment, nobody can tell.
- [auth_interceptor.dart#L88](lib/core/network/interceptors/auth_interceptor.dart#L88) talks about an `AppException` class that does not exist.
- [build.gradle.kts#L45](android/app/build.gradle.kts#L45): comment says *"must be hardcoded to 23, never flutter.minSdkVersion"* — the code uses `flutter.minSdkVersion`. **Verify the Paymob minimum SDK.**
- `res/values/strings.xml`: "TODO REPLACE BEFORE BUILDING" above a token that already looks real.

### BUG-16 🟢 Raw exception text still reaches users

[personal_info_view_model.dart#L199](lib/features/settings/personal_info/personal_info_view_model.dart#L199), [#L212](lib/features/settings/personal_info/personal_info_view_model.dart#L212) (`e.toString()`), and the Paymob SDK exception message forwarded as-is in [payment_sdk_view_model.dart#L211](lib/features/payment/view_model/payment_sdk_view_model.dart#L211).

### BUG-17 🟢 Dummy values still shipped

`'Esports Event 2026'` / `'Get your tickets for the ultimate esports experience.'` ([tickets_view_model.dart#L160](lib/features/tickets/view_model/tickets_view_model.dart#L160)), `'5000+ Attendees'` ([#L932](lib/features/tickets/view_model/tickets_view_model.dart#L932), [#L991](lib/features/tickets/view_model/tickets_view_model.dart#L991)), `completionPercent => 25` ([profile_view_model.dart#L75](lib/features/home/view/pages/profile/profile_view_model.dart#L75), unused), `isCurrentContactVerified => true` (ChangeContactViewModel), Home quick actions *Agenda*/*Shop* wired to nothing. (Product decision: hide, back with data, or remove.)

---

## 3. Duplicated widgets

> Rule for the fix: **one component per UI pattern in `lib/common/`**; a widget moves to `common/` as soon as a second feature needs it. Features only compose.

| ID | UI element | Current copies | # | Replace with |
|---|---|---|---|---|
| DUP-W01 | Circular header icon button | `_HeaderIconButton` byte-identical in [feature_scan_page.dart#L407](lib/features/feature_scan/view/feature_scan_page.dart#L407), [redemption_review_page.dart#L468](lib/features/redemption_review/view/redemption_review_page.dart#L468), [score_admin_scan_page.dart#L255](lib/features/score_admin/view/score_admin_scan_page.dart#L255), [ticket_scan_page.dart#L260](lib/features/ticket_scan/view/ticket_scan_page.dart#L260) (bare `GestureDetector`, 40 px target, no semantics) — while `common/layout/top_bar_icon_button.dart` exists and is used in only 2 files | 4 | `AppIconButton.circle` |
| DUP-W02 | Page top bar | `_TopBar` in activations_page, activation_operate_page, raffle_draw_page, score_admin_users_page, edit_country_city_page, personal_info_page; `_OrdersTopBar`; `_DetailTopBar` (order_detail_page, raffle_draw_detail_page); `NotifTopBar`; `HomeTopBar`; `StaffTopBar`; inline back buttons in payment_checkout_page & payment_result_page | 14 | `AppTopBar(title, leading, actions)` |
| DUP-W03 | Empty state | `_EmptyState` (activations_page, activation_operate_page, my_queues_view, quests_page, raffles_page), `CartEmptyView`, `_OrdersEmptyState`, `MyTicketsEmptyState`, `NotifEmptyState`, `_EmptyRequest`, `PrizesEmptyState`, `PrizesSearchEmptyState`, `RaffleDrawEmptyState` | 13 | `AppEmptyState(icon, title, message, action)` |
| DUP-W04 | Page error state | `_ErrorState` (activations_page, my_queues_view, my_ticket_detail_sheet, prizes_view, quests_page, raffles_page, devices_page), `_OrdersErrorState`, `_DetailErrorState`, `_SheetErrorState`, `_ErrorBody`, `_VerifyErrorContent`, `_TicketDetailError` | 13 | `AppErrorState(failure, onRetry)` |
| DUP-W05 | Error bottom sheet | `ActionErrorSheet` (common) + `ActivationActionErrorSheet`, `_QrErrorSheet`, `_QuestScanErrorSheet`, `_RaffleScanErrorSheet` | 5 | keep `showActionErrorSheet` only |
| DUP-W06 | Loading skeletons | 22 shimmer widgets (ActivationsListShimmer, ActivationDetailShimmer, OperateShimmer, OperateListShimmer, `_CartFullShimmer`, CartItemShimmer, OrdersShimmer, `_ShimmerCard`, OrderDetailShimmer, MyQueuesShimmer, MyTicketCardShimmer, `_ShimmerList`, NotifShimmerItem, `_PaymentResultShimmer` (own hardcoded colors), PrizesShimmer, QuestCardShimmer, RaffleDraw×3, `_UsersListShimmer`, `_TierShimmer`, `_ButtonShimmer`) while `ShimmerBox` + `AppColors.shimmer*` exist | 22 | `ShimmerList(itemBuilder)`, `ShimmerCard`, `ShimmerLine` |
| DUP-W07 | Search field | `_SearchField` (activations_page#L328, prizes_view#L422, quests_page#L300, ticket_top_nav#L219), `MyTicketsSearchBar`, `RaffleDrawSearchBar`, `RaffleDrawRafflesSearchBar`, `ScoreAdminUsersSearchBar` | 8 | `AppSearchField(onChanged, debounce)` |
| DUP-W08 | Segmented tab toggle | `_ActivationsTabToggle`, `OperateTabToggle`, `MyTicketsTabToggle`, `QuestsToggle`, `RafflesToggle`, `RaffleDrawTopToggle`, ticket_filter_tabs `_ToggleRow`, reset_password_page `_buildToggleButton` | 8 | `AppSegmentedControl<T>` |
| DUP-W09 | Quantity stepper | cart `_QuantityStepper` + `_StepperButton`, `PrizeQuantityStepper`, ticket_card `_Stepper` | 3 | `QuantityStepper` |
| DUP-W10 | Bottom-sheet chrome | `_DragHandle` ×2, `_SheetHeader` ×2, **52** raw `showModalBottomSheet` calls in 44 files each with its own shape/barrier/padding | 52 | `AppBottomSheet.show(...)` + `SheetHandle` + `SheetHeader` |
| DUP-W11 | OTP screen | `reset_password_otp_page.dart` ≡ `verification_code_page.dart` (245 lines each — **they differ only in the order of two lines**); `confirm_contact_page` is a third OTP UI | 3 | `OtpVerificationView` + `OtpFlow` strategy (sign-up / reset / change-contact) |
| DUP-W12 | Password setup screen | create_password_page ≈ create_new_password_view (lock avatar, 2 fields, 5-bar meter, 5 rules); change_password_page is a third variant | 3 | `PasswordSetupForm` + `PasswordStrengthMeter` |
| DUP-W13 | Auth header/footer | `_buildLogoSection` in login/sign-up/reset pages; lock-avatar header in 5 auth pages; "Need help? Contact support" footer re-written inline in select_verification_page although `BottomHelpSection` exists | 8 | `AuthHeader`, `BottomHelpSection` |
| DUP-W14 | Receipt | payment_success_content (873 lines) and order_detail_content (747) render the same rows (Order No., Status, Method, Breakdown, Discounts) — `_HeaderCard` ×2, breakdown rows ×2 | 2 | `ReceiptCard`, `ReceiptBreakdown`, `ReceiptRow` |
| DUP-W15 | Ticket detail | ticket_detail_sheet (1,491 lines) and my_ticket_detail_sheet (1,598) both fetch detail, reveal feature codes and render features/agenda — each calls the repository itself | 2 | `TicketFeatureList`, `TicketAgenda` + one `TicketDetailViewModel` |
| DUP-W16 | QR scanner page | 8 pages each own a `MobileScannerController` + lifecycle observer + `_lastCode` de-dupe (copied 7×) + processing overlay + result sheet | 8 | `QrScanScaffold` + `ScanSessionController` |
| DUP-W17 | Countdown / elapsed time | `_CountdownRow` + `_TimerCell` (banner), `ReservationCountdown`; page-wide 1-second rebuilds for elapsed time (MyQueues, ActivationOperate) | 4 | `CountdownText` / `ElapsedTimeText` (self-ticking leaf widgets) |
| DUP-W18 | Profile vs More | `MoreViewModel` ≡ `ProfileViewModel`; `features/more` page is dead but its widgets were copied into profile | 2 | delete `more`, move `custom_toggle_switch.dart` to `common/` |

---

## 4. Duplicated logic (non-UI)

| ID | Logic | Copies | Replace with |
|---|---|---|---|
| DUP-L01 | Money formatting `x % 1 == 0 ? toInt() : toStringAsFixed(2)` | **44× in 13 files** (CartModel alone has 8 getters) | `MoneyFormatter.format(amount, currency, locale)` on top of `intl` |
| DUP-L02 | English month arrays / AM-PM formatting | month arrays in **11 files**; AM/PM in 5 (`ticket_date_format.dart` alone has two different ones) | `AppDateFormat` → `DateFormat.yMMMd(locale)` / `DateFormat.jm(locale)` (Arabic users get Arabic dates for free) |
| DUP-L03 | Hex → `Color` | 7 implementations, 3 with crashing `int.parse` | `HexColor.tryParse(String?, {Color fallback})` |
| DUP-L04 | JSON price/number helpers `_priceString` / `_p` / `_parseInt` / `_parseDouble` | 5 files, **different behaviour for `''`** | `JsonX` extension: `json.str()`, `json.money()`, `json.int()` |
| DUP-L05 | API envelope unwrapping (`response.data as Map → ['data'] → fromJson`) | nearly every method of the 25 repositories | `ApiClient.getData<T>() / getList<T>() / getPage<T>()` |
| DUP-L06 | Pagination meta | `OrderMeta`, `NotificationMeta`, `RaffleDrawCardsMeta`, `ScoreAdminUsersMeta` | `PageMeta` + `Paged<T>` |
| DUP-L07 | Domain reference models | ticket-type ×9, user-summary ×8, event-day ×4, agenda ×2, discount ×2 pairs, ticket-switch ×2, `OrderDetailModel`≈`VerifyPaymentResponse`, `OrderDetailItem`≈`VerifyPaymentItem`, `OrderTransaction`≈`VerifyPaymentTransaction`, `PaymentReceiptModel`≈`OrderDetailModel` getters, `CartItemSponsor`≈`SponsorModel`, `TicketSwitchPaymentModel`≈payment part of `CheckoutResponse` | one model per concept; consider `freezed` + `json_serializable` |
| DUP-L08 | Provider skeleton (`_isLoading/_errorMessage/_loaded/load/reload/reset`) | 10 providers, with different semantics (BUG-10) | `AsyncValue<T>` / `LoadableNotifier<T>` base |
| DUP-L09 | Post-auth bootstrap | 3 (BUG-09) | `SessionBootstrapper` |
| DUP-L10 | Logout | **5 different implementations** (Profile VM, Staff/Home VM, Devices VM, Delete-account VM, ChangePasswordPage view) | `AuthSession.logout()` (SEC-01) |
| DUP-L11 | Token refresh | 2 (SEC-03) | `TokenRefresher` |
| DUP-L12 | OTP send / verify / resend + `retryAfter` parsing | 4 ViewModels (parsing copied 4×); `VerificationViewModel` re-implements its own countdown instead of `OtpTimerMixin` | `OtpFlowController` |
| DUP-L13 | Password strength rules | 3 ViewModels; enum `PasswordStrengthLevel` declared twice; logic already drifted (`else` vs `else if (score == 5)`) | `PasswordPolicy` |
| DUP-L14 | Paymob launch + verify polling | `PaymentSdkViewModel`+`PaymentViewModel` and `SwitchTicketViewModel` | `PaymentFlowService` (fixes BUG-01 once) |
| DUP-L15 | `ensureProfileComplete()` | CartViewModel ≡ SwitchTicketViewModel | `ProfileGate` |
| DUP-L16 | Scan feedback state machine | `ScanFeedback` ≈ `FeatureScanFeedback`; `submit / resetForNextScan / isShowingFeedback` in 6 staff VMs | `ScanSessionViewModel<TResult>` |
| DUP-L17 | Fetch `/me` and cache | `AuthRepository.getProfile`, `ProfileRepository.getProfile`, `AuthService.validateToken` | one `ProfileRepository.fetchMe()` |
| DUP-L18 | Small helpers | `elapsedSince()` ×2, ticket lookup loops ×3 in TicketsViewModel, `SwitchCandidateModel` construction ×2, `'EGP'` literal 32× in 17 files | shared helpers + one `defaultCurrency` constant |
| DUP-L19 | Country data | hand-written `country_codes.dart` (360 lines) + `country_picker` package + `assets/data/cities.json` (1.8 MB) | pick one source |

---

## 5. Inconsistencies

> "The same need is solved in different ways in different features." Each row lists the variants found and the **one** standard to adopt.

| ID | Concern | What exists today | Standard to adopt |
|---|---|---|---|
| INC-01 | Binding a VM to a page | (a) `ChangeNotifierProvider(create:)`; (b) VM made in `initState` + `.value` (leaks, BUG-05); (c) `addListener` + `setState` (PaymentCheckoutPage); (d) VM constructed inside a widget method (PaymentFailContent) | always (a); `.value` only for objects owned elsewhere |
| INC-02 | VM start-up | side effects in constructors; `addPostFrameCallback` inside constructors; page `initState` → `vm.init()`; a StatefulWidget `_isInitDone` flag + spinner just to read prefs (CreateNewPassword) | constructor stays pure; `create: (_) => Vm(...)..init()` |
| INC-03 | Dependencies | constructor injection (TicketsViewModel); `optional ?? Foo.instance` (Raffles, ActivationDetail); `.instance` fields; half-injected (TicketsViewModel still reads `UserTicketsProvider.instance`) | constructor injection everywhere, wired in one place |
| INC-04 | Error representation | English sentences (10 providers), `'load_failed'` codes (3 providers), `AppError` objects (staff VMs), `Object?` (raffle VMs), `StateError('cooling-down')` strings (ParticipationProvider), outcome enums, string keys like `'username_exists'` | one sealed `AppFailure` (Network, Timeout, Unauthorized, Server, Validation, Business(code)) + `ErrorText.of(context, failure)` in the View |
| INC-05 | Showing errors | field validator `switch` (login/sign-up), inline text, sheets, `Colors.red` text, or nothing at all | field errors → validator; screen errors → `AppErrorState`; action errors → `showActionErrorSheet`/snackbar |
| INC-06 | Navigation | GoRouter `context.push/go/pop` (124 uses) vs `Navigator.of(context)` (123 uses); 33 VM files navigate; a ViewModel instance passed through router `extra` (change-contact confirm) | Views navigate; VMs return results/emit events; GoRouter for pages |
| INC-07 | Repository field names | `_controller`, `_authController`, `_ctrl`, `_profileController`, `_repo`, `_repository` (the June review asked for `_repo`) | `_repo` |
| INC-08 | Logging | global `log` vs `AppLogger()`; tags with ANSI color codes (`'\x1B[32m…'`) vs `[Plain]` vs none | one logger, plain tags |
| INC-09 | Dispose safety | `_mounted` guard only in MyOrders / MyOrderDetail / Payment VMs | base VM with `isDisposed` + safe `notify()` |
| INC-10 | Folder structure | VMs inside `view/pages/...` (home_content, profile) and at feature root (devices, personal_info, delete_account); features with no VM (language_switch_splash — which calls a repository —, live_event, tickets_hub); top-level files named `*_page` (56), `*_view` (3, one of them declaring `CreateNewPasswordPage`), `*_sheet` | `feature/{model, view/{pages, widgets}, view_model}`; `*_page.dart` for routes, `*_sheet.dart` for sheets |
| INC-11 | Models | enums with `fromString` vs string-constant classes (`ParticipationStatus`, `ScanReasonCode`, `FeatureScanReasonCode`); strict vs lenient parsing; `toJson` only in some | enums everywhere; one parsing helper; code generation |
| INC-12 | Theming | `colorScheme` + `AppColors.lightX/darkX` + **94** manual `brightness == Brightness.dark` checks + **151** raw `Color(0x…)` + **334** `Colors.*` + **262** `TextStyle(` + hardcoded `fontFamily: 'Cairo'`; the ColorScheme itself is mis-mapped (light `surface = lightHintText`, dark `onSurface = lightText`), which is why everyone bypasses it | `ThemeExtension<FwzColors>` + `context.colors` / `context.textStyles` / `context.isDark`; fix the scheme mapping |
| INC-13 | Staff permission checks | re-checked inside the page for 4 areas, router-only for raffle draw & activation operate; permission→route map defined twice (router + `StaffHomeViewModel.jobs`) | one `StaffFeature` registry used by router, staff home and pages |
| INC-14 | Sources of truth | user: `UserProvider` vs reading `UserStorage` directly (ChangeContactVM); tickets: `MyTicketsViewModel._all` vs `UserTicketsProvider`; participations: `MyQueuesProvider` vs `ParticipationProvider` | one store per entity |
| INC-15 | "Today" | server (`EventDayProvider`) vs device clock (ticket filters, raffles) | server everywhere; device clock only for countdown display |
| INC-16 | Repository responses | typed `get<Map<String, dynamic>>` + `!` vs untyped casts; `final _dio = DioClient.dio` vs inline `DioClient.dio`; `/cart*` paths hardcoded instead of `ApiEndpoints` | `ApiClient` helpers + `ApiEndpoints` only |
| INC-17 | Request encoding | `registerValidate` / `requestResetPass` send form-urlencoded, everything else JSON | JSON (unless the backend requires otherwise) |
| INC-18 | Analytics names | `ticket_added_to_cart` vs `cart_item_added` for the same action | one event name + `source` property |
| INC-19 | Periodic refresh | page-wide `Timer.periodic(1s) → notifyListeners()` (MyQueues, ActivationOperate), 30 s (Leaderboard), widget-local timers elsewhere | ticking leaf widgets only |
| INC-20 | Fail-open vs fail-closed | settings fail open (all features on), profile check fails open, version check fails open, `EventDayProvider` fails "loaded" | a written policy per flag/check |

---

## 6. MVVM & architecture

### Target picture

```
View  (widgets, navigation, sheets, l10n, theme)
  │  watches state / calls intents
  ▼
ViewModel  (UI state + intents; NO BuildContext, NO widgets, NO l10n)
  │  uses
  ▼
App stores (SessionStore, CartStore, UserTicketsStore …)  +  Use-cases (PaymentFlow, OtpFlow, AuthSession)
  │
  ▼
Repositories (interfaces)  ──►  ApiClient (Dio) / SecureStore / Prefs
Models: pure Dart — no Flutter, no l10n, no providers.      core/ never imports features/.
```

### ARC-01 🟠 ViewModels depend on the UI framework

33 VM files take `BuildContext` to navigate (`context.push/go/pop`), show sheets, read `AppLocalizations.of(context)` / `Theme.of(context)`, or reach other providers (`context.read<HomeViewModel>()`). Examples: `DeleteAccountViewModel.confirmDelete` pushes `/reauth` and throws a `SheetError`; `ChangeContactViewModel.submitChange` pushes a route passing **itself** as `extra`; `CreatePasswordViewModel.strengthColor(context)` returns `Colors.red/orange/amber`.
**Fix:** VMs expose state + one-shot events (`UiEvent`); Views turn events into navigation/sheets; VMs return codes, Views localize them.

### ARC-02 🟠 ViewModels import Views or other ViewModels

[home_content_view_model.dart#L34](lib/features/home/view/pages/home_content/home_content_view_model.dart#L34) imports `ActivationDetailSheet` / `RaffleDetailSheet` and opens them ([#L249](lib/features/home/view/pages/home_content/home_content_view_model.dart#L249)), launches URLs, and calls `context.read<HomeViewModel>()` ([#L308](lib/features/home/view/pages/home_content/home_content_view_model.dart#L308)). `ChangePasswordViewModel` imports `PasswordStrengthLevel` from the **auth** feature's VM. `MyOrderDetailViewModel` imports `MyOrdersViewModel` for an enum.

### ARC-03 🟠 Views skip the ViewModel

- Repositories called directly from 6 view files (10 calls): `cart_redemption_cannot_replace_sheet.dart#L84`, `qr_bottom_sheet.dart#L140/#L169`, `language_switch_splash_page.dart#L218` (**updates the profile from a View**), `my_ticket_detail_sheet.dart#L230/#L266`, `redemption_review_page.dart#L82`, `ticket_detail_sheet.dart#L166/#L219/#L255`.
- Provider singletons (`XProvider.instance`) used in 25 view files (72 times) — bypassing the Provider tree.
- Whole business flows inside widget `State`s: checkout orchestration in `_CartOrderSummaryState._runCheckout` (profile gate → analytics → checkout → free-order clear/log/navigate); `PaymentFailContent` builds a `PaymentSdkViewModel`; `ChangePasswordPage` calls `appState.signOut()`.

### ARC-04 🟠 Models depend on Flutter / UI / l10n / global state

- `Color`/`IconData` in models: `ActivationModel` (Material + Phosphor), `LiveEventModel`, `RaffleModel`, `RaffleDrawnEvent`, `RedemptionTicketTypeRef`, `TicketTypeModel`, `UserTicketTypeModel`.
- `order_model.dart` and `payment_model.dart` import `AppLocalizations`; models build English strings (`detailLabel` → `'Accumulative …'`, `formattedDate` with English months).
- `UserTicketModel.isDayOver` reads `EventDayProvider.instance` ([user_ticket_model.dart#L337](lib/data/models/ticket/user_ticket_model.dart#L337)) — a model whose result depends on global state.
- `PrizeModel` depends on `TicketTierEligibility`, a business rule keyed on display **titles** (`{'gold', 'regular'}`) — renaming a tier in the CMS breaks it.
**Fix:** models hold data + pure domain getters; formatting/labels/colors move to view-side presenters (`ReceiptPresenter`, `TicketTypeStyle`).

### ARC-05 🟡 `core/` depends on `features/`

`DioClient` / `ErrorInterceptor` import `features/server_down/...ServerDownViewModel`; `RaffleDrawAnnouncementService` and `LiveEventAnnouncementService` import feature pages; `ConnectivityViewModel` (in `features/no_internet`) is used by core bootstrap and the router. These are **app-level overlay services**, not ViewModels → move to `core/services/overlays/` behind an `OverlayPresenter` interface; stop mutating `navigatorKey` on 5 singletons inside `createRouter`.

### ARC-06 🟠 Everything is a global singleton

24 providers at the root (19 of them static singletons also reachable through `.instance`), 25 repository singletons bound to a static `Dio`, no repository interfaces → nothing can be mocked → no tests are possible (§9). `signOut()` must remember to reset 18 singletons by hand — any provider added later and forgotten there leaks the previous user's data to the next user.
**Fix:** constructor injection via Provider (or `get_it`), repository interfaces, and a `SessionScope` subtree rebuilt on login/logout so per-user state is destroyed automatically.

### ARC-07 🟡 God classes and huge files

| File | Lines (code only) | Should be split into |
|---|---|---|
| [tickets_view_model.dart](lib/features/tickets/view_model/tickets_view_model.dart) | 1,060 (799) | catalog/filter VM · ownership/upgrade service · cart-actions helper · model builder (and stop mutating `_expanded` inside `buildModel()`, which re-sorts on every rebuild) |
| [prizes_provider.dart](lib/core/app/providers/prizes_provider.dart) | 750 | catalog store · selection (debounced) · reservation |
| [switch_ticket_view_model.dart](lib/features/my_tickets/view_model/switch_ticket_view_model.dart) | 679 | candidates VM + `PaymentFlowService` |
| `raffle_draw_view_model.dart` / `cart_provider.dart` / `participation_provider.dart` / `app_state_provider.dart` | 605 / 628 / 545 / 469 | per responsibility |
| `my_ticket_detail_sheet.dart` / `ticket_detail_sheet.dart` | 1,598 (1,228) / 1,491 (1,257) | shared ticket components (DUP-W15) |
| `cart_redemption_confirm_sheet.dart` / `gift_ticket_sheet.dart` / `ticket_card_widget.dart` / `switch_ticket_sheet.dart` | 1,223 / 1,115 / 1,103 / 1,001 | step widgets + VM |

Targets: ViewModel ≤ 300 lines, widget file ≤ 400 lines, one public widget per file.

### ARC-08 🟡 The "UiModel" pattern

15 `*UiModel` classes exist only to carry localized strings from the VM to the View (`LoginUiModel`, `SignUpUiModel`, `CreatePasswordUiModel`, `CreateNewPasswordUiModel`, `ResetPasswordUiModel`, `ResetPasswordOtpModelUiModel`, `VerificationUiModel`, `VerificationCodeUiModel`, `ChangePasswordUiModel`, `ChangeContactUiModel`, `ContactUsUiModel`, `HelpCenterUiModel`, `ReauthUiModel`, …) via `getUiModel(context)`. This forces VMs to depend on `BuildContext` and adds ~600 lines of boilerplate (with unused fields such as `rememberMe`, `signUpWithGoogle`). Views should read `AppLocalizations.of(context)` directly.

### ARC-09 🟡 Two sources of truth — see INC-14 (stale UI after switch/transfer/queue updates).

### ARC-10 🟡 Feature flags

Compile-time constants (`CartFeatureFlags`, `TicketsFeatureFlags`, `MyTicketsFeatureFlags`) leave permanently dead branches; remote flags (`SettingsProvider`) fail open. Keep remote flags only; delete compile-time flags once decided.

### ARC-11 🟢 Platforms

`dart:io Platform` is used in the router, Meta, Version and NavigationMode code → the declared web target cannot run; desktop folders + `window_manager` add maintenance for targets that are not shipped. Decide "mobile only" → delete `web/`, `windows/`, `linux/`, `macos/` and `window_manager`.

---

## 7. Other bad approaches & code smells

| Area | Finding |
|---|---|
| Error handling | **77** fully silent `catch (_)` blocks in 42 files (no log, no state, no rethrow); ~98 more `catch (_)` that cannot log because they drop the error object |
| Null safety | 145 `!.` force-unwraps; 24 `dynamic` (e.g. `RaffleModel.announcement`, `AppSettingModel.value`) |
| Money | amounts as `String` + `double` arithmetic (rounding errors). `TicketSwitchPriceModel.amountMinor` already shows the right approach: integer minor units |
| Magic values | `'EGP'` fallback everywhere, `'+20'` default dial code, `'#898495'` vs `'#888888'` fallback colors for the same concept, `9999` meaning "unlimited", `'TBA'`, `'Guest'` |
| Busy waiting | navigator readiness polled for 30 frames (AppBootstrap) and 30×300 ms (two announcement services); coach-mark polls every 200 ms for up to 90 s |
| Rebuild cost | `buildModel()` + full sort on every rebuild; O(n²) ticket lookups; page-wide 1 s timers; 24 global notifiers at the root (any `watch` high in the tree rebuilds a lot) |
| Accessibility | `GestureDetector` **205×** vs `InkWell` **4×** (no ripple, no button semantics); 40×40 tap targets; icon-only buttons without `Semantics`/tooltips |
| Localisation | 70+ hardcoded English strings outside ARB (Appendix B); `'English'`/`'عربي'` labels hardcoded; privacy policy + terms stored as 62 ARB keys (a legal change needs an app release); **≈200 unused ARB keys**; `appName` and `cartDiscountProgressTitle` exist only in `app_ar.arb`; 5 snake_case keys (`email_exists`, `invalid_credentials`, …) among 1,200 camelCase |
| Logging | ANSI escape codes inside log tags (garbage in production logs) |
| Hygiene | UTF-8 BOM at the top of `login_page.dart` / `login_view_model.dart`; duplicate imports (`flutter_svg.dart` + `svg.dart`); `void selectMethod(...) async` |
| Dependencies | `change_app_package_name` (a CLI tool) in runtime deps; `splash_master_video` unused; `very_good_analysis` installed but not included; `use_build_context_synchronously` **disabled** — exactly the lint that would flag ARC-01 |
| Push | notification permission requested at first launch (before login, no context) → lower opt-in |
| Live activity | `QueueLiveSurface` downloads images with a raw `Dio()` (no timeouts) and names cache files by a 32-bit `hashCode` (collisions show the wrong image) |
| Files | circular-avatar temp PNGs written on every upload and never deleted |
| Realtime | socket uses `disableReconnection()`; reconnection happens only on app resume or connectivity regain → a server-side drop while the app stays in foreground is never recovered |

---

## 8. Comment cleanup plan

> You asked: *remove the change logs and decisions written in every file; keep only short labels like `// TopBar`.* This section is the summary — **no behaviour change at all.**
>
> **Detailed execution plan (top-of-file AND middle-of-file comments, tool design, proof of zero code change, per-file checklist for all 526 files): [comment_cleanup_plan.md](comment_cleanup_plan.md).** Its lexer-based count (25,294 comment lines; 16,530 auto-delete, 4,882 doc-trim, 2,300 human review, 1,582 keep) supersedes the regex estimate below.

### 8.1 Current state

| Category (comment lines) | Lines | Files |
|---|---|---|
| All comment lines | **25,065 (21.7 %)** | 523 |
| Header blocks before the first `import` | 8,783 | 471 |
| `// lib/...` path line at the top | 487 | 470 |
| Dated change logs (`2026-xx-xx`) | 1,611 | 312 |
| Quotes of chat requests (`Omar: "…"`) | 928 | 238 |
| History words (previously / used to / REMOVED / RESTORED / GONE / legacy) | 584 | 195 |
| Fix narratives (REAL fix / bug / follow-up / workaround) | 317 | 131 |
| Figma references / node IDs | 507 / 175 | 151 / 85 |
| ALL-CAPS emphasis prose (NOT / ONLY / NEVER / EXACTLY) | 487 | 196 |
| Decorative dividers (`// ──────`, `// =====`) | 684 | 116 |
| Commented-out code | 24 | 21 |

The same style also lives in platform files: `AndroidManifest.xml`, `Info.plist`, `*.entitlements`, `res/values/strings.xml`, `build.gradle.kts`, both `Fastfile`s and the workflow YAMLs ("Bumped from … (2026-09-16) … See DECISIONS.md 2026-09-09i/j").

Worst headers (comment lines **before** the first import): `event_banner_carousel.dart` 134 · `queue_live_surface.dart` 132 · `activation_discovery_card.dart` 117 · `analytics_service.dart` 114 · `live_event_provider.dart` 98 · `language_switch_splash_page.dart` 86 · `raffle_draw_scan_result_sheet.dart` 79 · `raffle_win_announcement_page.dart` 77 · `raffle_detail_sheet.dart` 75 · `activation_grid_card.dart` 74. Full list in Appendix A.

### 8.2 Why remove them

1. **Readability** — one line in five is a comment; `event_banner_carousel.dart` has 134 comment lines before its first import.
2. **They already lie** — BUG-15 lists four comments that contradict the code (20 s vs 200 s, a non-existent `AppException`, the `minSdk` note, a stale TODO).
3. **They duplicate history that is already stored elsewhere** — git history plus `.claude/DECISIONS.md` (**1.47 MB**), `.claude/STATUS.md` (414 KB) and `.claude/CONTEXT.md` (346 KB).
4. **They contain things that should not ship** — internal conversation quotes, people's names, design-tool node IDs.

### 8.3 Policy — what stays, what goes

**KEEP**

| Kind | Example | Limit |
|---|---|---|
| Short section label inside long `build()` methods | `// Header` · `// Ticket list` · `// Actions` | ≤ 4 words, no punctuation, no dates |
| One-line API doc on public classes/methods **when the contract is not obvious** | `/// Returns null when the user has no ticket for today.` | 1–2 lines |
| A real "why" that would surprise a reader (platform bug, backend quirk) | `// iOS: Keychain survives reinstall, so clear it on first launch.` | ≤ 2 lines, no names/dates |
| Tool directives | `// ignore:` · `// ignore_for_file:` · `// dart format off/on` · `// coverage:ignore-…` | as is |
| TODO with an owner + ticket | `// TODO(FWZ-123): remove after backend v2` | must have an id |
| Generated files | `firebase_options.dart`, `lib/l10n/*` | untouched |

**DELETE**

| Kind | Example from the code |
|---|---|
| File-path header | `// lib/features/home/view/pages/home_content/widgets/event_banner_carousel.dart` |
| Dated change logs | `// 2026-09-06 (Omar: "remove the banner that it static…") — the FIRST/hero page itself is now ALSO removed…` |
| Chat quotes / names | `(Omar: "dont make it for get local time and check it no use the route")` |
| Design-tool references | `last re-verified 2026-07-14r at Light 616:10925 / Dark 557:8934` |
| History & fix stories | `REAL fix: …`, `RESTORED after a working-tree revert…`, `previously…`, `GONE`, `used to` |
| Multi-paragraph rationale (> 3 lines) | move to `.claude/DECISIONS.md` (or an ADR) if still valuable, then delete from code |
| Comments restating the code | `/// The user's id`, `// reset flag`, `// ← same here` |
| Emoji / shouting markers | `// ✅ injected`, `NEVER polling — standing rule` |
| Cross-references to docs/reviews | `See DECISIONS.md 2026-08-04g`, `§3.1`, `REVIEW.md` |
| Commented-out code | 24 lines in 21 files |

### 8.4 How — step by step (safe, zero behaviour change)

| Phase | What | Exit criteria |
|---|---|---|
| **C0 Prepare** | Branch `chore/comment-cleanup`; record baseline (`flutter analyze`, build both platforms, LOC). Decide which long rationales are worth moving into `.claude/DECISIONS.md` (most already are there). | Baseline green |
| **C1 Automated pass** | Write a small Dart script using the `analyzer` package **token stream** (not regex — so `//` inside strings and URLs such as `'https://…'` is never touched). Rules: (1) drop every comment before the first `import/library/part`, except generated files; (2) drop `// lib/…` lines; (3) drop comment lines matching dates `20\d\d-\d\d-\d\d`, names, `Figma`, node-id patterns, `DECISIONS.md`, `REVIEW`, `previously`, `used to`, `RESTORED`, `REMOVED`, `GONE`, `REAL fix`, `follow-up`; (4) drop commented-out code; (5) collapse `///` blocks longer than 3 lines to their first sentence and **report** them for manual review; (6) keep the KEEP list. Run in **dry-run** mode first → per-file report (removed / kept). | Report reviewed and approved |
| **C2 Apply in small PRs** | Apply per area: `core/` → `data/` → `common/` → features A–H → features I–Q → features R–Z (6 PRs). Each PR: `git diff` must contain **only removed comment lines** (verify with `git diff --stat` + a script that fails if any non-comment line changed), `dart format --set-exit-if-changed`, `flutter analyze`, app builds, quick smoke test. | 6 PRs merged |
| **C3 Labels** | In long `build()` methods add short section labels where they help (`// Header`, `// Body`, `// Actions`). Long term these sections become small widgets (§3). | — |
| **C4 Platform files** | Same policy for XML / plist / entitlements / Gradle / Fastfile / workflow YAML. Fix the contradictions in BUG-15 at the same time. | — |
| **C5 Guardrails** | (a) CI step that fails a PR if a Dart file contains `// lib/`, a dated change log, a person's name in a comment, or more than ~15 % comment lines; (b) PR template line "decisions go in the PR description / DECISIONS.md, not in code"; (c) add the policy to `CLAUDE.md` + `.claude/PATTERNS.md` so AI assistants stop writing change-log comments. | Rule enforced |

**Expected result:** ~25,000 → ~3,000–4,000 comment lines; `lib/` shrinks by ~20 %; zero behaviour change.

**Before / after example** — `event_banner_carousel.dart` lines 1–150 (134 comment lines) become:

```dart
import 'dart:async';

import 'package:flutter/material.dart';
// … other imports

const double _kCardHeight = 335;
const Duration _kAutoPlayInterval = Duration(seconds: 20); // ← decide 20 or 200 (BUG-15)

/// Auto-rotating, infinitely looping banner carousel fed by GET /banners?scope=EVENT.
class EventBannerCarousel extends StatefulWidget 
```

---

## 9. Target standards

**Architecture rules** (enforced by lint, e.g. `custom_lint` import rules)
- `view → view_model → (stores | use-cases) → repositories → api/storage`; never the other way.
- `models` import nothing from Flutter, `l10n`, `core/app` or `features`.
- `core/` never imports `features/`.

**Feature folder template**
```
features/<feature>/
  model/            # UI-specific models (presenters, states)
  view/
    <name>_page.dart
    widgets/        # private widgets of this feature only
  view_model/
    <name>_view_model.dart
```

**Base building blocks** (to add in Phase 3)
- `sealed class ViewState<T>` (Loading / Data / Empty / Failure) and a `BaseViewModel` (safe `notify()`, `runGuarded()` that maps exceptions to `AppFailure`).
- `sealed class AppFailure` + `ErrorText.of(context, failure)` — the only place that turns errors into user text.
- `UiEvent` stream for one-shot navigation/sheets.
- `ApiClient` (envelope unwrapping, pagination, typed results), `TokenRefresher`, `AuthSession`, `SessionBootstrapper`, `PaymentFlowService`, `OtpFlowController`, `PasswordPolicy`.
- `AppFormatters` (money/date/time, locale-aware), `HexColor.tryParse`, `JsonX`.

**Design system**
- `ThemeExtension<FwzColors>` with semantic tokens (surface, surfaceVariant, textPrimary, textSecondary, success, warning, danger, brand…); `context.colors`, `context.textStyles`, `context.isDark`.
- Fix the `ColorScheme` mapping (so Material widgets look right without manual checks).
- Shared components from §3 in `lib/common/`, each with a golden test.

**Lints** — include `very_good_analysis` (or a strict subset); re-enable `use_build_context_synchronously`; add `unawaited_futures`, `discarded_futures`, `avoid_catches_without_on_clauses`, `prefer_final_locals`, `always_declare_return_types`.

**Tests** (priority order) — `TokenRefresher`/interceptor · router guard · payment flow state machine · `CartProvider` response mapping · `AppErrorMapper`/`ErrorText` · formatters · model parsing with real API fixtures · golden tests for common components. Targets: core/data ≥ 70 %, view-models ≥ 50 %.

**CI** — format check, analyze, tests, build, app-size budget, dependency audit (`dart pub outdated`), comment guardrail (C5).

**Observability** — Crashlytics with symbols, `AppLogger.error` → crash reporter, plain-text log tags.

---

## 10. Dead code, dependencies & assets

**Dart files never imported anywhere** (verified with the import graph):

| File | Lines |
|---|---|
| `common/layout/social_button.dart` (empty file) | 1 |
| `common/sheets/update_available_sheet.dart` | 177 |
| `core/constants/otp_channel.dart` | 4 |
| `core/responsive/responsive_builder.dart`, `responsive_content_wrapper.dart` | 79 |
| `features/activation_operate/view/widgets/operate_pull_refresh.dart` | 403 |
| `features/cart/view/widgets/cart_redemption_target_sheet.dart` | 141 |
| `features/home/view/pages/home_content/widgets/tournaments_section.dart` (+ `home/model/home_placeholder_data.dart`, used only by it) | 336 + |
| `features/home/view/pages/profile/widgets/circle_progress_painter.dart` | 52 |
| `features/home/view/widgets/live_event_banner.dart` | 217 |
| `features/leaderboard/view/widgets/leaderboard_info_banner.dart` | 76 |
| `features/more/view/more_page.dart` → makes the **whole `features/more`** dead (view model, model, 5 widgets) except `custom_toggle_switch.dart` | 261 + ~620 |
| `features/my_queues/view/widgets/queue_status_glow.dart` | 15 |
| `features/no_internet/model/no_internet_model.dart`, `features/server_down/model/server_down_model.dart` | 36 |
| `features/settings/personal_info/view/avatar_crop_page.dart` | 794 |
| `features/tickets/model/ticket_feature_icons.dart` | 30 |

**Dead code inside live files:** `EventRepository.getAllSponsorsForEvent` (still with the June `is AppErrorCode` bug) and `getEventDays`; `HomeViewModel.onLogout`; `CartProvider.removeOneByPurchasableId` (alias); `LoginModel`; `Validators.validateDiscordUsername` / `validateInGameUid`; `ProfileViewModel.completionPercent`; `HomeContentModel` fields that are always empty (activations, activeQuest, leaderboard); compile-time feature flags.

**Translations:** ≈200 ARB keys have no reference in code (both languages) — remove after a last check.

**Assets**

| Asset | Size | Action |
|---|---|---|
| `assets/videos/splash.mp4` | 5.6 MB | unused (only mentioned in a comment) → delete + remove from pubspec |
| `assets/images/highlights/*` (used by `highlights_section.dart`) | **~35 MB** (13 MB, 11 MB, 5.1 MB, 5.0 MB, 1.2 MB) | convert to WebP ≤ 1080 px (~150–300 KB each) or load from CDN |
| Onboarding PNGs | ~3 MB each | WebP |
| `assets/images/home/banner_decoration.png` | 820 KB | unused → delete |
| `highlights/hightlight4.png`, `home/icons/{active_quest_treasure, activation_controller, global_leaderboard_ranking}.svg`, `qrBox.svg`, `Icons/no_internet.svg` | small | unused → delete |
| Font family `PlusJakartaSans` (14 files) | part of 9.8 MB | unused → delete |
| `Roboto` variants | part of 9.8 MB | keep only the weights the theme uses |
| `assets/data/cities.json` | 1.8 MB | compress or fetch from the API |

**Dependencies to remove/move:** `splash_master_video` (unused), `change_app_package_name` (CLI tool → `dev_dependencies` or remove), `window_manager` (if mobile-only), one of `country_picker` / hand-written list.

**Repository:** remove `pepk.jar`, `.firebase/*.cache`, `nul`.

---

## 11. Execution roadmap

| Phase | Content (IDs) | Effort | Definition of done |
|---|---|---|---|
| **0 — Security & money hotfixes** | SEC-01, SEC-02, SEC-03, SEC-04, SEC-05 (allow-list + disable deep links), SEC-06 (rules), SEC-07, SEC-08, SEC-20 (Crashlytics), BUG-01, BUG-02, BUG-03, BUG-04, BUG-05, BUG-06, BUG-07, BUG-08; quick configs SEC-10 (`allowBackup`), SEC-11 (obfuscation), SEC-12 (pin Paymob), SEC-17 (real CI gate) | 4–6 days | unit tests for TokenRefresher + router guard + payment state machine; manual test: staff logout on a shared device, expired session, offline login, SDK closed after paying |
| **1 — Comment cleanup** | §8 phases C0–C5 | 2–3 days incl. review | ~25K → ~3–4K comment lines, zero code-line changes, guardrail in CI |
| **2 — Dead code, assets, deps** | §10 | 1–2 days | app size measured before/after (expect −40 MB+ in assets) |
| **3 — Foundations** | ApiClient, AuthSession, SessionBootstrapper, AppFailure + ErrorText, base VM/ViewState, formatters, HexColor/JsonX, theme tokens, common components DUP-W01…W10, DI + repository interfaces | 1–1.5 weeks | each building block has tests; lints from §9 enabled |
| **4 — Feature refactors** (risk order) | (1) auth: OtpFlow + PasswordPolicy + AuthHeader (DUP-W11–W13); (2) payment/cart/switch: PaymentFlowService, receipt components (DUP-W14, DUP-L14); (3) tickets / my tickets: split TicketsViewModel, ticket detail components (DUP-W15); (4) staff scanners: QrScanScaffold + ScanSessionViewModel + StaffFeature registry (DUP-W16, INC-13); (5) home/profile (ARC-02, delete `more`); (6) prizes, raffles, quests, activations (one participation store, BUG-12); (7) settings | 3–5 weeks, feature by feature | per feature: no BuildContext in VMs, no repository/`.instance` in views, shared components used, tests for the VM |
| **5 — Guardrails (ongoing)** | CI gates, layer lint rules, coverage targets, size budget, PR template, CLAUDE.md rules | ongoing | — |

**Open decisions for you (product/backend), needed before Phase 0/4:**
1. Backend: device-token delete endpoint (SEC-07), `minSupportedVersion` setting (BUG-06), health endpoint (SEC-15), explicit `isStaff` flag (SEC-14).
2. Firebase: which Auth providers are enabled; who writes `liveEvents/*` (SEC-06).
3. QR strategy: rotating QR or not (SEC-09).
4. Dummy UI (BUG-17): hide, back with data, or remove.
5. Platforms: mobile-only? (ARC-11)
6. Banner rotation: 20 s or 200 s? (BUG-15)

---

## 12. What is already good

Keep these patterns — the refactor should build on them:

- `AppErrorMapper` → localized messages (just needs the missing codes and to become the single path).
- Tokens in secure storage; HTTPS everywhere; socket auth in payload.
- Interceptor-based networking with redaction (needs the fixes above, but the structure is right).
- Sealed `PaymentLaunchOutcome`; `OtpTimerMixin` (where it is used); `QrScannerViewfinder` shared by 8 screens; `AppNetworkImage`; `ShimmerBox`; `AppSafeArea`.
- Socket room reference counting (`enterRoom`/`leaveRoom`); reconnect on connectivity regain.
- Offline / server-down / maintenance overlays as a concept.
- Analytics split by domain (just remove the 460-line forwarding facade on top).
- `AppStateProvider` distinguishes "loading with token while offline" from "unauthenticated" (no login flash on cold start).
- Two-phase push init (`initEarly` / `init`).
- Fastlane + GitHub Actions pipeline with a manual promotion gate (`environment: production`).

---

## Appendix A — Comment hotspots

Top files by comment lines (lines / comment lines / %):

| File | Lines | Comments | % |
|---|---|---|---|
| core/network/api_endpoints.dart | 664 | 457 | 69 % |
| features/raffles/view/raffle_detail_sheet.dart | 929 | 359 | 39 % |
| features/prizes/view/widgets/prize_detail_sheet.dart | 850 | 316 | 37 % |
| features/home/view/pages/home_content/widgets/event_banner_carousel.dart | 735 | 313 | 43 % |
| features/cart/view/widgets/cart_redemption_confirm_sheet.dart | 1,224 | 301 | 25 % |
| features/raffles/view/widgets/raffle_row_card.dart | 820 | 300 | 37 % |
| core/constants/app_colors.dart | 596 | 293 | 49 % |
| core/app/providers/prizes_provider.dart | 751 | 275 | 37 % |
| features/raffles/view/widgets/raffle_card.dart | 700 | 261 | 37 % |
| core/services/queue_surface/queue_live_surface.dart | 678 | 260 | 38 % |
| features/my_tickets/view/widgets/my_ticket_detail_sheet.dart | 1,599 | 251 | 16 % |
| features/activations/view/widgets/activation_grid_card.dart | 612 | 240 | 39 % |
| features/home/view/pages/home_content/widgets/activation_discovery_card.dart | 555 | 240 | 43 % |
| core/errors/app_error_codes.dart | 319 | 239 | 75 % |
| features/home/view/pages/home_content/widgets/activation_discovery_section.dart | 626 | 237 | 38 % |
| data/models/raffle/raffle_model.dart | 536 | 236 | 44 % |
| features/cart/model/cart_model.dart | 676 | 229 | 34 % |
| features/raffle_draw/view_model/raffle_draw_view_model.dart | 605 | 225 | 37 % |
| core/app/providers/participation_provider.dart | 545 | 224 | 41 % |
| data/models/cart/cart_api_model.dart | 860 | 218 | 25 % |
| core/app/providers/app_state_provider.dart | 469 | 207 | 44 % |
| features/home/view/widgets/qr_bottom_sheet.dart | 731 | 207 | 28 % |
| features/activations/model/activation_eligibility.dart | 162 | 123 | **76 %** |
| core/eligibility/* (3 files) | 314 | 223 | **71 %** |
| features/language_switch_splash/view/language_switch_splash_page.dart | 250 | 145 | 58 % |
| core/app/providers/live_event_provider.dart | 299 | 164 | 55 % |

By area: `core/app` 36 %, `features/raffles` 36 %, `core/services` 34 %, `features/home` 28 %, `core/network` 44 %, `core/errors` 52 %, `core/realtime` 47 %, `core/eligibility` 71 % — while `features/auth` is 3 % (the older code was written cleanly; the problem grew with the newer features).

How to regenerate these numbers: a Python/Dart script that counts `//`, `///` and `/* */` lines per file and classifies them by regex (dates, names, `Figma`, history words) — the same script becomes the CI guardrail in phase C5.

---

## Appendix B — Hardcoded user-facing English

| File | Strings |
|---|---|
| `core/app/providers/*` (10 providers) | `'Could not load activations / banners / event data / my queues / quests / raffles / tickets. Please try again.'`, `'Could not save your selection…'` (×6 in PrizesProvider), `'Could not confirm/update/cancel your request…'` |
| `features/payment/view/payment_result_page.dart` | `'Could not verify payment'`, `'Your payment may have been processed. Tap retry to check the status.'`, `'Retry'`, `'Go to Home'` |
| `features/payment/view_model/*` | `'Could not start payment…'`, `'Payment could not be completed…'`, `'Payment is still being processed…'`, `'Could not verify payment. Please tap retry.'` |
| `features/payment/model/payment_model.dart` | `paymentStatus: 'Success' / 'Failed'`, English months, AM/PM |
| `features/my_orders/*` | `'THIS WEEK'`, `'THIS MONTH'`, `'No orders yet'`, `'Your order history will appear here.'`, `'Could not load order(s)…'`, `'Retry'`, `'Go to Home'` |
| `features/settings/change_contact/view/confirm_contact_page.dart` | `'Maximum resend attempts reached. Try again in an hour.'`, `'Resend'`, `'OTP verification required for all changes'`, `'All updates are logged for security'` |
| `features/settings/personal_info/*` | `'Crop Photo'`, `'Cancel'`, `'Use Photo'`, `'Could not update profile…'`, `'Failed to save. Please try again.'`, `'Required'`, `'Select City'`, `'Search city...'`, `'Loading cities...'`, `'No items available.'`, gender label = raw server value |
| `features/tickets/*` | `'Free'`, `'Today'`, `'Tomorrow'`, `'This Weekend'`, `'Esports Event 2026'`, `'5000+ Attendees'`, `'TBA'`, `'Date TBA'`, English months |
| `features/notifications/model/notification_card_model.dart` | `'Just now'`, `'Yesterday'` |
| `features/home/*`, profile/more VMs | `'Guest'`, `'English'` / `'عربي'` |
| `features/activations/view_model/activation_detail_view_model.dart` | `'Could not load this activation…'` |
| `core/constants/permission_keys.dart` | staff role labels (`'Feature Scan'`, `'Activation Admin'`, `'Raffle scan'`, `'Score Admin'`) |
| `core/services/queue_surface/queue_live_surface.dart` | Android notification channel `'Queue status'` (visible in system settings) |
| Models | `'Accumulative …'` in `detailLabel` (order & checkout models), `'TBD'` leaderboard placeholder, English month arrays (11 files) |

---

## Appendix C — Status of the previous review (June 2026)

| Previous item | Status today |
|---|---|
| §2.1 `markRead` double POST | ❌ still open (BUG-04) |
| §2.2 `is AppErrorCode` rethrow guard | ❌ still in code — inside a now-dead method (delete it) |
| §2.3 `e.toString()` leaks (3) | ❌ all 3 still present (BUG-03, BUG-16) |
| §2.4 silent redemption-code catches | ⚠️ apply now maps errors; remove still silent |
| §2.5 dummy data | ⚠️ global rank fixed (uses score API); `'5000+ Attendees'`, `'Esports Event 2026'` still shipped |
| §2.6 TODO stubs on tappable UI | ❌ Agenda/Shop still no-ops |
| §2.7/§2.8 hardcoded English | ⚠️ receipts mostly localized now; providers and error screens still English (Appendix B) |
| §3.1 `_controller` naming | ❌ still, and more variants appeared (INC-07) |
| §3.3 push isolate duplicates base URLs | ❌ still |
| §3.5 `ServerDownViewModel` inside `DioClient` | ❌ still (ARC-05) |
| §5.1 price formatter duplicates | ❌ worse: 19 → **44** |
| §5.2 month arrays | ❌ 11 files |
| §6.1–6.3 `splash_master_video`, `splash.mp4`, `PlusJakartaSans` | ❌ all still bundled |
| §6.5 `pepk.jar` in git | ❌ still |
| §9 tests | ❌ still only the stock counter test |
| §10.1 `use_build_context_synchronously` disabled / `very_good_analysis` unused | ❌ still |
| §4.1 ARB parity | ⚠️ now 2 keys only in Arabic |

---

*End of review — compiled on `staging` @ `15dfa09`, 2026-10-01. No file under `lib/` was modified.*
