import 'package:material_ui/material_ui.dart';
import '../models/forensic_sample.dart';
import '../theme/forensic_theme.dart';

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
    required this.onRunDetection,
    required this.onReset,
  });

  final List<ForensicSample> samples;
  final int selectedIndex;
  final bool showOverlay;
  final bool isAnalyzing;
  final bool hasResult;
  final ValueChanged<int> onSelectSample;
  final ValueChanged<bool> onToggleOverlay;
  final VoidCallback onRunDetection;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final sample = samples[selectedIndex];
    final frameBorderColor = !hasResult
        ? ForensicColors.borderStrong
        : (sample.isDeepfake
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
                  'INPUT STREAM / BIOMETRIC VECTOR',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                    color: ForensicColors.textSecondary,
                  ),
                ),
              ),
              InkWell(
                onTap: () => onToggleOverlay(!showOverlay),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: showOverlay
                        ? ForensicColors.accentSurface
                        : ForensicColors.canvas,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: showOverlay
                          ? ForensicColors.accentBorder
                          : ForensicColors.border,
                    ),
                  ),
                  child: Text(
                    showOverlay ? 'ROI Overlay: ON' : 'ROI Overlay: OFF',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: showOverlay
                          ? ForensicColors.accent
                          : ForensicColors.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: frameBorderColor),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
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
                              child: Icon(
                                sample.sourceType.contains('Vector')
                                    ? Icons.analytics_outlined
                                    : Icons.videocam_outlined,
                                size: 30,
                                color: ForensicColors.accent,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              sample.filename,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: ForensicColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${sample.sourceType}  •  ${sample.resolution}  •  ${sample.duration}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: ForensicColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (showOverlay)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ForensicColors.accentSurface,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: ForensicColors.accentBorder),
                        ),
                        child: const Text(
                          'ROI: Facial Landmarks + Lip-Sync',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: ForensicColors.accent,
                          ),
                        ),
                      ),
                    ),
                  if (isAnalyzing)
                    Container(
                      decoration: BoxDecoration(
                        color: ForensicColors.canvas,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: ForensicColors.accent,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Running XGBoost ONNX inference...',
                              style: TextStyle(
                                fontSize: 12,
                                color: ForensicColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(samples.length, (index) {
                  final selected = index == selectedIndex;
                  return InkWell(
                    onTap: isAnalyzing ? null : () => onSelectSample(index),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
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
                      child: Text(
                        samples[index].filename,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                          color: selected
                              ? ForensicColors.textPrimary
                              : ForensicColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    onPressed: isAnalyzing ? null : onReset,
                    child: const Text('Reset'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: isAnalyzing ? null : onRunDetection,
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: const Text('Run Detection'),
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
