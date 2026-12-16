import 'package:flutter/material.dart';
import '../models.dart';
import '../sponsorhub_ads_sdk.dart';

class SponsorHubBannerAd extends StatefulWidget {
  const SponsorHubBannerAd({
    super.key,
    required this.slotId,
    this.adSize = SponsorHubAdSize.banner320x50,
    this.onAdLoaded,
    this.onNoFill,
    this.onError,
    this.onAdClicked,
  });

  final String slotId;
  final SponsorHubAdSize adSize;
  final void Function(SponsorHubAd ad)? onAdLoaded;
  final VoidCallback? onNoFill;
  final void Function(Object error)? onError;
  final void Function(String? redirectUrl)? onAdClicked;

  @override
  State<SponsorHubBannerAd> createState() => _SponsorHubBannerAdState();
}

class _SponsorHubBannerAdState extends State<SponsorHubBannerAd> {
  SponsorHubAd? _ad;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final ad = await SponsorHubAds.instance.loadAd(widget.slotId);
      if (!mounted) return;
      setState(() {
        _ad = ad;
        _loading = false;
      });
      if (ad == null) {
        widget.onNoFill?.call();
      } else {
        widget.onAdLoaded?.call(ad);
        await SponsorHubAds.instance.client.trackImpression(ad);
      }
    } catch (err) {
      if (!mounted) return;
      setState(() => _loading = false);
      widget.onError?.call(err);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _ad == null) {
      return const SizedBox.shrink();
    }
    final ad = _ad!;
    return GestureDetector(
      onTap: () async {
        final redirect = await SponsorHubAds.instance.client.trackClick(ad);
        widget.onAdClicked?.call(redirect ?? ad.targetUrl);
      },
      child: Container(
        width: widget.adSize.width,
        height: widget.adSize.height,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            if (ad.creativeImageUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(ad.creativeImageUrl!, width: 38, height: 38, fit: BoxFit.cover),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                ad.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF16C59A),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                ad.ctaLabel,
                style: const TextStyle(color: Color(0xFF04241A), fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
