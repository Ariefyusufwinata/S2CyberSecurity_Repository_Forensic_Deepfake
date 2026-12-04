import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../models/forensic_sample.dart';
import '../services/video_player_factory.dart';
import '../theme/forensic_theme.dart';

class FaceDetectionViewport extends StatefulWidget {
  const FaceDetectionViewport({
    super.key,
    required this.sample,
    required this.showOverlay,
    required this.isAnalyzing,
    required this.hasResult,
  });

  final ForensicSample sample;
  final bool showOverlay;
  final bool isAnalyzing;
  final bool hasResult;

  @override
  State<FaceDetectionViewport> createState() => _FaceDetectionViewportState();
}

class _FaceDetectionViewportState extends State<FaceDetectionViewport> {
  VideoPlayerController? _videoController;
  bool _isVideoReady = false;
  bool _disposed = false;
  String? _loadedVideoPath;

  @override
  void initState() {
    super.initState();
    unawaited(_initVideoIfNeeded());
  }

  @override
  void didUpdateWidget(covariant FaceDetectionViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sample.videoPath != widget.sample.videoPath ||
        oldWidget.sample.id != widget.sample.id) {
      unawaited(_initVideoIfNeeded());
    }
  }

  Future<void> _initVideoIfNeeded() async {
    final path = widget.sample.videoPath;
    if (path == _loadedVideoPath) return;

    await _disposeVideo();
    _loadedVideoPath = path;

    if (path == null || path.isEmpty || _disposed || !mounted) return;

    try {
      final controller = createPlatformVideoController(path);
      if (controller == null) return;
      _videoController = controller;
      await controller.initialize();
      if (_disposed || !mounted || _videoController != controller) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(true);
      await controller.play();
      if (!_disposed && mounted) {
        setState(() {
          _isVideoReady = true;
        });
      }
    } catch (_) {
      await _disposeVideo();
    }
  }

  Future<void> _disposeVideo() async {
    final old = _videoController;
    _videoController = null;
    if (!_disposed && mounted) {
      setState(() {
        _isVideoReady = false;
      });
    }
    if (old != null) {
      try {
        await old.dispose();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _disposed = true;
    final old = _videoController;
    _videoController = null;
    if (old != null) {
      unawaited(old.dispose());
    }
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Future<void> _seekBy(Duration offset) async {
    final ctrl = _videoController;
    if (ctrl == null || !_isVideoReady || _disposed) return;
    final current = ctrl.value.position;
    final total = ctrl.value.duration;
    var target = current + offset;
    if (target < Duration.zero) target = Duration.zero;
    if (target > total) target = total;
    await ctrl.seekTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final sample = widget.sample;
    final videoCtrl = _videoController;
    final hasLiveVideo = _isVideoReady && videoCtrl != null;

    final subtitle = sample.isUploaded && sample.fileSizeLabel != null
        ? 'Uploaded MP4 (${sample.fileSizeLabel})'
        : 'Video MP4 siap dianalisis';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: hasLiveVideo
              ? Container(
                  color: const Color(0xFF14110E),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: videoCtrl.value.aspectRatio > 0
                          ? videoCtrl.value.aspectRatio
                          : 16 / 9,
                      child: KeyedSubtree(
                        key: ValueKey(_loadedVideoPath),
                        child: VideoPlayer(videoCtrl),
                      ),
                    ),
                  ),
                )
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: ForensicColors.surfaceElevated,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: ForensicColors.borderStrong,
                            ),
                          ),
                          child: const Icon(
                            Icons.videocam_outlined,
                            size: 30,
                            color: ForensicColors.accent,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          sample.filename,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: ForensicColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: ForensicColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: const BoxDecoration(
            color: ForensicColors.canvas,
            border: Border(top: BorderSide(color: ForensicColors.border)),
          ),
          child: hasLiveVideo
              ? ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: videoCtrl,
                  builder: (context, videoValue, _) {
                    return _buildPlayerBar(
                      context,
                      sample: sample,
                      videoCtrl: videoCtrl,
                      videoValue: videoValue,
                    );
                  },
                )
              : _buildPlayerBar(
                  context,
                  sample: sample,
                  videoCtrl: null,
                  videoValue: null,
                ),
        ),
      ],
    );
  }

  Widget _buildPlayerBar(
    BuildContext context, {
    required ForensicSample sample,
    required VideoPlayerController? videoCtrl,
    required VideoPlayerValue? videoValue,
  }) {
    final durationMs =
        videoValue != null ? videoValue.duration.inMilliseconds : 0;
    final positionMs =
        videoValue != null ? videoValue.position.inMilliseconds : 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (videoCtrl != null && videoValue != null) ...[
              InkWell(
                onTap: () => _seekBy(const Duration(seconds: -5)),
                borderRadius: BorderRadius.circular(4),
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(
                    Icons.replay_5_rounded,
                    size: 19,
                    color: ForensicColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () {
                  if (videoValue.isPlaying) {
                    unawaited(videoCtrl.pause());
                  } else {
                    unawaited(videoCtrl.play());
                  }
                },
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    videoValue.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 21,
                    color: ForensicColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () => _seekBy(const Duration(seconds: 5)),
                borderRadius: BorderRadius.circular(4),
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(
                    Icons.forward_5_rounded,
                    size: 19,
                    color: ForensicColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                sample.filename,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ForensicColors.textPrimary,
                ),
              ),
            ),
            if (videoValue != null && durationMs > 0) ...[
              const SizedBox(width: 8),
              Text(
                '${sample.evidence != null && sample.evidence!.fps > 0 ? '${sample.evidence!.fpsLabel} • ' : ''}${_formatDuration(videoValue.position)} / ${_formatDuration(videoValue.duration)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontFeatures: [FontFeature.tabularFigures()],
                  color: ForensicColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
        if (videoCtrl != null && videoValue != null && durationMs > 0)
          SizedBox(
            height: 20,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 5,
                ),
                overlayShape: const RoundSliderOverlayShape(
                  overlayRadius: 10,
                ),
                activeTrackColor: ForensicColors.textPrimary,
                inactiveTrackColor: ForensicColors.border,
                thumbColor: ForensicColors.textPrimary,
              ),
              child: Slider(
                min: 0,
                max: durationMs.toDouble(),
                value: positionMs.clamp(0, durationMs).toDouble(),
                onChanged: (value) {
                  unawaited(
                    videoCtrl.seekTo(
                      Duration(milliseconds: value.round()),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
