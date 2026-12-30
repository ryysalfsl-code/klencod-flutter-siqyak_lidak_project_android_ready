import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'api_client.dart';
import 'local_database.dart';

class SyncService {
  bool _running = false;

  Future<int> syncPending() async {
    if (_running) return 0;
    _running = true;
    var synced = 0;
    try {
      final status = await Connectivity().checkConnectivity();
      if (status.contains(ConnectivityResult.none)) return 0;

      final queue = await LocalDatabase.instance.pending();
      for (final item in queue) {
        final id = item['id'] as int;
        try {
          final type = item['operation_type'] as String;
          final payload = jsonDecode(item['payload_json'] as String);
          if (type != 'invoice') throw Exception('نوع عملية غير مدعوم: $type');
          await ApiClient.instance.post('/api/v1/invoices', data: payload);
          await LocalDatabase.instance.markDone(id);
          synced++;
        } catch (e) {
          await LocalDatabase.instance.markFailed(id, e.toString());
          break;
        }
      }
    } finally {
      _running = false;
    }
    return synced;
  }
}
