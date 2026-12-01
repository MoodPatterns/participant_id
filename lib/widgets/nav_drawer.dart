import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:participant_id/pages/page_start.dart';
import 'package:url_launcher/url_launcher.dart';

import '../enums/nav_drawer_enum.dart';
import '../pages/page_about.dart';
import '../pages/page_more_apps.dart';
import '../pages/page_theme.dart';
import '../utils/const/app_data.dart';
import '../utils/helper_functions/navigation_utils.dart';
import '../utils/helper_functions/string_utils.dart';

class NavDrawer extends StatelessWidget {
  final NavDrawerEnum selected;

  const NavDrawer({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    var mq = MediaQuery.of(context);

    var layoutProperties = AppData.layoutProperties(mq.size.width);

    return Drawer(
      // Add a ListView to the drawer. This ensures the user can scroll
      // through the options in the drawer if there isn't enough vertical
      // space to fit everything.
      child: ListView(
        // Keep header flush with top edge while clearing bottom system insets.
        padding: EdgeInsets.only(bottom: mq.padding.bottom),
        children: [
          SizedBox(
            height: 120.0 + mq.padding.top,
            child: DrawerHeader(
              decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(
                  color: theme.primaryColor,
                  width: 2.0,
                )),
                color: theme.highlightColor,
              ),
              child: SvgPicture.asset('assets/images/misc/icon.svg'),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: layoutProperties.edgeInsets),
            child: ListTile(
              title: const Text('home').tr(),
              leading: const Icon(Icons.home),
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                topRight: Radius.circular(50),
                bottomRight: Radius.circular(50),
              )),
              selected: selected == NavDrawerEnum.home,
              selectedTileColor: theme.focusColor,
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                if (selected != NavDrawerEnum.home) {
                  navigator.pushAndRemoveUntil(
                    NavigationUtils.fadeRoute(const PageStart()),
                    (route) => false,
                  );
                }
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: layoutProperties.edgeInsets),
            child: ListTile(
              title: const Text('theme').tr(),
              leading: const Icon(Icons.palette_outlined),
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                topRight: Radius.circular(50),
                bottomRight: Radius.circular(50),
              )),
              selected: selected == NavDrawerEnum.theme,
              selectedTileColor: theme.focusColor,
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                if (selected != NavDrawerEnum.theme) {
                  navigator.push(NavigationUtils.fadeRoute(const PageTheme()));
                }
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: layoutProperties.edgeInsets),
            child: ListTile(
              title: const Text('more_apps').tr(),
              leading: const Icon(Icons.apps),
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                topRight: Radius.circular(50),
                bottomRight: Radius.circular(50),
              )),
              selected: selected == NavDrawerEnum.moreApps,
              selectedTileColor: theme.focusColor,
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                if (selected != NavDrawerEnum.moreApps) {
                  navigator.push(NavigationUtils.fadeRoute(const PageMoreApps()));
                }
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: layoutProperties.edgeInsets),
            child: ListTile(
              title: const Text('about').tr(),
              leading: const Icon(Icons.info),
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                topRight: Radius.circular(50),
                bottomRight: Radius.circular(50),
              )),
              selected: selected == NavDrawerEnum.about,
              selectedTileColor: theme.focusColor,
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                if (selected != NavDrawerEnum.about) {
                  navigator.push(NavigationUtils.fadeRoute(const PageAbout()));
                }
              },
            ),
          ),
          ListTile(
            title: const Text('privacy_policy').tr(),
            leading: const Icon(Icons.policy),
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
              topRight: Radius.circular(50),
              bottomRight: Radius.circular(50),
            )),
            onTap: () {
              launchUrl(Uri.parse('privacy_policy_url'.tr()));
            },
          ),
          ListTile(
            title: const Text('source_code').tr(),
            leading: const Icon(Icons.code),
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
              topRight: Radius.circular(50),
              bottomRight: Radius.circular(50),
            )),
            onTap: () {
              launchUrl(Uri.parse('https://github.com/MoodPatterns/participant_id'));
            },
          ),
          Divider(
            height: layoutProperties.edgeInsets,
            thickness: 1,
          ),
          ListTile(
            title: const Text('support').tr(),
            leading: const Icon(Icons.contact_support),
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
              topRight: Radius.circular(50),
              bottomRight: Radius.circular(50),
            )),
            onTap: () {
              contactSupport();
            },
          ),
        ],
      ),
    );
  }

  Future<void> contactSupport() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    var body = "device_info".tr();

    if (kIsWeb) {
      var browserInfo = await deviceInfo.webBrowserInfo;
      body =
          "$body: ${browserInfo.platform} ${browserInfo.browserName} ${browserInfo.language}";
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      body =
          "$body: ${iosInfo.model} ${iosInfo.systemName} ${iosInfo.systemVersion}";
    } else if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      body =
          "$body: ${androidInfo.device} Android ${androidInfo.version.release}";
    }

    body = "$body v${GetIt.I<PackageInfo>().version}/b${GetIt.I<PackageInfo>().buildNumber} ";

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'contact@moodpatterns.info',
      query: StringUtils.encodeQueryParameters(<String, String>{
        'subject': 'feedback_'.tr(),
        'body': body //+'\n\n'
      }),
    );

    launchUrl(emailLaunchUri);
  }
}
