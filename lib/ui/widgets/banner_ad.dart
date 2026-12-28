import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/native_bridge.dart';

/// Gathers ad consent (UMP, required for EEA/UK users) and starts the Ads SDK.
class Ads {
  static final ready = ValueNotifier<bool>(false);

  /// True as soon as an ad is expected. The room is kept free from then on: a
  /// banner that pushes the page down makes people tap the wrong thing.
  static final slotOpen = ValueNotifier<bool>(false);
  static String _unitId = '';

  /// Never called for Plus members, so nothing ad-related even loads for them.
  static Future<void> init() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (_unitId.isNotEmpty) return;
    _unitId = await adUnitId();
    if (_unitId.isEmpty) return;
    slotOpen.value = true;

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => _start()),
      (_) => _start(),
    );
  }

  static Future<void> _start() async {
    if (ready.value) return;
    if (!await ConsentInformation.instance.canRequestAds()) {
      slotOpen.value = false;
      return;
    }
    slotOpen.value = true;
    await MobileAds.instance.initialize();
    ready.value = true;
  }

  static Future<bool> privacyOptionsRequired() async {
    if (_unitId.isEmpty) return false;
    return await ConsentInformation.instance
            .getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
  }

  static Future<void> showPrivacyOptions() =>
      ConsentForm.showPrivacyOptionsForm((_) => _start());
}

/// Compact 320x50 banner at the top of the app.
class BannerAdView extends StatefulWidget {
  const BannerAdView({super.key});

  @override
  State<BannerAdView> createState() => _BannerAdViewState();
}

class _BannerAdViewState extends State<BannerAdView> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    Ads.ready.addListener(_load);
    _load();
  }

  void _load() {
    if (!Ads.ready.value || _ad != null) return;
    _ad = BannerAd(
      adUnitId: Ads._unitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          Ads.slotOpen.value = true;
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          // Probably offline.
          Ads.slotOpen.value = false;
          if (mounted) setState(() => _ad = null);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    Ads.ready.removeListener(_load);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    return ValueListenableBuilder(
      valueListenable: Ads.slotOpen,
      builder: (context, open, child) => AnimatedSize(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        child: open ? child : const SizedBox(width: double.infinity),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: SizedBox(
          width: AdSize.banner.width.toDouble(),
          height: AdSize.banner.height.toDouble(),
          child: ad != null && _loaded ? AdWidget(ad: ad) : null,
        ),
      ),
    );
  }
}
