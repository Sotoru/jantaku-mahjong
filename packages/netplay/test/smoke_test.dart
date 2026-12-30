import 'package:jantaku_netplay/jantaku_netplay.dart';
import 'package:test/test.dart';

void main() =>
    test('protocol version is set', () => expect(protocolVersion, 1));
