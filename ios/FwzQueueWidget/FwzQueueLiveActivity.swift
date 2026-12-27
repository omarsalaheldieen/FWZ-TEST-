// ios/FwzQueueWidget/FwzQueueLiveActivity.swift
//
// FWZ activation-queue Live Activity — lock screen banner + Dynamic Island.
// PREPARED BY CLAUDE FOR MORA — NOT compiled until added to the Widget
// Extension target in Xcode. Full setup: .claude/MORA_LIVE_ACTIVITY_SETUP.md
//
// 2026-09-19 REDESIGN (Omar, 4 reference screenshots — see DECISIONS.md
// same-day entry) — priority-based single render, replacing the old
// "ticket stub" single-queue design (2026-08-05d/e) entirely:
//   • QUEUED_STRIP mode: user has ONLY queued participations (no called/
//     playing), across any number of games. Shows a "Queued" header + a
//     row of small square game icons (name below each), dynamic count —
//     matches reference images 1 & 2 (2 icons, 5 icons). This REVERSES
//     2026-08-05c/d's "one queue only, ever" rule — Omar explicitly
//     confirmed reverting that for this lighter-weight icon-strip design
//     (AskUserQuestion, 2026-09-19).
//   • CALLED mode: any participation is WAITING_AREA. Collapses to ONE
//     card — image, title, "#<queue number>", orange "Called" pill with a
//     clock glyph — matches reference image 3. All queued icons drop out.
//   • PLAYING mode: any participation is PLAYING. Same card, blue theme,
//     "Playing" pill with a controller glyph — matches reference image 4.
//     Both Called and Queued drop out.
//   • SINGLE: defensive fallback (active participations exist but somehow
//     matched none of the above) — same card shape, neutral/lime theme.
// Priority order Playing > Called > Queued-strip > Single — Dart
// (`QueueLiveSurface._pickQueueDisplay`) picks exactly ONE thing to show
// and sends a `mode`-tagged payload; this file only renders it.
//
// The single-card visual language (two-layer border — thin outer accent
// + thicker-on-the-left inner edge — diagonal gradient fill, solid-color
// status pill) mirrors the in-app `QueueStatusGradientCard`
// (lib/features/my_queues/view/widgets/queue_status_gradient_card.dart)
// and Android's `QueueNotificationController.kt`, so all three surfaces
// read as the same design.
//
// DESIGN (FWZ brand):
//   • Background: deep purple #120032 (AppColors.darkBg).
//   • Card layer: #29135F (darkLayer2).
//   • Accent / queue number: lime #D2FF00 (darkPrimary) — SINGLE fallback.
//   • Called theme: gradient #34122B → #B1520F, accent/border #FF7A00,
//     badge text #FFCA99 (AppColors queueCalled*).
//   • Playing theme: gradient #171459 → #2E63FF, accent/border #2E6BFF,
//     badge text #BED1FF (AppColors queuePlaying* / info).
//   • Text: #EDFBFF (darkText) / muted #D1CCD8.
//   • Leading: FWZ app glyph + "FWZ" wordmark + a small static "live" dot.
//
// HARD RULES (live_activities plugin — violating = silent no-show):
//   1. struct named EXACTLY `LiveActivitiesAppAttributes`.
//   2. UserDefaults suite == QueueLiveSurface._appGroupId
//      ("group.com.fwz.liveactivity").
//   3. Read keys via context.attributes.prefixedKey("<key>").
//
// Data keys from Flutter (queue_live_surface.dart's `_buildIosData` —
// keep in lockstep):
//   appName (String, always "FWZ") · mode (String — QUEUED_STRIP /
//   PLAYING / CALLED / SINGLE) ·
//   -- single-card modes --
//   activationName (String) · queueNumber (Int) · badgeLabel (String,
//   pre-localized status pill text) · activationImage (file path in App
//   Group container, optional) ·
//   -- QUEUED_STRIP mode --
//   queuedTitle (String, pre-localized "Queued") · queuedCount (Int,
//   total queued — informational) · queuedOverflow (Int, how many more
//   beyond the up-to-5 shown) · queuedName0..queuedName4 (String, only
//   as many keys as there are shown items) · queuedImage0..queuedImage4
//   (file path, optional per item).

import ActivityKit
import SwiftUI
import WidgetKit

// MUST match the App Group created in Xcode for Runner + this extension.
let sharedDefault = UserDefaults(suiteName: "group.com.fwz.liveactivity")!

// ── FWZ brand palette ───────────────────────────────────────────────────────
extension Color {
  static let fwzBg = Color(red: 0.071, green: 0.000, blue: 0.196) // #120032
  static let fwzCard = Color(red: 0.161, green: 0.075, blue: 0.373) // #29135F
  static let fwzLime = Color(red: 0.824, green: 1.000, blue: 0.000) // #D2FF00
  static let fwzAccent = Color(red: 0.835, green: 0.000, blue: 0.380) // #D50061
  static let fwzText = Color(red: 0.929, green: 0.984, blue: 1.000) // #EDFBFF
  static let fwzMuted = Color(red: 0.820, green: 0.800, blue: 0.847) // #D1CCD8

  // Called theme (AppColors.queueCalled*) — orange/amber.
  static let fwzCalledStart = Color(red: 0.204, green: 0.071, blue: 0.169) // #34122B
  static let fwzCalledEnd = Color(red: 0.694, green: 0.322, blue: 0.059) // #B1520F
  static let fwzCalledAccent = Color(red: 1.000, green: 0.478, blue: 0.000) // #FF7A00
  static let fwzCalledBadgeText = Color(red: 1.000, green: 0.792, blue: 0.600) // #FFCA99

  // Playing theme (AppColors.queuePlaying* / info) — blue.
  static let fwzPlayingStart = Color(red: 0.090, green: 0.078, blue: 0.349) // #171459
  static let fwzPlayingEnd = Color(red: 0.180, green: 0.388, blue: 1.000) // #2E63FF
  static let fwzPlayingAccent = Color(red: 0.180, green: 0.420, blue: 1.000) // #2E6BFF
  static let fwzPlayingBadgeText = Color(red: 0.745, green: 0.820, blue: 1.000) // #BED1FF
}

struct LiveActivitiesAppAttributes: ActivityAttributes, Identifiable {
  public typealias LiveDeliveryData = ContentState

  public struct ContentState: Codable, Hashable {}

  var id = UUID()
}

extension LiveActivitiesAppAttributes {
  func prefixedKey(_ key: String) -> String {
    return "\(id)_\(key)"
  }
}

// ── Shared value readers ─────────────────────────────────────────────────────
struct QueueData {
  /// "QUEUED_STRIP" | "PLAYING" | "CALLED" | "SINGLE" — see file header.
  let mode: String
  let appName: String

  // Single-card fields (PLAYING / CALLED / SINGLE).
  let activationName: String
  let queueNumber: Int
  let badgeLabel: String
  let imageName: String?

  // QUEUED_STRIP fields.
  let queuedTitle: String
  let queuedItems: [QueuedItem]
  let queuedOverflow: Int

  struct QueuedItem {
    let name: String
    let imageName: String?
  }

  init(_ ctx: ActivityViewContext<LiveActivitiesAppAttributes>) {
    self.init(attrs: ctx.attributes)
  }

  init(attrs: LiveActivitiesAppAttributes) {
    func str(_ key: String) -> String? {
      sharedDefault.string(forKey: attrs.prefixedKey(key))
    }

    mode = str("mode") ?? "SINGLE"
    appName = str("appName") ?? "FWZ"

    activationName = str("activationName") ?? "FWZ"
    queueNumber = sharedDefault.integer(forKey: attrs.prefixedKey("queueNumber"))
    badgeLabel = str("badgeLabel") ?? ""
    imageName = str("activationImage")

    queuedTitle = str("queuedTitle") ?? "Queued"
    queuedOverflow = sharedDefault.integer(forKey: attrs.prefixedKey("queuedOverflow"))

    // Numbered keys, only as many as Dart actually wrote (up to 5) — stop
    // at the first missing one rather than assuming all 5 exist.
    var items: [QueuedItem] = []
    for i in 0..<5 {
      guard let name = str("queuedName\(i)") else { break }
      items.append(QueuedItem(name: name, imageName: str("queuedImage\(i)")))
    }
    queuedItems = items
  }
}

// Loads a thumbnail. The live_activities plugin stores the downloaded/
// resized image in the App Group container and writes its FILE PATH into
// the prefixed key, so we read it directly with contentsOfFile.
func sharedGroupImage(_ path: String?) -> UIImage? {
  guard let path = path, !path.isEmpty else { return nil }
  return UIImage(contentsOfFile: path)
}

// Precompiled visual theme for one single-card mode — mirrors
// QueueNotificationController.kt's `CardTheme` (same reasoning: each
// platform owns its own copy of the exact palette rather than passing
// raw colors over the method channel / App Group).
struct CardTheme {
  let accent: Color // outer border / status-icon tint
  let gradientStart: Color
  let gradientEnd: Color
  let badgeText: Color
  let badgeIcon: String // SF Symbol name
}

func cardTheme(for mode: String) -> CardTheme {
  switch mode {
  case "PLAYING":
    return CardTheme(
      accent: .fwzPlayingAccent,
      gradientStart: .fwzPlayingStart,
      gradientEnd: .fwzPlayingEnd,
      badgeText: .fwzPlayingBadgeText,
      badgeIcon: "gamecontroller.fill"
    )
  case "CALLED":
    return CardTheme(
      accent: .fwzCalledAccent,
      gradientStart: .fwzCalledStart,
      gradientEnd: .fwzCalledEnd,
      badgeText: .fwzCalledBadgeText,
      badgeIcon: "clock.fill"
    )
  default: // SINGLE — defensive fallback, neutral/lime theme.
    return CardTheme(
      accent: .fwzLime,
      gradientStart: .fwzBg,
      gradientEnd: .fwzCard,
      badgeText: .fwzMuted,
      badgeIcon: "bell.badge.fill"
    )
  }
}

@main
struct FwzQueueWidgetBundle: WidgetBundle {
  var body: some Widget {
    FwzQueueLiveActivity()
  }
}

struct FwzQueueLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: LiveActivitiesAppAttributes.self) { context in
      LockScreenView(data: QueueData(context))
        .activityBackgroundTint(Color.fwzBg)
        .activitySystemActionForegroundColor(Color.fwzLime)
    } dynamicIsland: { context in
      let d = QueueData(context)
      let t = cardTheme(for: d.mode)
      let isStrip = d.mode == "QUEUED_STRIP"

      return DynamicIsland {
        // ── Expanded (long-press) ─────────────────────────────────────
        DynamicIslandExpandedRegion(.leading) {
          HStack(spacing: 8) {
            AppGlyph(size: 24)
            VStack(alignment: .leading, spacing: 1) {
              HStack(spacing: 5) {
                Text(d.appName)
                  .font(.system(size: 12, weight: .heavy))
                  .foregroundColor(.fwzText)
                LiveDot()
              }
              Text(isStrip ? d.queuedTitle : d.activationName)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.fwzMuted)
                .lineLimit(1)
            }
          }
        }
        DynamicIslandExpandedRegion(.trailing) {
          if isStrip {
            Text("\(d.queuedItems.count + d.queuedOverflow)")
              .font(.system(size: 20, weight: .heavy, design: .rounded))
              .foregroundColor(.fwzLime)
          } else {
            Image(systemName: t.badgeIcon)
              .font(.system(size: 22))
              .foregroundColor(t.accent)
          }
        }
        DynamicIslandExpandedRegion(.bottom) {
          if isStrip {
            HStack(spacing: 8) {
              ForEach(Array(d.queuedItems.prefix(4).enumerated()), id: \.offset) { _, item in
                ActivationThumb(imageName: item.imageName, side: 30)
              }
              let restCount = max(d.queuedItems.count - 4, 0) + d.queuedOverflow
              if restCount > 0 {
                Text("+\(restCount)")
                  .font(.system(size: 12, weight: .bold))
                  .foregroundColor(.fwzMuted)
              }
              Spacer(minLength: 0)
            }
            .padding(.top, 2)
          } else {
            HStack(spacing: 10) {
              ActivationThumb(imageName: d.imageName, side: 30)
              VStack(alignment: .leading, spacing: 1) {
                Text(d.activationName)
                  .font(.system(size: 13, weight: .semibold))
                  .foregroundColor(.fwzText)
                  .lineLimit(1)
                Text(d.badgeLabel)
                  .font(.system(size: 11, weight: .medium))
                  .foregroundColor(t.accent)
              }
              Spacer(minLength: 0)
              Text("#\(d.queueNumber)")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.fwzMuted)
            }
            .padding(.top, 2)
          }
        }
      } compactLeading: {
        if isStrip {
          Image(systemName: "person.2.fill")
            .font(.system(size: 13))
            .foregroundColor(.fwzText)
        } else {
          ActivationThumb(imageName: d.imageName, side: 20)
        }
      } compactTrailing: {
        if isStrip {
          Text("\(d.queuedItems.count + d.queuedOverflow)")
            .font(.system(size: 13, weight: .bold))
            .foregroundColor(.fwzLime)
        } else {
          Image(systemName: t.badgeIcon)
            .font(.system(size: 14))
            .foregroundColor(t.accent)
        }
      } minimal: {
        if isStrip {
          Image(systemName: "person.2.fill")
            .foregroundColor(.fwzLime)
        } else {
          Image(systemName: t.badgeIcon)
            .foregroundColor(t.accent)
        }
      }
      .keylineTint(Color.fwzLime)
    }
  }
}

// ── Lock-screen / notification-shade banner ─────────────────────────────────
// Branches on mode — QUEUED_STRIP gets the icon-strip layout, every other
// mode gets the single collapsed card. See file header for the reference
// images each maps to.
struct LockScreenView: View {
  let data: QueueData

  var body: some View {
    Group {
      if data.mode == "QUEUED_STRIP" {
        QueuedStripCardView(data: data)
      } else {
        SingleQueueCardView(data: data)
      }
    }
  }
}

// "Queued" — a header row + up to 5 small square game icons (name below
// each), plus an overflow "+N" tile. Matches reference images 1 & 2 (2
// icons and 5 icons respectively) — the row simply has as many tiles as
// there are queued games, no fixed slot count on this platform (SwiftUI,
// unlike Android's RemoteViews, can lay out a genuinely dynamic HStack).
struct QueuedStripCardView: View {
  let data: QueueData

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack(spacing: 6) {
        Image(systemName: "person.2.fill")
          .font(.system(size: 13))
          .foregroundColor(.fwzText)
        Text(data.queuedTitle)
          .font(.system(size: 13, weight: .bold))
          .foregroundColor(.fwzText)
      }
      HStack(spacing: 10) {
        ForEach(Array(data.queuedItems.enumerated()), id: \.offset) { _, item in
          VStack(spacing: 4) {
            ActivationThumb(imageName: item.imageName, side: 42)
            Text(item.name)
              .font(.system(size: 9, weight: .medium))
              .foregroundColor(.fwzMuted)
              .lineLimit(1)
              .frame(width: 44)
          }
        }
        if data.queuedOverflow > 0 {
          VStack(spacing: 4) {
            ZStack {
              RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.fwzCard)
                .frame(width: 42, height: 42)
              Text("+\(data.queuedOverflow)")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.fwzText)
            }
            // Empty label to keep the overflow tile's column the same
            // height as the icon+label tiles beside it.
            Text(" ")
              .font(.system(size: 9))
          }
        }
        Spacer(minLength: 0)
      }
    }
    .padding(14)
  }
}

// Single collapsed card — PLAYING / CALLED / SINGLE. Two-layer border
// (thin outer accent, thicker-on-the-left inner edge — same technique as
// the in-app QueueStatusGradientCard and Android's fwz_notif_outer/inner)
// + a diagonal gradient fill + a solid-color status pill. Matches
// reference images 3 (Called, orange) & 4 (Playing, blue).
struct SingleQueueCardView: View {
  let data: QueueData

  var body: some View {
    let t = cardTheme(for: data.mode)

    ZStack {
      RoundedRectangle(cornerRadius: 16, style: .continuous)
        .fill(t.accent)
      RoundedRectangle(cornerRadius: 14, style: .continuous)
        .fill(
          LinearGradient(
            colors: [t.gradientStart, t.gradientEnd],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          )
        )
        .padding(EdgeInsets(top: 1.5, leading: 6, bottom: 1.5, trailing: 1.5))

      HStack(spacing: 12) {
        ActivationThumb(imageName: data.imageName, side: 48)

        VStack(alignment: .leading, spacing: 2) {
          Text(data.activationName)
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(.fwzText)
            .lineLimit(1)
          Text("#\(data.queueNumber)")
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.fwzMuted)
        }

        Spacer(minLength: 4)

        HStack(spacing: 4) {
          Image(systemName: t.badgeIcon)
            .font(.system(size: 10))
          Text(data.badgeLabel)
            .font(.system(size: 11, weight: .bold))
            .lineLimit(1)
        }
        .foregroundColor(t.badgeText)
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Capsule().fill(t.gradientStart))
      }
      .padding(12)
    }
    .fixedSize(horizontal: false, vertical: true)
  }
}

// ── Reusable pieces ──────────────────────────────────────────────────────────

// Small static "live" indicator — a ring + solid core, no animation.
// Live Activity content updates are event-driven (a fresh sync call),
// not a continuous animation loop the OS would need to keep alive, so a
// static glyph reads as "live" without relying on motion that could get
// throttled in the background.
struct LiveDot: View {
  var body: some View {
    ZStack {
      Circle()
        .stroke(Color.fwzLime.opacity(0.35), lineWidth: 2)
        .frame(width: 8, height: 8)
      Circle()
        .fill(Color.fwzLime)
        .frame(width: 4, height: 4)
    }
  }
}

// FWZ app glyph. Prefers a real "AppGlyph" image (drop the FWZ logo into
// the FwzQueueWidget target's Assets.xcassets as an image set named
// exactly "AppGlyph" — see .claude/MORA_LIVE_ACTIVITY_SETUP.md). Tries the
// SwiftUI asset lookup first (works when the asset is in THIS extension's
// catalog), then a UIImage bundle lookup as a secondary path; only if
// BOTH miss does it draw the FWZ "runner" placeholder. Setting the asset
// makes the placeholder disappear — no code change needed.
struct AppGlyph: View {
  let size: CGFloat

  var body: some View {
    Group {
      if hasAsset {
        Image("AppGlyph")
          .resizable()
          .renderingMode(.original)
          .aspectRatio(contentMode: .fit)
      } else {
        ZStack {
          RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
            .fill(Color.fwzCard)
          Image(systemName: "figure.run")
            .font(.system(size: size * 0.58, weight: .black))
            .foregroundColor(.fwzLime)
        }
      }
    }
    .frame(width: size, height: size)
    .clipShape(RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
  }

  // True if an "AppGlyph" asset exists in the extension bundle. UIImage's
  // lookup is the reliable presence check across the extension's catalog.
  private var hasAsset: Bool {
    UIImage(named: "AppGlyph") != nil
  }
}

// A single game/activation thumbnail with a brand-tinted rounded frame +
// a soft drop shadow for depth; falls back to the app glyph on a card
// background when there's no image. Used for both the single-card image
// and each icon in the QUEUED_STRIP row — [imageName] is whichever image
// applies (the single card's `activationImage`, or one queued item's
// `queuedImageN`).
struct ActivationThumb: View {
  let imageName: String?
  let side: CGFloat

  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: side * 0.26, style: .continuous)
        .fill(Color.fwzCard)
      if let ui = sharedGroupImage(imageName) {
        Image(uiImage: ui)
          .resizable()
          .aspectRatio(contentMode: .fill)
      } else {
        AppGlyph(size: side * 0.56)
      }
    }
    .frame(width: side, height: side)
    .clipShape(RoundedRectangle(cornerRadius: side * 0.26, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: side * 0.26, style: .continuous)
        .stroke(Color.fwzLime.opacity(0.35), lineWidth: 1)
    )
    .shadow(color: Color.black.opacity(0.25), radius: 4, y: 2)
  }
}
