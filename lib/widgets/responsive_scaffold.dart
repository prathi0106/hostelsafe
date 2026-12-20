import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Mobile-app-first frame that fills mobile screens edge-to-edge and presents
/// a sleek centered phone-app shell on wide desktop web browsers.
class MobileAppShell extends StatelessWidget {
  const MobileAppShell({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 540;
        if (!isWide) {
          return child;
        }

        return Container(
          color: const Color(0xFFE6ECF7),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Container(
            width: 430,
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight - 32,
            ),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppTheme.navyPrimary.withValues(alpha: 0.14),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.navyPrimary.withValues(alpha: 0.14),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        );
      },
    );
  }
}

/// Mobile-friendly scaffold with a navy AppBar, optional bottom navigation bar,
/// and responsive phone-app shell on desktop web browsers.
class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.showBackButton = false,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return MobileAppShell(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: showBackButton,
          titleSpacing: showBackButton ? 0 : 16,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: AppTheme.white,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: actions,
        ),
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
        body: SafeArea(child: body),
      ),
    );
  }
}
