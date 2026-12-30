import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

void main() =>
    test('protocol version is set', () => expect(protocolVersion, 1));
