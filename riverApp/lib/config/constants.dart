import 'dart:io';

/// Node.js API root. 10.0.2.2 is the host machine's loopback as seen from
/// the Android emulator; point this at the real server for release builds.
final apiBaseUrl =
    Platform.isAndroid ? 'http://10.0.2.2:3000' : 'http://localhost:3000';

/// ponytail: mock identity until login/auth exists.
const currentUserId = 'mis.river';
