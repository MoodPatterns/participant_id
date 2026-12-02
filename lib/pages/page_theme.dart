import 'package:easy_localization/easy_localization.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../enums/nav_drawer_enum.dart';
import '../utils/const/app_color.dart';
import '../utils/const/app_data.dart';
import '../utils/controllers/theme_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/page_body.dart';
import '../widgets/theme_popup_menu.dart';

class PageTheme extends StatefulWidget {
  const PageTheme({super.key});

  @override
  State<PageTheme> createState() => _PageThemeState();
}

class _PageThemeState extends State<PageTheme> {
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

    return AdaptiveScaffold(
      selected: NavDrawerEnum.theme,
      title: const Text('app_name').tr(),
      body: Padding(
        padding: EdgeInsets.all(layoutProperties.edgeInsets),
        child: PageBody(
          constraints: BoxConstraints(maxWidth: layoutProperties.maxWidth),
          controller: _scrollController,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'theme',
                  style: theme.textTheme.titleLarge,
                ).tr(),
                // A 3-way theme toggle switch that shows the scheme.
                FlexThemeModeSwitch(
                  themeMode: GetIt.I<ThemeController>().themeMode,
                  onThemeModeChanged: GetIt.I<ThemeController>().setThemeMode,
                  flexSchemeData:
                      AppColor.schemes[GetIt.I<ThemeController>().schemeIndex],
                  optionButtonBorderRadius:
                      GetIt.I<ThemeController>().useSubThemes ? 12 : 4,
                  buttonOrder: FlexThemeModeButtonOrder.lightSystemDark,
                ),
                SizedBox(height: layoutProperties.edgeInsets),
                // Theme popup menu button to select color scheme.
                ThemePopupMenu(
                  contentPadding: EdgeInsets.zero,
                  schemeIndex: GetIt.I<ThemeController>().schemeIndex,
                  onChanged: GetIt.I<ThemeController>().setSchemeIndex,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
