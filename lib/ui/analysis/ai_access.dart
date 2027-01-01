import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ai/ai_client.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/analysis_state.dart';
import '../../state/premium_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../links.dart';
import '../plus/paywall_screen.dart';

/// Whether the AI may be asked now. Shows what is sent and asks for consent
/// the first time, or the paywall when this month's free use is gone.
Future<bool> mayAskAi(
  BuildContext context,
  AiFeature feature, {
  bool plusOnly = false,
}) async {
  final state = context.read<AnalysisState>();
  // Without a server nothing is sent and nothing is sold.
  if (!state.aiConfigured) return true;
  if (needsPlus(context, feature, plusOnly: plusOnly)) {
    await openPaywall(context);
    return false;
  }
  if (state.consented) return true;
  final yes = await openSheet<bool>(context, (_) => const _Consent()) ?? false;
  if (yes) await state.acceptConsent();
  return yes;
}

bool needsPlus(
  BuildContext context,
  AiFeature feature, {
  bool plusOnly = false,
}) {
  final state = context.read<AnalysisState>();
  return state.aiConfigured &&
      !context.read<PremiumState>().isPlus &&
      (plusOnly || state.freeLeft(feature) == 0);
}

/// "Free once a month" or "Free again on 1 January"; null for members.
String? freeUseText(BuildContext context, AiFeature feature) {
  final state = context.watch<AnalysisState>();
  if (!state.aiConfigured || context.watch<PremiumState>().isPlus) return null;
  final l10n = AppLocalizations.of(context);
  if (state.freeLeft(feature) > 0) return l10n.aiFreeMonthly;
  final now = appNow();
  return l10n.aiFreeAgain(
    DateFormat.MMMMd(l10n.localeName).format(DateTime(now.year, now.month + 1)),
  );
}

String failureText(AppLocalizations l10n, AiFailure failure) =>
    switch (failure) {
      AiFailure.offline => l10n.aiOffline,
      AiFailure.dailyLimit => l10n.aiDailyLimit,
      AiFailure.declined => l10n.aiDeclined,
      AiFailure.freeUsedUp => l10n.aiTrialOver,
      AiFailure.unavailable => l10n.aiUnavailable,
    };

class _Consent extends StatelessWidget {
  const _Consent();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const IconTile(AppIcons.shieldCheck, size: 56),
        const SizedBox(height: 16),
        SheetHeader(l10n.consentTitle, body: l10n.consentBody),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () =>
              launchUrl(privacyUrl, mode: LaunchMode.externalApplication),
          child: Text(l10n.privacyPolicy),
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          label: l10n.consentAccept,
          onTap: () => Navigator.pop(context, true),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.notNow),
        ),
      ],
    );
  }
}
