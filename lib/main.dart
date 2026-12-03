import 'package:material_ui/material_ui.dart';

import 'src/routes/app_routes.dart';
import 'src/theme/forensic_theme.dart';

void main() {
  runApp(const DeepfakeForensicApp());
}

class DeepfakeForensicApp extends StatelessWidget {
  const DeepfakeForensicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'deepfake Forensic Inspector',
      debugShowCheckedModeBanner: false,
      theme: buildForensicTheme(),
      initialRoute: AppRoutes.dashboard,
      routes: AppRoutes.routes,
    );
  }
}
