import 'package:material_ui/material_ui.dart';

import '../models/late_request_model.dart';
import '../services/hostel_safe_store.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/request_card.dart';
import '../widgets/responsive_scaffold.dart';
import 'late_request_screen.dart';

/// Mobile-first dashboard for students to submit late requests and confirm
/// their safe arrival using bottom navigation tabs.
class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  int _selectedTab = 0;

  void _openLateRequestForm() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LateRequestScreen(),
      ),
    );
  }

  void _confirmArrival(String requestId) {
    HostelSafeScope.of(context).markAsSafe(requestId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Marked as safe! Your warden has been notified.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = HostelSafeScope.of(context);
    final student = store.currentUser!;
    final myRequests = store.requestsForStudent(student.id);
    final pending = myRequests.where((r) => r.isPending).toList();
    final completed = myRequests.where((r) => r.isSafe).toList();

    return ResponsiveScaffold(
      title: 'HostelSafe',
      actions: [
        IconButton(
          tooltip: 'Logout',
          onPressed: store.logout,
          icon: const Icon(Icons.logout, color: AppTheme.white),
        ),
      ],
      floatingActionButton: _selectedTab == 0
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppTheme.navyPrimary,
              foregroundColor: AppTheme.white,
              onPressed: _openLateRequestForm,
              icon: const Icon(Icons.add),
              label: const Text('Late Request'),
            ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.white,
        indicatorColor: AppTheme.navySoft,
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppTheme.navyPrimary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pending.isNotEmpty,
              label: Text('${pending.length}'),
              child: const Icon(Icons.schedule_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pending.isNotEmpty,
              label: Text('${pending.length}'),
              child: const Icon(Icons.schedule, color: AppTheme.navyPrimary),
            ),
            label: 'Pending (${pending.length})',
          ),
          NavigationDestination(
            icon: const Icon(Icons.check_circle_outline),
            selectedIcon: const Icon(
              Icons.check_circle,
              color: AppTheme.navyPrimary,
            ),
            label: 'Completed (${completed.length})',
          ),
        ],
      ),
      body: switch (_selectedTab) {
        0 => _buildHomeTab(student.name, student.hostelBlock,
            student.roomNumber, pending, completed),
        1 => _buildRequestListTab(
            requests: pending,
            emptyMessage: 'No pending late return requests right now.',
          ),
        _ => _buildRequestListTab(
            requests: completed,
            emptyMessage: 'No completed safe arrivals yet.',
          ),
      },
    );
  }

  Widget _buildHomeTab(
    String name,
    String block,
    String room,
    List<LateRequest> pending,
    List<LateRequest> completed,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        _StudentProfileBanner(
          name: name,
          block: block,
          room: room,
          hasPendingRequest: pending.isNotEmpty,
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: 'New Late Return Request',
          icon: Icons.add_circle_outline,
          onPressed: _openLateRequestForm,
        ),
        const SizedBox(height: 14),
        if (pending.isNotEmpty) ...[
          _ActivePendingBanner(
            request: pending.first,
            onConfirmSafe: () => _confirmArrival(pending.first.id),
          ),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Notices',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() => _selectedTab = pending.isNotEmpty ? 1 : 2);
              },
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (pending.isEmpty && completed.isEmpty)
          const _EmptyStateCard(
            message: 'Tap "New Late Return Request" when returning late.',
          )
        else
          ...(pending.isNotEmpty ? pending : completed).take(2).map(
                (request) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RequestCard(
                    request: request,
                    showStudentDetails: false,
                    onConfirmSafe: request.isPending
                        ? () => _confirmArrival(request.id)
                        : null,
                  ),
                ),
              ),
      ],
    );
  }

  Widget _buildRequestListTab({
    required List<LateRequest> requests,
    required String emptyMessage,
  }) {
    if (requests.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 88),
        children: [_EmptyStateCard(message: emptyMessage)],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: requests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final request = requests[index];
        return RequestCard(
          request: request,
          showStudentDetails: false,
          onConfirmSafe:
              request.isPending ? () => _confirmArrival(request.id) : null,
        );
      },
    );
  }
}

class _StudentProfileBanner extends StatelessWidget {
  const _StudentProfileBanner({
    required this.name,
    required this.block,
    required this.room,
    required this.hasPendingRequest,
  });

  final String name;
  final String block;
  final String room;
  final bool hasPendingRequest;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.navyPrimary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.white.withValues(alpha: 0.16),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'S',
              style: const TextStyle(
                color: AppTheme.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $name',
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$block • Room $room',
                  style: const TextStyle(
                    color: Color(0xFFD6E2F5),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: hasPendingRequest ? AppTheme.pendingBg : AppTheme.safeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              hasPendingRequest ? 'Out Late' : 'In Hostel',
              style: TextStyle(
                color:
                    hasPendingRequest ? AppTheme.pendingText : AppTheme.safeText,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivePendingBanner extends StatelessWidget {
  const _ActivePendingBanner({
    required this.request,
    required this.onConfirmSafe,
  });

  final LateRequest request;
  final VoidCallback onConfirmSafe;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.navySoft,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.notifications_active_outlined,
                  color: AppTheme.navyPrimary,
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Active Late Return Notice',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navyPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Expected arrival: ${request.expectedArrivalTime}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              request.reason,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: "I'm Safe — Reached Hostel",
              icon: Icons.verified_user,
              backgroundColor: AppTheme.safeText,
              onPressed: onConfirmSafe,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Column(
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 38,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
