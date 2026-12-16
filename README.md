# SponsorHub Flutter SDK (`sponsorhub_ads`)

Official Flutter SDK for displaying SponsorHub advertiser campaigns across Android & iOS.

## Installation (Local Package Archive)
1. Download `sponsorhub_ads-1.0.0.zip` from `/developer-ad-sdk` and extract it into `packages/sponsorhub_ads`.
2. Add it to your app's `pubspec.yaml`:
```yaml
dependencies:
  sponsorhub_ads:
    path: ./packages/sponsorhub_ads
```
> Note: `sponsorhub_ads` is an unpublished local release (`publish_to: none`).

## Quick Start
```dart
import 'package:sponsorhub_ads/sponsorhub_ads.dart';

void main() {
  SponsorHubAds.initialize(
    publisherKey: 'YOUR_PUBLISHER_SDK_KEY',
    baseUrl: 'https://your-sponsorhub-domain.com',
  );
  runApp(const MyApp());
}
```
