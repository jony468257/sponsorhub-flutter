import 'package:flutter_test/flutter_test.dart';
import 'package:sponsorhub_ads/sponsorhub_ads.dart';

void main() {
  test('SponsorHubAd.fromServeJson parses valid response and handles no_fill', () {
    final ad = SponsorHubAd.fromServeJson({
      'status': 'success',
      'slot_id': 'SN-FLT1234',
      'format': 'mobile_banner',
      'dimension': '320x50',
      'event_token': 'tok.sig',
      'ad': {
        'campaign_id': 77,
        'title': 'Flutter Promo',
        'creative_type': 'image',
        'creative_image_url': 'https://cdn.example.com/ad.png',
        'cta_label': 'Install',
        'target_url': 'https://example.com',
        'pricing_model': 'cpm',
      },
    });

    expect(ad, isNotNull);
    expect(ad!.campaignId, 77);
    expect(ad.slotId, 'SN-FLT1234');

    final noFill = SponsorHubAd.fromServeJson({'status': 'no_fill', 'ad': null});
    expect(noFill, isNull);
  });
}
