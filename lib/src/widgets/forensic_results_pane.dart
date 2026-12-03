import 'package:material_ui/material_ui.dart';
import '../models/forensic_sample.dart';
import '../theme/forensic_theme.dart';

class ForensicResultsPane extends StatelessWidget {
  const ForensicResultsPane({
    super.key,
    required this.sample,
    required this.hasResult,
    required this.inferenceMs,
    required this.modelAssetPath,
  });

  final ForensicSample sample;
  final bool hasResult;
  final int inferenceMs;
  final String modelAssetPath;

  @override
  Widget build(BuildContext context) {
    final isFake = sample.isDeepfake;
    final verdictColor = !hasResult
        ? ForensicColors.textSecondary
        : (isFake ? ForensicColors.deepfake : ForensicColors.authentic);
    final verdictBg = !hasResult
        ? ForensicColors.canvas
        : (isFake
            ? ForensicColors.deepfakeSurface
            : ForensicColors.authenticSurface);
    final verdictBorder = !hasResult
        ? ForensicColors.borderStrong
        : (isFake
            ? ForensicColors.deepfakeBorder
            : ForensicColors.authenticBorder);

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
          const Text(
            'FORENSIC ANALYSIS RESULT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: ForensicColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: verdictBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: verdictBorder),
            ),
            child: Row(
              children: [
                Icon(
                  !hasResult
                      ? Icons.hourglass_empty_rounded
                      : (isFake
                          ? Icons.warning_amber_rounded
                          : Icons.verified_user_outlined),
                  color: verdictColor,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        !hasResult
                            ? 'READY TO ANALYZE'
                            : (isFake
                                ? 'DEEPFAKE DETECTED'
                                : 'AUTHENTIC MEDIA'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: verdictColor,
                        ),
                      ),
                      Text(
                        !hasResult
                            ? 'Select a sample and click Run Detection'
                            : 'Confidence: ${(sample.confidence * 100).toStringAsFixed(1)}% • Latency: ${inferenceMs}ms',
                        style: const TextStyle(
                          fontSize: 11,
                          color: ForensicColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'BIOMETRIC FEATURE SCORES',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: ForensicColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: sample.featureScores.entries.map((entry) {
                final value = hasResult ? entry.value : 0.0;
                final barColor = value >= 0.7
                    ? ForensicColors.deepfake
                    : (value >= 0.4
                        ? ForensicColors.warning
                        : ForensicColors.authentic);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: ForensicColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            hasResult
                                ? '${(value * 100).toStringAsFixed(0)}%'
                                : '--',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: ForensicColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: value,
                          minHeight: 5,
                          backgroundColor: ForensicColors.canvas,
                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 16),
          Text(
            'Model: $modelAssetPath',
            style: const TextStyle(
              fontSize: 10,
              color: ForensicColors.textMuted,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
