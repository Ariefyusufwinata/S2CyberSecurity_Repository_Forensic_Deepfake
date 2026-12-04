class BiometricFeatures9D {
  const BiometricFeatures9D({
    required this.mean,
    required this.variance,
    required this.skewness,
    required this.kurtosis,
    required this.q25,
    required this.q50,
    required this.q75,
    required this.varMeanRatio,
    required this.kurtVarRatio,
  });

  final double mean;
  final double variance;
  final double skewness;
  final double kurtosis;
  final double q25;
  final double q50;
  final double q75;
  final double varMeanRatio;
  final double kurtVarRatio;

  Map<String, double> toMap() => {
        'mean': mean,
        'variance': variance,
        'skewness': skewness,
        'kurtosis': kurtosis,
        'q25': q25,
        'q50': q50,
        'q75': q75,
        'var_mean_ratio': varMeanRatio,
        'kurt_var_ratio': kurtVarRatio,
      };
}

class BiometricEvidence {
  const BiometricEvidence({
    required this.durationSeconds,
    required this.fps,
    required this.framesRead,
    required this.validFrames,
    required this.headPoseFiltered,
    required this.framePairs,
    required this.cosineHistogramBins,
  });

  final double durationSeconds;
  final double fps;
  final int framesRead;
  final int validFrames;
  final int headPoseFiltered;
  final int framePairs;
  final List<int> cosineHistogramBins;

  String get fpsLabel {
    final rounded = fps.roundToDouble();
    if ((fps - rounded).abs() < 0.15) {
      return '${rounded.toInt()} fps';
    }
    return '${fps.toStringAsFixed(1)} fps';
  }

  Map<String, dynamic> toJson() => {
        'duration_s': durationSeconds,
        'fps': double.parse(fps.toStringAsFixed(2)),
        'frames_read': framesRead,
        'valid_frames': validFrames,
        'head_pose_filtered': headPoseFiltered,
        'frame_pairs': framePairs,
        'cosine_histogram_bins': cosineHistogramBins,
      };
}

class ForensicSample {
  const ForensicSample({
    required this.id,
    required this.filename,
    required this.actualLabel,
    required this.predictedLabel,
    required this.deepfakeProbability,
    required this.features,
    this.evidence,
    this.ruleBasedEstimate,
    this.ruleBasedReason,
    this.isUploaded = false,
    this.fileSizeLabel,
    this.videoPath,
  });

  final String id;
  final String filename;
  final int? actualLabel;
  final int predictedLabel;
  final double deepfakeProbability;
  final BiometricFeatures9D features;
  final BiometricEvidence? evidence;
  final String? ruleBasedEstimate;
  final String? ruleBasedReason;
  final bool isUploaded;
  final String? fileSizeLabel;
  final String? videoPath;

  bool get hasGroundTruth => actualLabel != null;
  bool get isActualDeepfake => actualLabel == 1;
  bool get isPredictedDeepfake => predictedLabel == 1;
  bool get isCorrectPrediction =>
      actualLabel != null && actualLabel == predictedLabel;

  String get actualLabelText {
    if (actualLabel == null) return 'Uploaded Video (.mp4)';
    return isActualDeepfake ? 'Manipulated (Deepfake)' : 'Original (Real)';
  }

  String get predictedLabelText =>
      isPredictedDeepfake ? 'Manipulated (Deepfake)' : 'Original (Real)';

  String get resultStatusText {
    if (actualLabel == null) return 'DETECTED';
    return isCorrectPrediction ? 'BENAR' : 'SALAH';
  }

  double get confidence =>
      isPredictedDeepfake ? deepfakeProbability : (1.0 - deepfakeProbability);

  Map<String, double> get featureScores => features.toMap();

  Map<String, dynamic> toJson() => {
        'filename': filename,
        'predicted_label_id': predictedLabel,
        'predicted_label': predictedLabelText,
        'deepfake_probability': deepfakeProbability,
        if (ruleBasedEstimate != null) 'rule_based_estimate': ruleBasedEstimate,
        if (ruleBasedReason != null) 'rule_based_reason': ruleBasedReason,
        'statistical_features': features.toMap(),
        if (evidence != null) 'biometric_evidence': evidence!.toJson(),
      };
}
