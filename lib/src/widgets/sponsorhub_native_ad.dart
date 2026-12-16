import 'package:flutter/material.dart';
import '../models.dart';
import '../sponsorhub_ads_sdk.dart';

class SponsorHubNativeAd extends StatefulWidget {
  const SponsorHubNativeAd({
    super.key,
    required this.slotId,
    required this.builder,
    this.onNoFill,
  });

  final String slotId;
  final Widget Function(BuildContext context, SponsorHubAd ad, VoidCallback onTap) builder;
  final VoidCallback? onNoFill;

  @override
  State<SponsorHubNativeAd> createState() => _SponsorHubNativeAdState();
}

class _SponsorHubNativeAdState extends State<SponsorHubNativeAd> {
  SponsorHubAd? _ad;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ad = await SponsorHubAds.instance.loadAd(widget.slotId);
    if (!mounted) return;
    if (ad == null) {
      widget.onNoFill?.call();
      return;
    }
    setState(() => _ad = ad);
    await SponsorHubAds.instance.client.trackImpression(ad);
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null) return const SizedBox.shrink();
    return widget.builder(context, ad, () {
      SponsorHubAds.instance.client.trackClick(ad);
    });
  }
}
