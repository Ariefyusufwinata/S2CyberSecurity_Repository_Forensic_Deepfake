import 'package:material_ui/material_ui.dart';
import '../theme/forensic_theme.dart';

class TopWorkstationBar extends StatelessWidget {
  const TopWorkstationBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [ForensicColors.canvas, ForensicColors.surfaceElevated],
        ),
        border: Border(bottom: BorderSide(color: ForensicColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: ForensicColors.canvas,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: ForensicColors.accentBorder),
            ),
            child: Image.asset(
              'assets/images/app_icon.png',
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Deepfake Forensic Inspector',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ForensicColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  'XGBoost ONNX • 16:9 Workstation',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: ForensicColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
