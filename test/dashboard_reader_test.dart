import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mileward/features/fuel/dashboard_reader.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('mileward/dashboard');

  void phone(Object? Function(MethodCall call) answer) {
    messenger.setMockMethodCallHandler(channel, (call) async => answer(call));
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  test('gives each text with its place in the photo', () async {
    late MethodCall asked;
    phone((call) {
      asked = call;
      return [
        {
          'text': '12345 km',
          'sure': 0.9,
          'left': 0.1,
          'top': 0.2,
          'right': 0.3,
          'bottom': 0.4,
        },
      ];
    });
    expect(await readDashboard('d.jpg'), [
      (
        text: '12345 km',
        sure: 0.9,
        place: const Rect.fromLTRB(0.1, 0.2, 0.3, 0.4),
      ),
    ]);
    expect(asked.method, 'read');
    expect(asked.arguments, {'path': 'd.jpg'});
  });

  test('a photo without text gives nothing', () async {
    phone((_) => <Object>[]);
    expect(await readDashboard('d.jpg'), isEmpty);
  });
}
