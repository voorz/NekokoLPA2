import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nlpa2/adapter/ccid/ccid_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('ccid');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('multi-interface readers with the same name keep unique ids', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'listReaders') {
            return ['USB CCID #1', 'USB CCID #2', 'USB CCID #3'];
          }
          throw StateError('Unexpected native call ${call.method}');
        });

    final readers = await CcidAdapter().listReaders();

    expect(readers, hasLength(3));
    expect(readers.map((r) => r.id).toSet(), hasLength(3));
    expect(readers.map((r) => r.name), [
      'USB CCID #1',
      'USB CCID #2',
      'USB CCID #3',
    ]);
  });

  test('duplicate names from the platform still get unique ids', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'listReaders') {
            return ['USB CCID', 'USB CCID', 'USB CCID'];
          }
          throw StateError('Unexpected native call ${call.method}');
        });

    final readers = await CcidAdapter().listReaders();

    expect(readers, hasLength(3));
    expect(readers.map((r) => r.id).toSet(), hasLength(3));
  });
}
