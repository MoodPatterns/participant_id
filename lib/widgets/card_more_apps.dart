import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class AppPromotion {
  final String name;
  final String promoKey;
  final String? iconPath;
  final IconData fallbackIcon;
  final String? androidPackageId;
  final String? iosAppId;
  final bool isAndroidOnly;

  const AppPromotion({
    required this.name,
    required this.promoKey,
    this.iconPath,
    required this.fallbackIcon,
    this.androidPackageId,
    this.iosAppId,
    this.isAndroidOnly = false,
  });

  String? get androidUrl =>
      androidPackageId != null && androidPackageId!.isNotEmpty
          ? 'https://play.google.com/store/apps/details?id=$androidPackageId'
          : null;

  String? get iosUrl => iosAppId != null && iosAppId!.isNotEmpty
      ? 'https://apps.apple.com/app/id$iosAppId'
      : null;

  String? getStoreUrl(TargetPlatform platform) {
    if (platform == TargetPlatform.iOS) {
      return iosUrl;
    } else {
      return androidUrl;
    }
  }
}

class CardMoreApps extends StatelessWidget {
  final double edgeInsets;

  const CardMoreApps({
    super.key,
    required this.edgeInsets,
  });

  static const List<AppPromotion> _apps = [
    AppPromotion(
      name: 'Mood Patterns',
      promoKey: 'mood_patterns_promo',
      iconPath: 'assets/images/apps/mood_patterns.png',
      fallbackIcon: Icons.auto_graph,
      androidPackageId: 'info.moodpatterns.moodpatterns',
      isAndroidOnly: true,
    ),
    AppPromotion(
      name: 'Egao',
      promoKey: 'egao_promo',
      iconPath: 'assets/images/apps/egao.png',
      fallbackIcon: Icons.sentiment_satisfied_alt,
      androidPackageId: 'info.moodpatterns.egao',
      iosAppId: '1579227369',
    ),
    AppPromotion(
      name: 'Night Hark',
      promoKey: 'night_hark_promo',
      iconPath: 'assets/images/apps/night_hark.png',
      fallbackIcon: Icons.nights_stay,
      androidPackageId: 'info.moodpatterns.night_hark',
      iosAppId: '6472816260',
    ),
    AppPromotion(
      name: 'Ekde',
      promoKey: 'ekde_promo',
      iconPath: 'assets/images/apps/ekde.png',
      fallbackIcon: Icons.access_time,
      androidPackageId: 'info.moodpatterns.ekde',
      iosAppId: '1636477439',
    ),
    AppPromotion(
      name: 'Pari',
      promoKey: 'pari_promo',
      iconPath: 'assets/images/apps/pari.png',
      fallbackIcon: Icons.balance,
      androidPackageId: 'info.moodpatterns.pari',
      iosAppId: '6837479006',
    ),
  ];

  Future<void> _launchStore(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  ({Widget? trailing, VoidCallback? primaryTap}) _buildStoreAction(
    AppPromotion app,
    ThemeData theme, {
    required bool isIOS,
    required bool isAndroid,
  }) {
    if (isIOS) {
      final url = app.iosUrl;
      if (url != null) {
        final action = () => _launchStore(url);
        return (
          primaryTap: action,
          trailing: IconButton(
            icon: Icon(
              Icons.open_in_new,
              color: theme.colorScheme.primary,
            ),
            onPressed: action,
            tooltip: 'open_in_store'.tr(),
          ),
        );
      }
      return (trailing: null, primaryTap: null);
    }

    if (isAndroid) {
      final url = app.androidUrl;
      if (url != null) {
        final action = () => _launchStore(url);
        return (
          primaryTap: action,
          trailing: IconButton(
            icon: Icon(
              Icons.open_in_new,
              color: theme.colorScheme.primary,
            ),
            onPressed: action,
            tooltip: 'open_in_store'.tr(),
          ),
        );
      }
      return (trailing: null, primaryTap: null);
    }

    // Web / Desktop platform: show both store links if available.
    VoidCallback? primaryTap;
    final List<Widget> buttons = [];
    if (app.androidUrl != null) {
      buttons.add(
        IconButton(
          icon: Icon(
            Icons.android,
            color: theme.colorScheme.primary,
          ),
          onPressed: () => _launchStore(app.androidUrl!),
          tooltip: 'Google Play',
        ),
      );
      primaryTap ??= () => _launchStore(app.androidUrl!);
    }
    if (app.iosUrl != null) {
      buttons.add(
        IconButton(
          icon: Icon(
            Icons.apple,
            color: theme.colorScheme.primary,
          ),
          onPressed: () => _launchStore(app.iosUrl!),
          tooltip: 'App Store',
        ),
      );
      primaryTap ??= () => _launchStore(app.iosUrl!);
    }
    return (
      primaryTap: primaryTap,
      trailing: buttons.isNotEmpty
          ? Row(mainAxisSize: MainAxisSize.min, children: buttons)
          : null,
    );
  }

  Widget _buildAppIcon(AppPromotion app, ThemeData theme, {double size = 44}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.0),
      child: SizedBox(
        width: size,
        height: size,
        child: app.iconPath != null
            ? Image.asset(
                app.iconPath!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: theme.colorScheme.primaryContainer,
                    child: Icon(
                      app.fallbackIcon,
                      color: theme.colorScheme.onPrimaryContainer,
                      size: size * 0.6,
                    ),
                  );
                },
              )
            : Container(
                color: theme.colorScheme.primaryContainer,
                child: Icon(
                  app.fallbackIcon,
                  color: theme.colorScheme.onPrimaryContainer,
                  size: size * 0.6,
                ),
              ),
      ),
    );
  }

  Widget _buildGridCard(
    AppPromotion app,
    ThemeData theme, {
    required bool isIOS,
    required bool isAndroid,
  }) {
    final action = _buildStoreAction(
      app,
      theme,
      isIOS: isIOS,
      isAndroid: isAndroid,
    );

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action.primaryTap,
        child: Padding(
          padding: EdgeInsets.all(edgeInsets * 1.25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildAppIcon(app, theme, size: 48),
                  SizedBox(width: edgeInsets),
                  Expanded(
                    child: Text(
                      app.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (action.trailing != null) action.trailing!,
                ],
              ),
              SizedBox(height: edgeInsets),
              Text(
                app.promoKey,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ).tr(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactCard(
    List<AppPromotion> visibleApps,
    ThemeData theme, {
    required bool isIOS,
    required bool isAndroid,
  }) {
    final List<Widget> children = [];
    for (int i = 0; i < visibleApps.length; i++) {
      final app = visibleApps[i];
      final action = _buildStoreAction(
        app,
        theme,
        isIOS: isIOS,
        isAndroid: isAndroid,
      );

      if (i > 0) {
        children.add(
          Divider(
            height: edgeInsets * 2,
            color: theme.colorScheme.outlineVariant,
          ),
        );
      }

      children.add(
        ListTile(
          isThreeLine: true,
          titleAlignment: ListTileTitleAlignment.top,
          contentPadding: EdgeInsets.zero,
          leading: _buildAppIcon(app, theme),
          title: Text(
            app.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            app.promoKey,
            style: theme.textTheme.bodySmall,
          ).tr(),
          trailing: action.trailing,
          onTap: action.primaryTap,
        ),
      );
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(edgeInsets * 1.5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'more_apps_subtitle',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ).tr(),
            SizedBox(height: edgeInsets),
            Text(
              'more_apps_description',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ).tr(),
            SizedBox(height: edgeInsets * 2),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTwoColumnGrid(
    List<AppPromotion> visibleApps,
    ThemeData theme, {
    required bool isIOS,
    required bool isAndroid,
  }) {
    final List<Widget> rows = [];
    for (int i = 0; i < visibleApps.length; i += 2) {
      if (i > 0) {
        rows.add(SizedBox(height: edgeInsets));
      }
      final first = visibleApps[i];
      final second = i + 1 < visibleApps.length ? visibleApps[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildGridCard(
                  first,
                  theme,
                  isIOS: isIOS,
                  isAndroid: isAndroid,
                ),
              ),
              SizedBox(width: edgeInsets),
              Expanded(
                child: second != null
                    ? _buildGridCard(
                        second,
                        theme,
                        isIOS: isIOS,
                        isAndroid: isAndroid,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: edgeInsets * 0.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'more_apps_subtitle',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ).tr(),
              SizedBox(height: edgeInsets * 0.75),
              Text(
                'more_apps_description',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ).tr(),
            ],
          ),
        ),
        SizedBox(height: edgeInsets * 1.5),
        ...rows,
      ],
    );
  }

  /// Content-width threshold (after subtracting any [NavigationRail] width)
  /// above which the two-column app grid is used.
  static const double _twoColumnBreakpoint = 520;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final platform = defaultTargetPlatform;
    final isIOS = platform == TargetPlatform.iOS;
    final isAndroid = platform == TargetPlatform.android;

    final visibleApps =
        _apps.where((app) => !(isIOS && app.isAndroidOnly)).toList();

    if (visibleApps.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _twoColumnBreakpoint) {
          return _buildTwoColumnGrid(
            visibleApps,
            theme,
            isIOS: isIOS,
            isAndroid: isAndroid,
          );
        }
        return _buildCompactCard(
          visibleApps,
          theme,
          isIOS: isIOS,
          isAndroid: isAndroid,
        );
      },
    );
  }
}
