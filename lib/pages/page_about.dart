import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../enums/nav_drawer_enum.dart';
import '../utils/const/app_data.dart';
import '../utils/helper_functions/navigation_utils.dart';
import '../widgets/nav_drawer.dart';
import '../widgets/page_body.dart';

class PageAbout extends StatefulWidget {
  const PageAbout({super.key});

  @override
  State<PageAbout> createState() => _PageAboutState();
}

class _PageAboutState extends State<PageAbout> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final mq = MediaQuery.of(context);
    final layoutProperties = AppData.layoutProperties(mq.size.width);

    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => // Ensure Scaffold is in context
              IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text('app_name').tr(),
      ),
      drawer: const NavDrawer(
        selected: NavDrawerEnum.about,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(layoutProperties.edgeInsets),
          child: PageBody(
            constraints: BoxConstraints(maxWidth: layoutProperties.maxWidth),
            controller: _scrollController,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 120.0,
                    child: SvgPicture.asset('assets/images/misc/icon.svg'),
                  ),
                  SizedBox(height: layoutProperties.edgeInsets),
                  Text(
                    'app_name',
                    style: theme.textTheme.titleLarge,
                  ).tr(),
                  Text(
                    'version_build_',
                    style: theme.textTheme.labelMedium,
                  ).tr(namedArgs: {
                    'v': GetIt.I<PackageInfo>().version,
                    'b': GetIt.I<PackageInfo>().buildNumber,
                  }),
                  SizedBox(height: layoutProperties.edgeInsets),
                  Text(
                    '©2023 Bernhard Piskernik',
                    style: theme.textTheme.titleSmall,
                  ),
                  SizedBox(height: layoutProperties.edgeInsets * 2),
                  Text(
                    'contact',
                    style: theme.textTheme.titleMedium,
                  ).tr(),
                  SizedBox(height: layoutProperties.edgeInsets),
                  Text(
                    'Mood Patterns',
                    style: theme.textTheme.labelLarge,
                  ),
                  Text(
                    'Bernhard Piskernik',
                    style: theme.textTheme.titleSmall,
                  ),
                  SizedBox(height: layoutProperties.edgeInsets),
                  InkWell(
                    onTap: () {
                      launchUrl(Uri(
                        scheme: 'mailto',
                        path: 'contact@moodpatterns.info',
                      ));
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.email),
                          SizedBox(width: layoutProperties.edgeInsets / 2),
                          Expanded(
                            child: Text(
                              'contact@moodpatterns.info',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: layoutProperties.edgeInsets / 2),
                  InkWell(
                    onTap: () {
                      launchUrl(Uri.parse('https://www.moodpatterns.info'));
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.home),
                          SizedBox(width: layoutProperties.edgeInsets / 2),
                          Expanded(
                            child: Text(
                              'www.moodpatterns.info',
                              style: theme.textTheme.bodyMedium!.copyWith(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: layoutProperties.edgeInsets / 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_pin),
                      SizedBox(width: layoutProperties.edgeInsets / 2),
                      Expanded(
                        child: Text(
                          'Ernst-Melchior-Gasse 10\n1020 Vienna\nAUSTRIA',
                          style: theme.textTheme.bodyMedium!,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: layoutProperties.edgeInsets * 3),
                  MaterialButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        NavigationUtils.fadeRoute(
                          LicensePage(
                            applicationName: 'app_name'.tr(),
                            applicationVersion:
                                GetIt.I<PackageInfo>().version,
                          ),
                        ),
                      );
                    },
                    child: const Text('library_licenses').tr(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
