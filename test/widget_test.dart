import 'dart:io';
import 'dart:typed_data';

import 'package:deepfake/main.dart';
import 'package:deepfake/src/controllers/deepfake_controller.dart';
import 'package:deepfake/src/services/onnx_tree_ensemble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('DeepfakeForensicApp renders Biometric Evidence layout',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const DeepfakeForensicApp());
    expect(find.text('Deepfake Forensic Inspector'), findsOneWidget);
    expect(find.text('Pilih Video (.mp4) untuk Deteksi'), findsOneWidget);
    expect(find.text('BIOMETRIC EVIDENCE'), findsOneWidget);
    expect(find.text('DOWNLOAD JSON'), findsOneWidget);
    expect(find.text('PAIRWISE COSINE SIMILARITY'), findsOneWidget);
    expect(find.text('STATISTICAL FEATURES'), findsOneWidget);
    expect(find.text('FRAME FILTERING'), findsOneWidget);
    expect(find.text('INTERPRETASI'), findsOneWidget);
    expect(find.text('Skor model bukan bukti autentisitas yang pasti.'), findsNothing);
    expect(find.text('mean'), findsOneWidget);
    expect(find.text('--'), findsWidgets);
  });

  test('DeepfakeController loadAndDetectMp4 populates BiometricEvidence',
      () async {
    final controller = DeepfakeController();
    expect(controller.samples, isEmpty);
    expect(controller.currentSample, isNull);

    final bytes = Uint8List.fromList(
      List<int>.generate(256, (i) => (i * 37) % 256),
    );

    await controller.loadAndDetectMp4('real_video_test.mp4', bytes);

    expect(controller.hasResult, isTrue);
    expect(controller.isAnalyzing, isFalse);
    final sample = controller.currentSample;
    expect(sample, isNotNull);
    expect(sample!.filename, 'real_video_test.mp4');
    expect(sample.isUploaded, isTrue);
    expect(sample.featureScores.length, 9);
    expect(sample.evidence, isNotNull);
    expect(sample.evidence!.cosineHistogramBins.length, 40);
    expect(sample.evidence!.framesRead, greaterThan(0));
    expect(sample.ruleBasedEstimate, isNotNull);
    expect(sample.ruleBasedReason, isNotEmpty);

    controller.resetAnalysis();
    expect(controller.samples, isEmpty);
    expect(controller.currentSample, isNull);
    expect(controller.hasResult, isFalse);

    controller.dispose();
  });

  test('OnnxTreeEnsemble evaluates xgboost_deepfake_model.onnx trees accurately',
      () {
    final onnxBytes =
        File('assets/models/xgboost_deepfake_model.onnx').readAsBytesSync();
    final ensemble = OnnxTreeEnsemble.fromOnnxBytes(onnxBytes);
    expect(ensemble.treeCount, 100);

    final origProb = ensemble.predictProbability([
      0.760953,
      0.012106,
      -0.661940,
      0.337613,
      0.682583,
      0.785013,
      0.827840,
      0.015909,
      27.887539,
    ]);
    expect(origProb, closeTo(0.231809, 1e-5));

    final fakeProb = ensemble.predictProbability([
      0.691082,
      0.016506,
      -0.879295,
      0.450242,
      0.626748,
      0.718078,
      0.779148,
      0.023885,
      27.277179,
    ]);
    expect(fakeProb, closeTo(0.994278, 1e-5));
  });
}
