/// An engine that can change how loud one person sounds here, without touching the others.
abstract interface class FluxioVolume {
  /// [volume] goes from 0 to 1. It is kept for [identity] until changed, also for tracks that arrive later.
  Future<void> setVolume(String identity, double volume);
}

/// Volume asked for each person, and the last one each track accepted. Every track starts at 1.
class PeerVolumes<T extends Object> {
  PeerVolumes(this._send);

  final Future<void> Function(T track, double volume) _send;
  final _wanted = <String, double>{};
  final _applied = Expando<double>();

  Future<void> set(String identity, double volume, Iterable<T> tracks) async {
    _wanted[identity] = volume;
    for (final track in tracks.toList()) {
      await apply(identity, track);
    }
  }

  Future<void> apply(String identity, T track) async {
    final volume = _wanted[identity] ?? 1;
    final before = _applied[track];
    if ((before ?? 1) == volume) return;
    _applied[track] = volume;
    try {
      await _send(track, volume);
    } catch (_) {
      // It keeps sounding as before. Forgetting the request lets the next call try again.
      if (_applied[track] == volume) _applied[track] = before;
    }
  }
}
