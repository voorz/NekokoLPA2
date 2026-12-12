import 'package:convert/convert.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'pcsc/dart_pcsc.dart';
import 'ccid.dart';
import 'ccid_platform_interface.dart';

/// An implementation of [CcidPlatform] that uses dart_pcsc.
class PcscCcid extends CcidPlatform {
  final context = Context(Scope.user);
  final readerCardMap = <String, Card>{};
  var _initialized = false;

  _init() async {
    if (!_initialized) {
      _initialized = true;
      await context.establish();
    }
  }

  // Enumerate on a fresh PC/SC context every time. Windows caches the
  // reader list per established context, so reusing the long-lived
  // connection context keeps returning the readers seen at first use:
  // swapping in a multi-interface reader (one CCID interface per slot)
  // still listed a single reader until the app restarted.
  Future<T> _withFreshContext<T>(
    Future<T> Function(Context context) body,
  ) async {
    final fresh = Context(Scope.user);
    await fresh.establish();
    try {
      return await body(fresh);
    } finally {
      await fresh.release();
    }
  }

  @override
  Future<List<String>> listReaders() {
    return _withFreshContext((fresh) => fresh.listReaders());
  }

  @override
  Future<Map<String, String>> listReaderATRs() {
    return _withFreshContext((fresh) => fresh.listReadersWithAtr());
  }

  @override
  Future<CcidCard> connect(String reader) async {
    final card = await context.connect(reader, ShareMode.shared, Protocol.any);
    readerCardMap[reader] = card;
    return CcidCard(reader, card.atr);
  }

  @override
  Future<String> powerCycle(String reader) async {
    final card = await context.connect(reader, ShareMode.shared, Protocol.any);
    readerCardMap[reader] = card;
    return card.atr;
  }

  @override
  Future<String?> transceive(String reader, String capdu) async {
    final card = readerCardMap[reader];
    if (card == null) {
      throw Exception('Card not connected');
    }
    final apdu = Uint8List.fromList(hex.decode(capdu));
    final rapdu = await card.transmit(apdu);
    return hex.encode(rapdu);
  }

  @override
  Future<void> disconnect(String reader) async {
    final card = readerCardMap.remove(reader);
    if (card != null) {
      await card.disconnect(Disposition.resetCard);
    }
    return Future.value();
  }
}
