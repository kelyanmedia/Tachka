/// Blocks duplicate auth API calls when a button is tapped multiple times
/// before the next [State.setState] rebuild disables the button.
final class AuthSubmitGuard {
  bool _inFlight = false;

  bool get inFlight => _inFlight;

  /// Returns `true` when the action may proceed; `false` if already locked.
  bool tryLock() {
    if (_inFlight) return false;
    _inFlight = true;
    return true;
  }

  void unlock() {
    _inFlight = false;
  }
}
