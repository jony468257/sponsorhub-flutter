import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

class SponsorHubClient {
  SponsorHubClient({
    required this.publisherKey,
    required String baseUrl,
    http.Client? httpClient,
  })  : baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
        _http = httpClient ?? http.Client();

  final String publisherKey;
  final String baseUrl;
  final http.Client _http;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'X-Publisher-Key': publisherKey,
      };

  Future<SponsorHubAd?> serveAd(String slotId) async {
    final uri = Uri.parse('$baseUrl/api/v1/sdk/ads/serve')
        .replace(queryParameters: {'slot_id': slotId.trim()});
    final res = await _http.get(uri, headers: _headers);
    final body = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SponsorHubAdException(
        (body['message'] ?? 'Ad serve failed').toString(),
        statusCode: res.statusCode,
      );
    }

    return SponsorHubAd.fromServeJson(body);
  }

  Future<bool> trackImpression(SponsorHubAd ad) async {
    final uri = Uri.parse('$baseUrl/api/v1/sdk/ads/impression');
    final res = await _http.post(
      uri,
      headers: _headers,
      body: jsonEncode({
        'slot_id': ad.slotId,
        'campaign_id': ad.campaignId,
        'event_token': ad.eventToken,
      }),
    );
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  Future<String?> trackClick(SponsorHubAd ad) async {
    final uri = Uri.parse('$baseUrl/api/v1/sdk/ads/click');
    final res = await _http.post(
      uri,
      headers: _headers,
      body: jsonEncode({
        'slot_id': ad.slotId,
        'campaign_id': ad.campaignId,
        'event_token': ad.eventToken,
      }),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) return null;
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['redirect_url']?.toString();
  }

  Future<SponsorHubRewardReceipt> claimRewardReceipt(
    SponsorHubAd ad, {
    String? userIdentifier,
    String? customData,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/sdk/ads/reward');
    final res = await _http.post(
      uri,
      headers: _headers,
      body: jsonEncode({
        'slot_id': ad.slotId,
        'campaign_id': ad.campaignId,
        'event_token': ad.eventToken,
        if (userIdentifier != null && userIdentifier.isNotEmpty)
          'user_identifier': userIdentifier,
        if (customData != null && customData.isNotEmpty)
          'custom_data': customData,
      }),
    );

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SponsorHubAdException(
        (body['message'] ?? 'Reward verification failed').toString(),
        statusCode: res.statusCode,
      );
    }

    return SponsorHubRewardReceipt.fromJson(body);
  }
}
