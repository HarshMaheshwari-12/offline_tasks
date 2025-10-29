import 'package:flutter/material.dart';
import '../blocs/sync/sync_state.dart';

class SyncBanner extends StatelessWidget {
  final bool isConnected;
  final SyncState? syncState;

  SyncBanner({required this.isConnected, this.syncState});

  @override
  Widget build(BuildContext context) {
    String text = isConnected ? "Online" : "Offline";
    Color color = isConnected ? Colors.green : Colors.orange;
    String extra = '';
    if (syncState is SyncInProgress) extra = ' • Syncing...';
    if (syncState is SyncSuccess)
      extra = ' • Last: ${(syncState as dynamic).at.toLocal()}';
    if (syncState is SyncFailure) extra = ' • Sync failed';

    return Container(
      width: double.infinity,
      color: color.withOpacity(0.12),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(isConnected ? Icons.wifi : Icons.wifi_off, color: color),
          const SizedBox(width: 8),
          Text('$text$extra', style: TextStyle(color: color)),
          Spacer(),
          if (!isConnected)
            ElevatedButton(onPressed: null, child: Text('Offline')),
        ],
      ),
    );
  }
}
