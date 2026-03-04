import 'package:flutter/material.dart';
import 'package:memory/features/palace/domain/palace_session.dart';

/// A left-side drawer listing saved content sessions.
class SessionDrawer extends StatelessWidget {
  const SessionDrawer({
    super.key,
    required this.sessions,
    required this.onSessionTap,
    required this.onDeleteSession,
    required this.onSettingsTap,
  });

  final List<PalaceSession> sessions;
  final ValueChanged<PalaceSession> onSessionTap;
  final ValueChanged<String> onDeleteSession;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF060E1F),
      child: Column(
        children: <Widget>[
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF0A1628),
              border: Border(
                bottom: BorderSide(color: Color(0xFF1B3A5C)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                const Icon(Icons.castle, size: 32, color: Color(0xFF4BA3FF)),
                const SizedBox(height: 8),
                const Text(
                  'Memory Palace',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF2F6FF),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${sessions.length} session${sessions.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6A8AB0),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: sessions.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No sessions yet.\nPaste some text to create your first memory palace.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF6A8AB0),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: sessions.length,
                    itemBuilder: (BuildContext context, int index) {
                      final PalaceSession session = sessions[index];
                      return _SessionTile(
                        session: session,
                        onTap: () => onSessionTap(session),
                        onDelete: () => onDeleteSession(session.id),
                      );
                    },
                  ),
          ),
          const Divider(color: Color(0xFF1B3A5C), height: 1),
          ListTile(
            leading:
                const Icon(Icons.settings, color: Color(0xFF6A8AB0)),
            title: const Text(
              'Settings',
              style: TextStyle(color: Color(0xFFBFD8FF)),
            ),
            onTap: onSettingsTap,
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.onTap,
    required this.onDelete,
  });

  final PalaceSession session;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final IconData statusIcon = switch (session.status) {
      SessionStatus.pending => Icons.hourglass_empty,
      SessionStatus.processing => Icons.sync,
      SessionStatus.complete => Icons.check_circle,
      SessionStatus.error => Icons.error_outline,
    };

    final Color statusColor = switch (session.status) {
      SessionStatus.pending => const Color(0xFF6A8AB0),
      SessionStatus.processing => const Color(0xFF4BA3FF),
      SessionStatus.complete => const Color(0xFF4CAF50),
      SessionStatus.error => const Color(0xFFFF5252),
    };

    return ListTile(
      leading: Icon(statusIcon, color: statusColor, size: 20),
      title: Text(
        session.displayTitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Color(0xFFF2F6FF),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        _formatDate(session.createdAt),
        style: const TextStyle(
          color: Color(0xFF6A8AB0),
          fontSize: 11,
        ),
      ),
      trailing: IconButton(
        icon: const Icon(
          Icons.delete_outline,
          size: 18,
          color: Color(0xFF6A8AB0),
        ),
        onPressed: onDelete,
      ),
      onTap: onTap,
    );
  }

  String _formatDate(DateTime dt) {
    final String month = dt.month.toString().padLeft(2, '0');
    final String day = dt.day.toString().padLeft(2, '0');
    final String hour = dt.hour.toString().padLeft(2, '0');
    final String minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day $hour:$minute';
  }
}
