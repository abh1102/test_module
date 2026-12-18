import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/remote/mock_visit_remote_data_source.dart';
import '../../domain/entities/visit.dart';
import '../controllers/todays_visits_controller.dart';

class TodaysVisitsScreen extends GetView<TodaysVisitsController> {
  const TodaysVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Waymark',
        style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      ),
      actions: [
        Obx(() {
          final online = controller.connectivity.isOnline.value;
          return Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: _ConnectivityPill(online: online)),
          );
        }),
      ],
    ),
    body: SafeArea(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final visits = controller.visits;
        final synced = controller.countFor(SyncStatus.synced);
        final pending =
            controller.countFor(SyncStatus.pending) +
            controller.countFor(SyncStatus.syncing);
        final failed = controller.countFor(SyncStatus.failed);
        return RefreshIndicator(
          onRefresh: controller.refreshVisits,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              Text(
                DateFormat('EEEE, MMMM d').format(DateTime.now()),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF657775),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Today’s visits',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppTheme.ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 20),
              _SummaryCard(
                total: visits.length,
                synced: synced,
                pending: pending,
                failed: failed,
              ),
              const SizedBox(height: 14),
              const _DemoModeCard(),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Visit log',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: controller.isRetrying.value
                        ? null
                        : controller.retrySync,
                    icon: controller.isRetrying.value
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync_rounded, size: 18),
                    label: const Text('Retry sync'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (visits.isEmpty)
                const _EmptyState()
              else
                ...visits.map((visit) => _VisitCard(visit: visit)),
            ],
          ),
        );
      }),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => Get.toNamed(AppRoutes.add),
      backgroundColor: AppTheme.ink,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add visit'),
    ),
  );
}

class _ConnectivityPill extends StatelessWidget {
  const _ConnectivityPill({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final color = online ? const Color(0xFF267B5A) : const Color(0xFF9A6A28);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            online ? 'Online' : 'Offline',
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.synced,
    required this.pending,
    required this.failed,
  });

  final int total;
  final int synced;
  final int pending;
  final int failed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF173B3A), Color(0xFF235E58)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR DAY AT A GLANCE',
          style: TextStyle(
            color: Color(0xFFB7D7CC),
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$total',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 42,
                height: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 9, bottom: 4),
              child: Text(
                'visits recorded',
                style: TextStyle(color: Color(0xFFD8E7E1)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            _Metric(label: 'Synced', count: synced, color: Colors.white),
            _Metric(
              label: 'Pending',
              count: pending,
              color: const Color(0xFFFFD88A),
            ),
            _Metric(
              label: 'Failed',
              count: failed,
              color: const Color(0xFFFFAAA0),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Row(
      children: [
        Text(
          '$count',
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFFD8E7E1), fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

class _DemoModeCard extends StatelessWidget {
  const _DemoModeCard();

  @override
  Widget build(BuildContext context) {
    final remote = Get.find<MockVisitRemoteDataSource>();
    return Card(
      child: Obx(
        () => SwitchListTile.adaptive(
          value: remote.shouldFail.value,
          onChanged: (enabled) => remote.shouldFail.value = enabled,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 2,
          ),
          secondary: Icon(
            remote.shouldFail.value
                ? Icons.bug_report_outlined
                : Icons.cloud_done_outlined,
            color: remote.shouldFail.value
                ? const Color(0xFFB55347)
                : AppTheme.teal,
          ),
          title: const Text(
            'Simulate API failures',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            remote.shouldFail.value
                ? 'New sync attempts will fail until switched off'
                : 'Mock server is accepting visits',
          ),
        ),
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final status = _statusDetails(visit.syncStatus);
    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 15, 14, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F1ED),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: AppTheme.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visit.shopName,
                        style: const TextStyle(
                          color: AppTheme.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        visit.outcome,
                        style: const TextStyle(color: Color(0xFF637572)),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(
                  label: status.$1,
                  color: status.$2,
                  icon: status.$3,
                ),
              ],
            ),
            if (visit.note.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                visit.note,
                style: const TextStyle(color: Color(0xFF536562), height: 1.4),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 15,
                  color: Color(0xFF82908D),
                ),
                const SizedBox(width: 5),
                Text(
                  DateFormat('h:mm a').format(visit.createdAt),
                  style: const TextStyle(
                    color: Color(0xFF82908D),
                    fontSize: 12,
                  ),
                ),
                if (visit.retryCount > 0) ...[
                  const SizedBox(width: 12),
                  Text(
                    'Retries: ${visit.retryCount}',
                    style: const TextStyle(
                      color: Color(0xFF82908D),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(22, 38, 22, 38),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Column(
      children: [
        Icon(Icons.route_outlined, size: 42, color: Color(0xFF8DA49C)),
        SizedBox(height: 12),
        Text(
          'No visits recorded yet',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppTheme.ink,
            fontSize: 16,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Your visits will appear here, ready to sync whenever you’re back online.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF72817E), height: 1.4),
        ),
      ],
    ),
  );
}

(String, Color, IconData) _statusDetails(SyncStatus status) => switch (status) {
  SyncStatus.pending => (
    'Pending',
    const Color(0xFF9A6A28),
    Icons.schedule_rounded,
  ),
  SyncStatus.syncing => (
    'Syncing',
    const Color(0xFF376CB2),
    Icons.sync_rounded,
  ),
  SyncStatus.synced => (
    'Synced',
    const Color(0xFF267B5A),
    Icons.check_circle_outline_rounded,
  ),
  SyncStatus.failed => (
    'Failed',
    const Color(0xFFB55347),
    Icons.error_outline_rounded,
  ),
};
