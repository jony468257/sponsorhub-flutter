import 'package:flutter/material.dart';
import 'package:sponsorhub_ads/sponsorhub_ads.dart';

void main() {
  SponsorHubAds.initialize(
    publisherKey: 'YOUR_PUBLISHER_SDK_KEY',
    baseUrl: 'https://your-sponsorhub-domain.com',
  );
  runApp(const MaterialApp(home: ExampleHomePage()));
}

class ExampleHomePage extends StatelessWidget {
  const ExampleHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SponsorHub Flutter Demo')),
      body: Center(
        child: SponsorHubBannerAd(
          slotId: 'SN-XXXXXXXX',
          adSize: SponsorHubAdSize.banner320x50,
          onAdLoaded: (ad) => debugPrint('Loaded: ${ad.title}'),
          onNoFill: () => debugPrint('No fill'),
        ),
      ),
    );
  }
}
