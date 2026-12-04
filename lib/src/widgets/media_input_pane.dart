import 'package:material_ui/material_ui.dart';
import '../models/forensic_sample.dart';
import '../theme/forensic_theme.dart';
import 'face_detection_viewport.dart';

class MediaInputPane extends StatelessWidget {
  const MediaInputPane({
    super.key,
    required this.samples,
    required this.selectedIndex,
    required this.showOverlay,
    required this.isAnalyzing,
    required this.hasResult,
    required this.onSelectSample,
    required this.onToggleOverlay,
    required this.onPickMp4,
    required this.onRunDetection,
    required this.onReset,
    this.errorMessage,
  });

  final List<ForensicSample> samples;
  final int selectedIndex;
  final bool showOverlay;
  final bool isAnalyzing;
  final bool hasResult;
  final ValueChanged<int> onSelectSample;
  final ValueChanged<bool> onToggleOverlay;
  final VoidCallback onPickMp4;
  final VoidCallback onRunDetection;
  final VoidCallback onReset;
  final String? errorMessage;

  ForensicSample? get _activeSample =>
      (selectedIndex >= 0 && selectedIndex < samples.length)
          ? samples[selectedIndex]
          : null;

  @override
  Widget build(BuildContext context) {
    final sample = _activeSample;
    final frameBorderColor = sample == null || !hasResult
        ? ForensicColors.borderStrong
        : (sample.isPredictedDeepfake
            ? ForensicColors.deepfake
            : ForensicColors.authentic);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ForensicColors.surface, ForensicColors.surfaceElevated],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ForensicColors.border),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'INPUT VIDEO (.MP4)',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                    color: ForensicColors.textSecondary,
                  ),
                ),
              ),
              if (isAnalyzing) ...[
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ForensicColors.accent,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Menganalisis...',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ForensicColors.accent,
                  ),
                ),
              ] else if (sample != null) ...[
                if (hasResult) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: sample.isPredictedDeepfake
                          ? ForensicColors.deepfake
                          : ForensicColors.authentic,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Label ${sample.predictedLabel}: ${sample.predictedLabelText}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ForensicColors.canvas,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  [
                    if (sample.evidence != null && sample.evidence!.fps > 0)
                      sample.evidence!.fpsLabel,
                    if (sample.fileSizeLabel != null &&
                        sample.fileSizeLabel!.isNotEmpty)
                      sample.fileSizeLabel!,
                  ].join(' • '),
                  style: const TextStyle(
                    fontSize: 13,
                    color: ForensicColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ForensicColors.canvas,
                    ForensicColors.canvasGradientEnd,
                  ],
                ),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: frameBorderColor),
              ),
              child: sample == null
                  ? _EmptyUploadPrompt(
                      isAnalyzing: isAnalyzing,
                      onPickMp4: onPickMp4,
                    )
                  : FaceDetectionViewport(
                      sample: sample,
                      showOverlay: showOverlay,
                      isAnalyzing: isAnalyzing,
                      hasResult: hasResult,
                    ),
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 6),
            Text(
              errorMessage!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ForensicColors.deepfake,
              ),
            ),
          ],
          if (samples.length > 1) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: samples.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final item = samples[index];
                  final selected = index == selectedIndex;
                  return InkWell(
                    onTap: isAnalyzing ? null : () => onSelectSample(index),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? ForensicColors.accentSurface
                            : ForensicColors.canvas,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: selected
                              ? ForensicColors.accentBorder
                              : ForensicColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: item.isPredictedDeepfake
                                  ? ForensicColors.deepfake
                                  : ForensicColors.authentic,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'L${item.predictedLabel} • ${item.filename}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: selected
                                  ? ForensicColors.textPrimary
                                  : ForensicColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: isAnalyzing ? null : onPickMp4,
                icon: const Icon(Icons.video_file_outlined, size: 17),
                label: const Text('Pilih Video (.mp4)'),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    onPressed: isAnalyzing || sample == null ? null : onReset,
                    child: const Text('Reset'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed:
                        isAnalyzing || sample == null ? null : onRunDetection,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Deteksi Ulang'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyUploadPrompt extends StatelessWidget {
  const _EmptyUploadPrompt({
    required this.isAnalyzing,
    required this.onPickMp4,
  });

  final bool isAnalyzing;
  final VoidCallback onPickMp4;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ForensicColors.surfaceElevated,
                  shape: BoxShape.circle,
                  border: Border.all(color: ForensicColors.borderStrong),
                ),
                child: const Icon(
                  Icons.upload_file_rounded,
                  size: 32,
                  color: ForensicColors.accent,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Pilih Video (.mp4) untuk Deteksi',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: ForensicColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Video .mp4 yang dipilih akan langsung dideteksi wajah & fitur biometrik 9D',
                style: TextStyle(
                  fontSize: 13,
                  color: ForensicColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: isAnalyzing ? null : onPickMp4,
                icon: const Icon(Icons.video_file_outlined, size: 17),
                label: const Text('Unggah & Deteksi .mp4'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
