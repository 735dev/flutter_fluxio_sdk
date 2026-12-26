import 'package:flutter_fluxio_sdk/src/volume.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<(Object, double)> sent;
  late PeerVolumes<Object> volumes;
  var fails = false;
  setUp(() {
    sent = [];
    fails = false;
    volumes = PeerVolumes<Object>((track, volume) async {
      if (fails) throw StateError('plugin');
      sent.add((track, volume));
    });
  });

  test('sends only changes and leaves other people alone', () async {
    final ana = Object();
    final luis = Object();
    await volumes.set('ana', 1, [ana]);
    await volumes.set('ana', 0.2, [ana]);
    await volumes.set('ana', 0.2, [ana]);
    await volumes.set('luis', 1, [luis]);
    await volumes.set('ana', 1, [ana]);
    expect(sent, [(ana, 0.2), (ana, 1.0)]);
  });

  test('a track that arrives later gets the volume already asked for', () async {
    await volumes.set('ana', 0.2, []);
    final late = Object();
    await volumes.apply('ana', late);
    await volumes.apply('luis', Object());
    expect(sent, [(late, 0.2)]);
  });

  test('a failed change does not throw and is tried again', () async {
    final ana = Object();
    await volumes.set('ana', 0.2, [ana]);
    fails = true;
    await volumes.set('ana', 1, [ana]);
    fails = false;
    await volumes.set('ana', 1, [ana]);
    expect(sent, [(ana, 0.2), (ana, 1.0)]);
  });
}
