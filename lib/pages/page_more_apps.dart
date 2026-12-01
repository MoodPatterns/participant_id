import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../enums/nav_drawer_enum.dart';
import '../utils/const/app_data.dart';
import '../widgets/card_more_apps.dart';
import '../widgets/nav_drawer.dart';
import '../widgets/page_body.dart';

class PageMoreApps extends StatelessWidget {
  const PageMoreApps({super.key});

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();
    final mq = MediaQuery.of(context);
    final layoutProperties = AppData.layoutProperties(mq.size.width);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: const Text('more_apps').tr(),
        ),
        drawer: const NavDrawer(
          selected: NavDrawerEnum.moreApps,
        ),
        body: Padding(
          padding: EdgeInsets.all(layoutProperties.edgeInsets),
          child: PageBody(
            constraints: BoxConstraints(maxWidth: layoutProperties.maxWidth),
            controller: scrollController,
            child: SingleChildScrollView(
              controller: scrollController,
              child: CardMoreApps(
                edgeInsets: layoutProperties.edgeInsets,
                textScalingFactor: layoutProperties.textScalingFactor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef MoreAppsPage = PageMoreApps;
