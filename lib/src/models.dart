enum SponsorHubAdSize {
  banner320x50('320x50', 320, 50),
  mrec300x250('300x250', 300, 250),
  leaderboard728x90('728x90', 728, 90),
  responsive('responsive', double.infinity, 90);

  const SponsorHubAdSize(this.dimension, this.width, this.height);
  final String dimension;
  final double width;
  final double height;
}

class SponsorHubAd {
  const SponsorHubAd({
    required this.slotId,
    required this.format,
    required this.dimension,
    required this.eventToken,
    required this.campaignId,
    required this.title,
    required this.creativeType,
    required this.ctaLabel,
    required this.targetUrl,
    required this.pricingModel,
    this.description,
    this.creativeImageUrl,
    this.creativeVideoUrl,
  });

  final String slotId;
  final String format;
  final String dimension;
  final String eventToken;
  final int campaignId;
  final String title;
  final String? description;
  final String creativeType;
  final String? creativeImageUrl;
  final String? creativeVideoUrl;
  final String ctaLabel;
  final String targetUrl;
  final String pricingModel;

  static SponsorHubAd? fromServeJson(Map<String, dynamic> json) {
    if (json['status'] != 'success' || json['ad'] is! Map<String, dynamic>) {
      return null;
    }
    final ad = json['ad'] as Map<String, dynamic>;
    final token = (json['event_token'] ?? '').toString();
    if (token.isEmpty) return null;

    return SponsorHubAd(
      slotId: (json['slot_id'] ?? '').toString(),
      format: (json['format'] ?? 'banner').toString(),
      dimension: (json['dimension'] ?? '320x50').toString(),
      eventToken: token,
      campaignId: (ad['campaign_id'] as num).toInt(),
      title: (ad['title'] ?? '').toString(),
      description: ad['description']?.toString(),
      creativeType: (ad['creative_type'] ?? 'image').toString(),
      creativeImageUrl: ad['creative_image_url']?.toString(),
      creativeVideoUrl: ad['creative_video_url']?.toString(),
      ctaLabel: (ad['cta_label'] ?? 'Learn More').toString(),
      targetUrl: (ad['target_url'] ?? '').toString(),
      pricingModel: (ad['pricing_model'] ?? 'cpm').toString(),
    );
  }
}

class SponsorHubRewardReceipt {
  const SponsorHubRewardReceipt({
    required this.slotId,
    required this.campaignId,
    required this.rewardReceipt,
    required this.jti,
    required this.expiresAt,
  });

  final String slotId;
  final int campaignId;
  final String rewardReceipt;
  final String jti;
  final String expiresAt;

  factory SponsorHubRewardReceipt.fromJson(Map<String, dynamic> json) {
    return SponsorHubRewardReceipt(
      slotId: (json['slot_id'] ?? '').toString(),
      campaignId: (json['campaign_id'] as num).toInt(),
      rewardReceipt: (json['reward_receipt'] ?? '').toString(),
      jti: (json['jti'] ?? '').toString(),
      expiresAt: (json['expires_at'] ?? '').toString(),
    );
  }
}

class SponsorHubAdException implements Exception {
  const SponsorHubAdException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => 'SponsorHubAdException($statusCode): $message';
}
