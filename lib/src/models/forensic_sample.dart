class ForensicSample {
  const ForensicSample({
    required this.id,
    required this.filename,
    required this.sourceType,
    required this.resolution,
    required this.duration,
    required this.isDeepfake,
    required this.confidence,
    required this.featureScores,
  });

  final String id;
  final String filename;
  final String sourceType;
  final String resolution;
  final String duration;
  final bool isDeepfake;
  final double confidence;
  final Map<String, double> featureScores;
}

const List<ForensicSample> forensicSamples = [
  ForensicSample(
    id: 'sample_01',
    filename: 'interview_clip_01.mp4',
    sourceType: 'Talking Head Video',
    resolution: '1920x1080 • 30 fps',
    duration: '00:14.2',
    isDeepfake: true,
    confidence: 0.942,
    featureScores: {
      'Lip-Sync Desynchronization': 0.91,
      'Facial Landmark Jitter': 0.88,
      'Frequency Domain Artifacts': 0.85,
      'Blink Rate Anomaly': 0.79,
      'Head Pose Instability': 0.64,
    },
  ),
  ForensicSample(
    id: 'sample_02',
    filename: 'news_anchor_live.mp4',
    sourceType: 'Broadcast Feed',
    resolution: '1920x1080 • 60 fps',
    duration: '00:22.8',
    isDeepfake: false,
    confidence: 0.968,
    featureScores: {
      'Blink Rate Anomaly': 0.14,
      'Head Pose Instability': 0.12,
      'Lip-Sync Desynchronization': 0.11,
      'Facial Landmark Jitter': 0.09,
      'Frequency Domain Artifacts': 0.07,
    },
  ),
  ForensicSample(
    id: 'sample_03',
    filename: 'biometric_extract_03.mp4',
    sourceType: 'Biometric Feature Vector',
    resolution: '48 Facial Landmarks',
    duration: '128 frames',
    isDeepfake: true,
    confidence: 0.875,
    featureScores: {
      'Facial Landmark Jitter': 0.84,
      'Lip-Sync Desynchronization': 0.82,
      'Frequency Domain Artifacts': 0.76,
      'Blink Rate Anomaly': 0.71,
      'Head Pose Instability': 0.59,
    },
  ),
];
