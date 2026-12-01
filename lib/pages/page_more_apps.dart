import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../enums/nav_drawer_enum.dart';
import '../utils/const/app_data.dart';
import '../widgets/card_more_apps.dart';
import '../widgets/nav_drawer.dart';
import '../widgets/page_body.dart';

class PageMoreApps extends StatefulWidget {
  const PageMoreApps({super.key});

  @override
  State<PageMoreApps> createState() => _PageMoreAppsState();
}

class _PageMoreAppsState extends State<PageMoreApps> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final layoutProperties = AppData.layoutProperties(mq.size.width);

    return Scaffold(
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
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(layoutProperties.edgeInsets),
          child: PageBody(
            constraints: BoxConstraints(maxWidth: layoutProperties.maxWidth),
            controller: _scrollController,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: CardMoreApps(
                edgeInsets: layoutProperties.edgeInsets,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef MoreAppsPage = PageMoreApps;
