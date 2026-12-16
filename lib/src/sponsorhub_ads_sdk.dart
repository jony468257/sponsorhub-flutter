import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'client.dart';
import 'models.dart';

class SponsorHubAds with WidgetsBindingObserver {
  SponsorHubAds._();
  static const String version = '1.0.0';
  static final SponsorHubAds instance = SponsorHubAds._();

  SponsorHubClient? _client;
  DateTime? _backgroundedAt;
  String? _returnSlotId;
  BuildContext? _returnContext;
  Duration _returnDelay = const Duration(seconds: 20);

  static void initialize({
    required String publisherKey,
    required String baseUrl,
  }) {
    if (publisherKey.trim().isEmpty) {
      throw const SponsorHubAdException('publisherKey is required.');
    }
    if (baseUrl.trim().isEmpty) {
      throw const SponsorHubAdException('baseUrl is required.');
    }
    instance._client = SponsorHubClient(
      publisherKey: publisherKey.trim(),
      baseUrl: baseUrl.trim(),
    );
  }

  SponsorHubClient get client {
    final c = _client;
    if (c == null) {
      throw const SponsorHubAdException('Call SponsorHubAds.initialize() first.');
    }
    return c;
  }

  void enableReturnAdLifecycle({
    required BuildContext context,
    required String slotId,
    Duration minBackgroundDelay = const Duration(seconds: 20),
  }) {
    _returnContext = context;
    _returnSlotId = slotId;
    _returnDelay = minBackgroundDelay;
    WidgetsBinding.instance.addObserver(this);
  }

  void disposeReturnAdLifecycle() {
    WidgetsBinding.instance.removeObserver(this);
    _returnContext = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _backgroundedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final bg = _backgroundedAt;
      final ctx = _returnContext;
      final slot = _returnSlotId;
      if (bg != null && ctx != null && slot != null && ctx.mounted) {
        if (DateTime.now().difference(bg) >= _returnDelay) {
          _backgroundedAt = null;
          showInterstitial(ctx, slotId: slot);
        }
      }
    }
  }

  Future<SponsorHubAd?> loadAd(String slotId) => client.serveAd(slotId);

  Future<void> showInterstitial(
    BuildContext context, {
    required String slotId,
    VoidCallback? onClosed,
    void Function(String? redirectUrl)? onClicked,
  }) async {
    final ad = await client.serveAd(slotId);
    if (ad == null || !context.mounted) return;

    await client.trackImpression(ad);
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        title: Text(ad.title, style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (ad.creativeImageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(ad.creativeImageUrl!, fit: BoxFit.cover),
              ),
            if (ad.description != null) ...[
              const SizedBox(height: 10),
              Text(ad.description!, style: const TextStyle(color: Colors.white70)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              onClosed?.call();
            },
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () async {
              final url = await client.trackClick(ad);
              onClicked?.call(url ?? ad.targetUrl);
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
            },
            child: Text(ad.ctaLabel),
          ),
        ],
      ),
    );
  }

  /// Presents a rewarded video ad using video_player and returns a server-signed S2S reward receipt
  /// only after video playback completes and the impression is verified.
  /// Always verify receipt.rewardReceipt on your own backend via POST /api/v1/sdk/ads/reward/verify.
  Future<SponsorHubRewardReceipt?> showRewardedAd(
    BuildContext context, {
    required String slotId,
    String? userIdentifier,
  }) async {
    final ad = await client.serveAd(slotId);
    if (ad == null || !context.mounted) return null;

    final videoUrl = ad.creativeVideoUrl;
    if (videoUrl == null || videoUrl.isEmpty) {
      throw const SponsorHubAdException(
        'Rewarded ad does not contain a creative_video_url.',
      );
    }

    final impOk = await client.trackImpression(ad);
    if (!impOk || !context.mounted) return null;

    final completed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SponsorHubRewardedVideoDialog(
        ad: ad,
        videoUrl: videoUrl,
      ),
    );

    if (completed != true) return null;
    return client.claimRewardReceipt(ad, userIdentifier: userIdentifier);
  }
}

class _SponsorHubRewardedVideoDialog extends StatefulWidget {
  const _SponsorHubRewardedVideoDialog({
    required this.ad,
    required this.videoUrl,
  });

  final SponsorHubAd ad;
  final String videoUrl;

  @override
  State<_SponsorHubRewardedVideoDialog> createState() =>
      _SponsorHubRewardedVideoDialogState();
}

class _SponsorHubRewardedVideoDialogState
    extends State<_SponsorHubRewardedVideoDialog> {
  late final VideoPlayerController _controller;
  bool _initialized = false;
  bool _videoCompleted = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    _controller.addListener(_onProgress);
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _initialized = true);
      _controller.play();
    }).catchError((Object err) {
      if (!mounted) return;
      setState(() => _errorText = 'Video playback error: $err');
    });
  }

  void _onProgress() {
    if (!_controller.value.isInitialized || _videoCompleted) return;
    final duration = _controller.value.duration;
    final position = _controller.value.position;
    if (duration > Duration.zero && position >= duration) {
      setState(() => _videoCompleted = true);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onProgress);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF0F172A),
      title: Text(widget.ad.title, style: const TextStyle(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_errorText != null)
            Text(_errorText!, style: const TextStyle(color: Colors.redAccent))
          else if (_initialized)
            AspectRatio(
              aspectRatio: _controller.value.aspectRatio > 0
                  ? _controller.value.aspectRatio
                  : 16 / 9,
              child: VideoPlayer(_controller),
            )
          else
            const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            ),
          const SizedBox(height: 10),
          Text(
            _videoCompleted
                ? 'Video completed. You may claim your verified reward.'
                : 'Watch the full video to unlock your reward.',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: _videoCompleted
              ? () => Navigator.of(context).pop(true)
              : null,
          child: const Text('Claim Verified Reward'),
        ),
      ],
    );
  }
}
