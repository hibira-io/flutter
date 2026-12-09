import 'package:flutter_test/flutter_test.dart';
import 'package:hibira_calls/hibira_calls.dart';

void main() {
  test('names published tracks like the other SDKs', () {
    expect(callTrackName('audio', 0), 'mic');
    expect(callTrackName('video', 0), 'cam');
    expect(callTrackName('audio', 1), 'mic2');
  });
}
