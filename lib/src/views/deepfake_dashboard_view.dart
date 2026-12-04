import 'package:material_ui/material_ui.dart';

import '../controllers/deepfake_controller.dart';
import '../theme/forensic_theme.dart';
import '../widgets/forensic_results_pane.dart';
import '../widgets/media_input_pane.dart';
import '../widgets/top_workstation_bar.dart';

class DeepfakeDashboardView extends StatefulWidget {
  const DeepfakeDashboardView({super.key});

  @override
  State<DeepfakeDashboardView> createState() => _DeepfakeDashboardViewState();
}

class _DeepfakeDashboardViewState extends State<DeepfakeDashboardView> {
  late final DeepfakeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DeepfakeController()..init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                decoration: BoxDecoration(
                  color: ForensicColors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ForensicColors.border),
                ),
                child: Column(
                  children: [
                    const TopWorkstationBar(),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: ListenableBuilder(
                          listenable: _controller,
                          builder: (context, _) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  flex: 11,
                                  child: MediaInputPane(
                                    samples: _controller.samples,
                                    selectedIndex:
                                        _controller.selectedSampleIndex,
                                    showOverlay:
                                        _controller.showForensicOverlay,
                                    isAnalyzing: _controller.isAnalyzing,
                                    hasResult: _controller.hasResult,
                                    onSelectSample: _controller.selectSample,
                                    onToggleOverlay: _controller.toggleOverlay,
                                    onPickMp4: _controller.pickAndDetectMp4,
                                    onRunDetection: _controller.runDetection,
                                    onReset: _controller.resetAnalysis,
                                    errorMessage: _controller.errorMessage,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  flex: 9,
                                  child: ForensicResultsPane(
                                    sample: _controller.currentSample,
                                    hasResult: _controller.hasResult,
                                    inferenceMs: _controller.inferenceMs,
                                    modelAssetPath:
                                        DeepfakeController.modelAssetPath,
                                    inferenceSource:
                                        _controller.inferenceSourceLabel,
                                    onDownloadJson: _controller.exportJsonReport,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
