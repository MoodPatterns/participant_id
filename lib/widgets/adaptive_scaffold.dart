import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

import '../enums/nav_drawer_enum.dart';
import '../utils/const/app_data.dart';
import 'nav_drawer.dart';

/// Top-level adaptive scaffold that uses a modal [NavDrawer] on compact
/// screens (`< 600dp`), a compact [NavigationRail] on medium screens
/// (`600dp–839dp`), and an extended [NavigationRail] on expanded screens
/// (`>= 840dp`).
class AdaptiveScaffold extends StatelessWidget {
  static const double mediumBreakpoint = AppData.phoneBreakpoint;
  static const double expandedBreakpoint = 840;

  final NavDrawerEnum selected;
  final Widget title;
  final Widget body;
  final Widget? bottomNavigationBar;

  const AdaptiveScaffold({
    super.key,
    required this.selected,
    required this.title,
    required this.body,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= mediumBreakpoint;

    if (!useRail) {
      return Scaffold(
        appBar: AppBar(
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: title,
        ),
        drawer: NavDrawer(selected: selected),
        bottomNavigationBar: bottomNavigationBar,
        body: SafeArea(
          top: false,
          bottom: bottomNavigationBar == null,
          child: body,
        ),
      );
    }

    final extended = width >= expandedBreakpoint;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: title,
      ),
      body: Row(
        children: [
          MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: NavigationRail(
              extended: extended,
              scrollable: true,
              trailingAtBottom: true,
              minWidth: 80,
              minExtendedWidth: 216,
              selectedIndex: selected.index,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              onDestinationSelected: (index) => NavDrawer.navigateTo(
                context,
                selected,
                NavDrawerEnum.values[index],
              ),
              leading: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: SvgPicture.asset(
                  'assets/images/misc/icon.svg',
                  height: 36,
                ),
              ),
              destinations: [
                NavigationRailDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: _railLabel('home'.tr(), extended: extended),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.palette_outlined),
                  selectedIcon: const Icon(Icons.palette),
                  label: _railLabel('theme'.tr(), extended: extended),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.apps_outlined),
                  selectedIcon: const Icon(Icons.apps),
                  label: _railLabel('more_apps_short'.tr(), extended: extended),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.info_outline),
                  selectedIcon: const Icon(Icons.info),
                  label: _railLabel('about'.tr(), extended: extended),
                ),
              ],
              trailing: _RailUtilityActions(
                extended: extended,
                theme: theme,
              ),
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeLeft: true,
              child: Column(
                children: [
                  Expanded(
                    child: SafeArea(
                      top: false,
                      left: false,
                      bottom: bottomNavigationBar == null,
                      child: body,
                    ),
                  ),
                  if (bottomNavigationBar != null) bottomNavigationBar!,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _railLabel(String text, {required bool extended}) {
    return Text(
      text,
      maxLines: extended ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      textAlign: extended ? TextAlign.start : TextAlign.center,
    );
  }
}

class _RailUtilityActions extends StatelessWidget {
  final bool extended;
  final ThemeData theme;

  const _RailUtilityActions({
    required this.extended,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final color = theme.colorScheme.onSurfaceVariant;

    if (!extended) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 48,
              child: Divider(height: 16, thickness: 1),
            ),
            IconButton(
              icon: Icon(Icons.policy, color: color),
              tooltip: 'privacy_policy'.tr(),
              onPressed: NavDrawer.openPrivacyPolicy,
            ),
            IconButton(
              icon: Icon(Icons.code, color: color),
              tooltip: 'source_code'.tr(),
              onPressed: NavDrawer.openSourceCode,
            ),
            IconButton(
              icon: Icon(Icons.contact_support, color: color),
              tooltip: 'support'.tr(),
              onPressed: NavDrawer.contactSupport,
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: 200,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(height: 16, thickness: 1),
            _ExtendedUtilityButton(
              icon: Icons.policy,
              label: 'privacy_policy'.tr(),
              color: color,
              onPressed: NavDrawer.openPrivacyPolicy,
            ),
            _ExtendedUtilityButton(
              icon: Icons.code,
              label: 'source_code'.tr(),
              color: color,
              onPressed: NavDrawer.openSourceCode,
            ),
            _ExtendedUtilityButton(
              icon: Icons.contact_support,
              label: 'support'.tr(),
              color: color,
              onPressed: NavDrawer.contactSupport,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtendedUtilityButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _ExtendedUtilityButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      icon: Icon(icon, size: 20),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
