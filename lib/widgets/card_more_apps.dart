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
  final double textScalingFactor;
  final double edgeInsets;

  const CardMoreApps({
    super.key,
    this.textScalingFactor = 1.0,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final platform = defaultTargetPlatform;
    final isIOS = platform == TargetPlatform.iOS;
    final isAndroid = platform == TargetPlatform.android;

    final visibleApps =
        _apps.where((app) => !(isIOS && app.isAndroidOnly)).toList();

    if (visibleApps.isEmpty) return const SizedBox.shrink();

    final List<Widget> children = [];
    for (int i = 0; i < visibleApps.length; i++) {
      final app = visibleApps[i];

      Widget? trailingWidget;
      VoidCallback? primaryTapAction;

      if (isIOS) {
        final url = app.iosUrl;
        if (url != null) {
          primaryTapAction = () => _launchStore(url);
          trailingWidget = IconButton(
            icon: Icon(
              Icons.open_in_new,
              color: theme.colorScheme.primary,
            ),
            onPressed: primaryTapAction,
            tooltip: 'open_in_store'.tr(),
          );
        }
      } else if (isAndroid) {
        final url = app.androidUrl;
        if (url != null) {
          primaryTapAction = () => _launchStore(url);
          trailingWidget = IconButton(
            icon: Icon(
              Icons.open_in_new,
              color: theme.colorScheme.primary,
            ),
            onPressed: primaryTapAction,
            tooltip: 'open_in_store'.tr(),
          );
        }
      } else {
        // Web / Desktop platform: show both store links if available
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
          primaryTapAction ??= () => _launchStore(app.androidUrl!);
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
          primaryTapAction ??= () => _launchStore(app.iosUrl!);
        }
        if (buttons.isNotEmpty) {
          trailingWidget = Row(
            mainAxisSize: MainAxisSize.min,
            children: buttons,
          );
        }
      }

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
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: SizedBox(
              width: 44,
              height: 44,
              child: app.iconPath != null
                  ? Image.asset(
                      app.iconPath!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: theme.colorScheme.primaryContainer,
                          child: Icon(
                            app.fallbackIcon,
                            color: theme.colorScheme.onPrimaryContainer,
                            size: 26,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: theme.colorScheme.primaryContainer,
                      child: Icon(
                        app.fallbackIcon,
                        color: theme.colorScheme.onPrimaryContainer,
                        size: 26,
                      ),
                    ),
            ),
          ),
          title: Text(
            app.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textScaler: TextScaler.linear(textScalingFactor),
          ),
          subtitle: Text(
            app.promoKey,
            style: theme.textTheme.bodySmall,
            textScaler: TextScaler.linear(textScalingFactor),
          ).tr(),
          trailing: trailingWidget,
          onTap: primaryTapAction,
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
              textScaler: TextScaler.linear(textScalingFactor),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ).tr(),
            SizedBox(height: edgeInsets),
            Text(
              'more_apps_description',
              textScaler: TextScaler.linear(textScalingFactor),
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
}
