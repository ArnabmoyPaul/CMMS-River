import 'package:workmanager/workmanager.dart';

import 'sync_service.dart';

/// Runs in a background isolate every ~15 minutes (Android WorkManager).
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await SyncService().syncPending();
    return true; // failed reports stay queued; next run retries
  });
}
