import 'package:deepfake/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DeepfakeForensicApp renders 16:9 dashboard', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const DeepfakeForensicApp());
    expect(find.text('Deepfake Forensic Inspector'), findsOneWidget);
    expect(find.text('Run Detection'), findsOneWidget);
  });
}
