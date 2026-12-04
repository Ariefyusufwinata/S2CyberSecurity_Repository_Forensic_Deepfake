import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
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
    this.inferenceSource,
    this.onDownloadJson,
  });

  final ForensicSample? sample;
  final bool hasResult;
  final int inferenceMs;
  final String modelAssetPath;
  final String? inferenceSource;
  final Future<String> Function()? onDownloadJson;

  static const List<(String key, String label)> _statFeatureRows = [
    ('mean', 'mean'),
    ('variance', 'variance'),
    ('skewness', 'skewness'),
    ('kurtosis', 'kurtosis'),
    ('q25', 'q25'),
    ('q50', 'q50'),
    ('q75', 'q75'),
    ('var_mean_ratio', 'variance mean ratio'),
    ('kurt_var_ratio', 'kurtosis variance ratio'),
  ];

  String _formatInt(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final revIndex = s.length - 1 - i;
      buf.write(s[i]);
      if (revIndex > 0 && revIndex % 3 == 0) {
        buf.write('.');
      }
    }
    return buf.toString();
  }

  String _formatStatValue(double value) {
    if (value.abs() >= 100) return value.toStringAsFixed(2);
    if (value.abs() < 0.01 && value != 0) return value.toStringAsFixed(8);
    return value.toStringAsFixed(6);
  }

  @override
  Widget build(BuildContext context) {
    final activeSample = sample;
    final showData = activeSample != null && hasResult;
    final evidence = showData ? activeSample.evidence : null;
    final isFake = activeSample?.isPredictedDeepfake ?? false;
    final featureMap = activeSample?.featureScores ?? const <String, double>{};

    final verdictColor = !showData
        ? ForensicColors.textMuted
        : (isFake ? ForensicColors.deepfake : ForensicColors.authentic);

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
              const Text(
                '03',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ForensicColors.textMuted,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'BIOMETRIC EVIDENCE',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: ForensicColors.textPrimary,
                  ),
                ),
              ),
              if (showData) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: verdictColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isFake
                        ? 'LABEL 1 • MANIPULATED • ${(activeSample.deepfakeProbability * 100).toStringAsFixed(1)}%'
                        : 'LABEL 0 • ORIGINAL • ${((1.0 - activeSample.deepfakeProbability) * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: ForensicColors.canvas,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              OutlinedButton(
                onPressed: showData && onDownloadJson != null
                    ? () async {
                        final msg = await onDownloadJson!();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(msg),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: const Size(0, 28),
                ),
                child: const Text(
                  'DOWNLOAD JSON',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'DURATION',
                  value: evidence != null
                      ? '${evidence.durationSeconds.toStringAsFixed(4)} s'
                      : '--',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricCard(
                  label: 'FRAMES READ',
                  value: evidence != null
                      ? _formatInt(evidence.framesRead)
                      : '--',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricCard(
                  label: 'VALID FRAMES',
                  value: evidence != null
                      ? _formatInt(evidence.validFrames)
                      : '--',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricCard(
                  label: 'FRAME PAIRS',
                  value: evidence != null
                      ? _formatInt(evidence.framePairs)
                      : '--',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'PAIRWISE COSINE SIMILARITY',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: ForensicColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 132,
            padding: const EdgeInsets.fromLTRB(10, 10, 12, 8),
            decoration: BoxDecoration(
              color: ForensicColors.canvas,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ForensicColors.border),
            ),
            child: CustomPaint(
              painter: _CosineHistogramPainter(
                bins: evidence?.cosineHistogramBins ?? const <int>[],
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'STATISTICAL FEATURES',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: ForensicColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final row in _statFeatureRows)
                    _KeyValueRow(
                      label: row.$2,
                      value: showData && featureMap.containsKey(row.$1)
                          ? _formatStatValue(featureMap[row.$1]!)
                          : '--',
                    ),
                  const SizedBox(height: 14),
                  const Text(
                    'FRAME FILTERING',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: ForensicColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _KeyValueRow(
                    label: 'predicted label',
                    value: showData
                        ? 'Label ${activeSample.predictedLabel} (${activeSample.predictedLabelText})'
                        : '--',
                  ),
                  _KeyValueRow(
                    label: 'video fps',
                    value: evidence != null && evidence.fps > 0
                        ? evidence.fpsLabel
                        : '--',
                  ),
                  _KeyValueRow(
                    label: 'head pose',
                    value: evidence != null
                        ? _formatInt(evidence.headPoseFiltered)
                        : '--',
                  ),
                  _KeyValueRow(
                    label: 'valid',
                    value: evidence != null
                        ? _formatInt(evidence.validFrames)
                        : '--',
                  ),
                  _KeyValueRow(
                    label: 'deepfake prob',
                    value: showData
                        ? '${(activeSample.deepfakeProbability * 100).toStringAsFixed(2)}% (${activeSample.deepfakeProbability.toStringAsFixed(6)})'
                        : '--',
                  ),
                  _KeyValueRow(
                    label: 'original prob',
                    value: showData
                        ? '${((1.0 - activeSample.deepfakeProbability) * 100).toStringAsFixed(2)}% (${(1.0 - activeSample.deepfakeProbability).toStringAsFixed(6)})'
                        : '--',
                  ),
                  _KeyValueRow(
                    label: 'rule based',
                    value: showData
                        ? (activeSample.ruleBasedEstimate ?? '--')
                        : '--',
                  ),
                  _KeyValueRow(
                    label: 'rule note',
                    value: showData
                        ? (activeSample.ruleBasedReason ?? '--')
                        : '--',
                  ),
                  _KeyValueRow(
                    label: 'engine',
                    value: showData ? (inferenceSource ?? '--') : '--',
                  ),
                  _KeyValueRow(
                    label: 'latency',
                    value: showData ? '$inferenceMs ms' : '--',
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'INTERPRETASI',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: ForensicColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ForensicColors.canvas,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: showData
                            ? verdictColor.withValues(alpha: 0.45)
                            : ForensicColors.border,
                      ),
                    ),
                    child: showData
                        ? Text(
                            isFake
                                ? 'Hasil pemeriksaan biometrik pada video berdurasi ${evidence?.durationSeconds.toStringAsFixed(2) ?? '-'} detik (${evidence?.validFrames ?? 0} dari ${evidence?.framesRead ?? 0} frame valid dengan ${evidence?.framePairs ?? 0} pasangan perbandingan) menunjukkan indikasi kuat konten Manipulated (Deepfake) dengan probabilitas ${(activeSample.deepfakeProbability * 100).toStringAsFixed(1)}%. Distribusi pairwise cosine similarity memperlihatkan fluktuasi kemiripan antar-frame yang kurang stabil (rata-rata ${activeSample.features.mean.toStringAsFixed(4)}, varians ${activeSample.features.variance.toStringAsFixed(4)}, skewness ${activeSample.features.skewness.toStringAsFixed(4)}, dan kurtosis ${activeSample.features.kurtosis.toStringAsFixed(4)}). Pola ketidakseimbangan ini umumnya muncul pada video yang mengalami sintesis wajah atau manipulasi digital sehingga konsistensi visual antar-frame tidak terjaga secara alami.'
                                : 'Hasil pemeriksaan biometrik pada video berdurasi ${evidence?.durationSeconds.toStringAsFixed(2) ?? '-'} detik (${evidence?.validFrames ?? 0} dari ${evidence?.framesRead ?? 0} frame valid dengan ${evidence?.framePairs ?? 0} pasangan perbandingan) menunjukkan bahwa video ini tergolong Original (Asli) dengan tingkat keyakinan ${((1.0 - activeSample.deepfakeProbability) * 100).toStringAsFixed(1)}%. Sebaran pairwise cosine similarity antar-frame tampak terjaga dan konsisten (rata-rata ${activeSample.features.mean.toStringAsFixed(4)}, varians ${activeSample.features.variance.toStringAsFixed(4)}, skewness ${activeSample.features.skewness.toStringAsFixed(4)}, serta kurtosis ${activeSample.features.kurtosis.toStringAsFixed(4)}). Keselarasan karakteristik statistik ini mencerminkan transisi visual dan struktur wajah yang berjalan alami tanpa tanda-tanda manipulasi digital.',
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.55,
                              color: verdictColor,
                            ),
                          )
                        : const Text(
                            'Belum ada hasil interpretasi. Unggah file video .mp4 terlebih dahulu untuk memulai ekstraksi fitur biometrik, pemetaan pairwise cosine similarity, serta melihat ringkasan analisis keaslian video secara lengkap.',
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.55,
                              color: ForensicColors.textMuted,
                            ),
                          ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'JSON DUMP (XGBOOST INPUT / OUTPUT)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: ForensicColors.textPrimary,
                          ),
                        ),
                      ),
                      if (showData)
                        InkWell(
                          onTap: () async {
                            final dumpText = _buildXgboostJsonDump(
                              activeSample,
                              inferenceSource,
                              modelAssetPath,
                            );
                            await Clipboard.setData(
                              ClipboardData(text: dumpText),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('JSON dump disalin ke clipboard'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(4),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.copy_rounded,
                                  size: 13,
                                  color: ForensicColors.accent,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'COPY',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: ForensicColors.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ForensicColors.canvas,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: ForensicColors.border),
                    ),
                    child: SelectableText(
                      showData
                          ? _buildXgboostJsonDump(
                              activeSample,
                              inferenceSource,
                              modelAssetPath,
                            )
                          : '{\n  "status": "Menunggu file video .mp4"\n}',
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        fontFamily: 'monospace',
                        color: ForensicColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  String _buildXgboostJsonDump(
    ForensicSample sample,
    String? engine,
    String modelPath,
  ) {
    final p1 = sample.deepfakeProbability;
    final p0 = (1.0 - p1).clamp(0.0, 1.0);
    final payload = {
      'filename': sample.filename,
      'engine': engine ?? 'unknown',
      'model_asset': modelPath,
      'onnx_input': {
        'name': 'input',
        'shape': [1, 9],
        'dtype': 'float32',
        'values': sample.features.toMap().values.toList(),
      },
      'onnx_output': {
        'label': sample.predictedLabel,
        'predicted_class': sample.predictedLabelText,
        'probabilities': [p0, p1],
      },
      'features': sample.features.toMap(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: ForensicColors.canvas,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: ForensicColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
              color: ForensicColors.textMuted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
              color: ForensicColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: ForensicColors.border, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: ForensicColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
              color: ForensicColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CosineHistogramPainter extends CustomPainter {
  const _CosineHistogramPainter({required this.bins});

  final List<int> bins;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 42.0;
    const rightPad = 10.0;
    const topPad = 6.0;
    const bottomPad = 28.0;

    final plotWidth = math.max(10.0, size.width - leftPad - rightPad);
    final plotHeight = math.max(10.0, size.height - topPad - bottomPad);

    final maxVal = bins.isEmpty
        ? 100
        : math.max(4, bins.reduce((a, b) => a > b ? a : b));

    final gridPaint = Paint()
      ..color = ForensicColors.border
      ..strokeWidth = 0.8;

    const ySteps = 4;
    for (var i = 0; i <= ySteps; i++) {
      final y = topPad + plotHeight * (1.0 - i / ySteps);
      if (i == 0) {
        canvas.drawLine(
          Offset(leftPad, y),
          Offset(leftPad + plotWidth, y),
          Paint()
            ..color = ForensicColors.borderStrong
            ..strokeWidth = 1.0,
        );
      } else {
        _drawDashedLine(
          canvas,
          Offset(leftPad, y),
          Offset(leftPad + plotWidth, y),
          gridPaint,
        );
      }

      final tickVal = (maxVal * i / ySteps).round();
      final tp = TextPainter(
        text: TextSpan(
          text: '$tickVal',
          style: const TextStyle(
            fontSize: 11,
            fontFeatures: [FontFeature.tabularFigures()],
            color: ForensicColors.textMuted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 8, y - tp.height / 2));
    }

    // X-axis ticks
    const xLabels = ['-1.0', '-0.5', '0.0', '0.5', '1.0'];
    for (var i = 0; i < xLabels.length; i++) {
      final x = leftPad + plotWidth * (i / (xLabels.length - 1));
      final tp = TextPainter(
        text: TextSpan(
          text: xLabels[i],
          style: const TextStyle(
            fontSize: 11,
            fontFeatures: [FontFeature.tabularFigures()],
            color: ForensicColors.textMuted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final clampedX =
          (x - tp.width / 2).clamp(leftPad, leftPad + plotWidth - tp.width);
      tp.paint(canvas, Offset(clampedX, topPad + plotHeight + 4));
    }

    final xTitle = TextPainter(
      text: const TextSpan(
        text: 'Cosine similarity',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: ForensicColors.textSecondary,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    xTitle.paint(
      canvas,
      Offset(leftPad + (plotWidth - xTitle.width) / 2, size.height - 11),
    );

    if (bins.isEmpty) {
      final emptyTp = TextPainter(
        text: const TextSpan(
          text: 'Belum ada distribusi cosine similarity',
          style: TextStyle(
            fontSize: 12.5,
            color: ForensicColors.textMuted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      emptyTp.paint(
        canvas,
        Offset(
          leftPad + (plotWidth - emptyTp.width) / 2,
          topPad + (plotHeight - emptyTp.height) / 2,
        ),
      );
      return;
    }

    final barPaint = Paint()
      ..color = ForensicColors.textPrimary
      ..style = PaintingStyle.fill;

    final barWidth = plotWidth / bins.length;
    for (var i = 0; i < bins.length; i++) {
      final count = bins[i];
      if (count <= 0) continue;
      final h = (count / maxVal) * plotHeight;
      final rect = Rect.fromLTWH(
        leftPad + i * barWidth + 0.75,
        topPad + plotHeight - h,
        math.max(1.5, barWidth - 1.5),
        h,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(1.5),
          topRight: const Radius.circular(1.5),
        ),
        barPaint,
      );
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const dashWidth = 3.0;
    const dashSpace = 3.0;
    double x = p1.dx;
    while (x < p2.dx) {
      final endX = math.min(x + dashWidth, p2.dx);
      canvas.drawLine(Offset(x, p1.dy), Offset(endX, p2.dy), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _CosineHistogramPainter oldDelegate) {
    return oldDelegate.bins != bins;
  }
}
