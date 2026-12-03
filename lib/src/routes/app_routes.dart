import 'package:material_ui/material_ui.dart';

import '../views/deepfake_dashboard_view.dart';

class AppRoutes {
  static const String dashboard = '/';

  static Map<String, WidgetBuilder> get routes => {
        dashboard: (context) => const DeepfakeDashboardView(),
      };
}
