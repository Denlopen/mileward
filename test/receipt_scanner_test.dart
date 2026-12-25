import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mileward/features/fuel/receipt_scanner.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('mileward/text');
  late List<bool> asked;

  /// The phone reads [plain] first, then [evened].
  void phone({required String plain, required String evened}) {
    asked = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      final even = (call.arguments as Map)['evenShadows'] as bool;
      asked.add(even);
      return [
        {
          'text': even ? evened : plain,
          'left': 0.0,
          'top': 0.0,
          'bottom': 10.0,
        },
      ];
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  Future<String> read() =>
      readReceipt('r.jpg', enough: (text) => text.contains('TOTAL'));

  test('a complete first reading is used as it is', () async {
    phone(plain: 'TOTAL 1', evened: 'TOTAL 2');
    expect(await read(), 'TOTAL 1');
    expect(asked, [false]);
  });

  test('an incomplete one is read again the other way', () async {
    phone(plain: 'DATE', evened: 'TOTAL 2');
    expect(await read(), 'TOTAL 2');
    expect(asked, [false, true]);
  });

  test('the first reading stands when the second is no better', () async {
    phone(plain: 'DATE', evened: 'nothing');
    expect(await read(), 'DATE');
  });
}
