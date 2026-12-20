import 'package:material_ui/material_ui.dart';

import '../services/hostel_safe_store.dart';
import '../theme/app_theme.dart';
import '../widgets/request_card.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/summary_stat_card.dart';

/// Mobile-first dashboard for wardens to review all pending and completed
/// late return requests via bottom navigation tabs.
class WardenDashboardScreen extends StatefulWidget {
  const WardenDashboardScreen({super.key});

  @override
  State<WardenDashboardScreen> createState() => _WardenDashboardScreenState();
}

class _WardenDashboardScreenState extends State<WardenDashboardScreen> {
  final _searchController = TextEditingController();
  int _selectedTab = 0;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = HostelSafeScope.of(context);
    final warden = store.currentUser!;
    final pending = store.pendingRequests;
    final completed = store.completedRequests;

    final baseList = switch (_selectedTab) {
      0 => pending,
      1 => completed,
      _ => store.allRequests,
    };

    final query = _searchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? baseList
        : baseList.where((r) {
            return r.studentName.toLowerCase().contains(query) ||
                r.roomNumber.toLowerCase().contains(query) ||
                r.hostelBlock.toLowerCase().contains(query) ||
                r.reason.toLowerCase().contains(query);
          }).toList();

    return ResponsiveScaffold(
      title: 'HostelSafe • Warden',
      actions: [
        IconButton(
          tooltip: 'Logout',
          onPressed: store.logout,
          icon: const Icon(Icons.logout, color: AppTheme.white),
        ),
      ],
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.white,
        indicatorColor: AppTheme.navySoft,
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: [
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
            icon: const Icon(Icons.verified_user_outlined),
            selectedIcon: const Icon(
              Icons.verified_user,
              color: AppTheme.navyPrimary,
            ),
            label: 'Completed (${completed.length})',
          ),
          NavigationDestination(
            icon: const Icon(Icons.list_alt_outlined),
            selectedIcon: const Icon(
              Icons.list_alt,
              color: AppTheme.navyPrimary,
            ),
            label: 'All (${store.allRequests.length})',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.navyPrimary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${warden.name}',
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Monitor student late returns and safe arrival check-ins.',
                  style: TextStyle(
                    color: Color(0xFFD6E2F5),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SummaryStatCard(
                  label: 'Pending',
                  count: pending.length,
                  icon: Icons.schedule,
                  accentColor: AppTheme.pendingText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SummaryStatCard(
                  label: 'Safe',
                  count: completed.length,
                  icon: Icons.verified_user_outlined,
                  accentColor: AppTheme.safeText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Search student, room, block, or reason...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 38,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _searchQuery.isNotEmpty
                          ? 'No matching requests found.'
                          : _selectedTab == 0
                              ? 'All students are safely back in the hostel.'
                              : 'No completed requests to display.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...filtered.map(
              (request) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RequestCard(
                  request: request,
                  showStudentDetails: true,
                  safeButtonLabel: 'Mark Safe',
                  onConfirmSafe: request.isPending
                      ? () {
                          store.markAsSafe(request.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${request.studentName} marked as safe.',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
