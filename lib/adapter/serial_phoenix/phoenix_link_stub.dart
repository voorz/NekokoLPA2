import 'dart:typed_data';

/// Web stub for the Win32 Phoenix serial link.
///
/// The real implementation (phoenix_link.dart) uses dart:ffi/dart:io, which
/// do not exist on the web, so the adapter imports this stub there instead.
/// Phoenix readers are Windows-only, so every entry point reports that.
class PhoenixException implements Exception {
  final String message;
  PhoenixException(this.message);

  @override
  String toString() => 'PhoenixException: $message';
}

class PhoenixLink {
  PhoenixLink._();

  static const int defaultBaud = 19200;

  int echoErrors = 0;

  static List<String> availablePorts() => const [];

  static Future<PhoenixLink> open(
    String portName, {
    int baud = defaultBaud,
  }) async {
    throw PhoenixException('Phoenix serial readers are not supported on web');
  }

  Future<Uint8List> reset() async =>
      throw PhoenixException('Phoenix serial readers are not supported on web');

  Future<Uint8List> transceive(Uint8List apdu) async =>
      throw PhoenixException('Phoenix serial readers are not supported on web');

  Future<void> close() async {}
}
