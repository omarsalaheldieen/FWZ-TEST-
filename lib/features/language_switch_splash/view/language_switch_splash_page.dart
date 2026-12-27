import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/app/providers/activations_provider.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/banner_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/app/providers/featured_banners_provider.dart';
import 'package:fwz/core/app/providers/featured_games_provider.dart';
import 'package:fwz/core/app/providers/leaderboard_provider.dart';
import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/app/providers/prizes_provider.dart';
import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/app/providers/score_provider.dart';
import 'package:fwz/core/app/providers/tickets_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/routing/event_location.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/data/models/user/update_profile_request.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Same-process "relaunch" after a language switch: syncs the language to
/// the server, reloads every provider in the new language, then goes Home.
class LanguageSwitchSplashPage extends StatefulWidget {
  /// Where to land afterwards; defaults to the current event page.
  final String? returnTo;

  const LanguageSwitchSplashPage({super.key, this.returnTo});

  @override
  State<LanguageSwitchSplashPage> createState() =>
      _LanguageSwitchSplashPageState();
}

class _LanguageSwitchSplashPageState extends State<LanguageSwitchSplashPage> {
  /// Minimum display time, so an instant reload doesn't read as a flicker.
  static const _kMinDisplay = Duration(milliseconds: 550);

  @override
  void initState() {
    super.initState();
    // Deferred a frame: providers notify synchronously when reloading, which
    // would land inside this page's first build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_run());
    });
  }

  Future<void> _run() async {
    final startedAt = DateTime.now();

    final signedIn = context.read<AppStateProvider>().isAuthenticated;

    // Language PATCH first (signed-in only), then the concurrent reloads.
    if (signedIn) await _syncLanguageToServer();

    // Same reload set as the event page's pull-to-refresh; eagerError: false
    // so one failure doesn't block the rest.
    await Future.wait([
      EventsProvider.instance.reload(),
      FeaturedBannersProvider.instance.reload(),
      if (EventProvider.instance.hasData) EventProvider.instance.reload(),
      // Public, scoped to the opened event.
      if (EventProvider.instance.hasData) ...[
        ActivationsProvider.instance.reload(),
        QuestsProvider.instance.reload(),
        RafflesProvider.instance.reload(),
        // Lazy screens: only if they were opened (localized names).
        if (LeaderboardProvider.instance.isInUse)
          LeaderboardProvider.instance.reload(),
        if (PrizesProvider.instance.isInUse) PrizesProvider.instance.reload(),
        BannerProvider.instance.reload(),
        FeaturedGamesProvider.instance.reload(),
      ],
      if (signedIn) ...[
        UserTicketsProvider.instance.reload(),
        ParticipationProvider.instance.reload(),
        ScoreProvider.instance.load(),
        NotificationProvider.instance.refreshUnread(),
        // Only if Tickets was opened this session.
        if (TicketsProvider.instance.hasData) TicketsProvider.instance.reload(),
      ],
    ], eagerError: false);

    final elapsed = DateTime.now().difference(startedAt);
    if (elapsed < _kMinDisplay) {
      await Future.delayed(_kMinDisplay - elapsed);
    }

    if (!mounted) return;
    // go(), not push(): a fresh stack, like a real relaunch.
    context.go(widget.returnTo ?? currentEventLocation());
  }

  /// PATCH /me with the stored language code. Fail-soft: errors are only
  /// logged, never blocking the reload or navigation.
  Future<void> _syncLanguageToServer() async {
    try {
      final code = AppStorage.getLanguageCode();
      if (code == null) return;
      final user = await ProfileRepository.instance.updateProfile(
        UpdateProfileRequest(language: code),
      );
      if (!mounted) return;
      await context.read<UserProvider>().setUser(user);
    } catch (e, st) {
      AppLogger().error(
        '[LanguageSwitchSplashPage] sync language to server failed',
        e,
        st,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Same image and background as the native splash (no video).
    return Scaffold(
      backgroundColor: AppColors.onboardingBG,
      body: Center(
        child: Image.asset(
          'assets/images/splashScreen.png',
          width: 160.w,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
