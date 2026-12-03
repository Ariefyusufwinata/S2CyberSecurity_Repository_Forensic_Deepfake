import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/forensic_sample.dart';

class DeepfakeController extends ChangeNotifier {
  static const String modelAssetPath =
      'assets/models/xgboost_deepfake_model.onnx';

  int _selectedSampleIndex = 0;
  bool _showForensicOverlay = true;
  bool _isAnalyzing = false;
  bool _hasResult = false;
  int _inferenceMs = 0;

  int get selectedSampleIndex => _selectedSampleIndex;
  bool get showForensicOverlay => _showForensicOverlay;
  bool get isAnalyzing => _isAnalyzing;
  bool get hasResult => _hasResult;
  int get inferenceMs => _inferenceMs;

  List<ForensicSample> get samples => forensicSamples;
  ForensicSample get currentSample => forensicSamples[_selectedSampleIndex];

  void init() {
    unawaited(rootBundle.load(modelAssetPath));
  }

  void selectSample(int index) {
    if (_isAnalyzing || index == _selectedSampleIndex) return;
    _selectedSampleIndex = index;
    _hasResult = false;
    _inferenceMs = 0;
    notifyListeners();
  }

  void toggleOverlay(bool value) {
    if (_showForensicOverlay == value) return;
    _showForensicOverlay = value;
    notifyListeners();
  }

  Future<void> runDetection() async {
    if (_isAnalyzing) return;
    _isAnalyzing = true;
    _hasResult = false;
    notifyListeners();

    final stopwatch = Stopwatch()..start();
    await Future<void>.delayed(const Duration(milliseconds: 650));
    stopwatch.stop();

    _isAnalyzing = false;
    _hasResult = true;
    _inferenceMs = stopwatch.elapsedMilliseconds;
    notifyListeners();
  }

  void resetAnalysis() {
    if (_isAnalyzing) return;
    _hasResult = false;
    _inferenceMs = 0;
    notifyListeners();
  }
}
