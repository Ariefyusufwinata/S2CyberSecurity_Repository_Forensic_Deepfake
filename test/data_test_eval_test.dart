import 'dart:io';

import 'package:deepfake/src/controllers/deepfake_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Evaluate real MP4 files in assets/data_test without pubspec asset entry',
      () async {
    final dir = Directory('assets/data_test');
    if (!dir.existsSync()) return;

    final mp4Files = dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.mp4'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    if (mp4Files.isEmpty) return;

    final controller = DeepfakeController();

    for (final file in mp4Files) {
      final filename = file.uri.pathSegments.last;
      final bytes = await file.readAsBytes();
      await controller.loadAndDetectMp4(
        filename,
        bytes,
        fileSizeBytes: bytes.length,
      );

      expect(controller.usedOnnxModel, isTrue);
      final sample = controller.currentSample;
      expect(sample, isNotNull);
      expect(sample!.isUploaded, isTrue);
      expect(sample.featureScores.length, 9);
      expect(controller.hasResult, isTrue);

      final f = sample.features;
      // ignore: avoid_print
      print(
        '${sample.filename} (${sample.fileSizeLabel}, dur=${sample.evidence!.durationSeconds.toStringAsFixed(2)}s) -> '
        'Pred: ${sample.predictedLabelText} | '
        'Prob: ${sample.deepfakeProbability.toStringAsFixed(6)} | '
        'mean=${f.mean.toStringAsFixed(6)}, var=${f.variance.toStringAsFixed(6)}, '
        'skew=${f.skewness.toStringAsFixed(6)}, kurt=${f.kurtosis.toStringAsFixed(6)}, '
        'q25=${f.q25.toStringAsFixed(6)}, q50=${f.q50.toStringAsFixed(6)}, '
        'q75=${f.q75.toStringAsFixed(6)}, var_mean=${f.varMeanRatio.toStringAsFixed(6)}, '
        'kurt_var=${f.kurtVarRatio.toStringAsFixed(6)}',
      );
    }

    expect(controller.samples.length, mp4Files.length);
    controller.dispose();
  });
}
