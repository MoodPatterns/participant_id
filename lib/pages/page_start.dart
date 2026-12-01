import 'package:assorted_layout_widgets/assorted_layout_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_remix/flutter_remix.dart';
import 'package:material_ui/material_ui.dart';
import 'package:participant_id/pages/page_get_first_word.dart';
import 'package:participant_id/utils/const/app_data.dart';
import 'package:participant_id/utils/models/personal_information.dart';
import 'package:participant_id/widgets/details_card.dart';
import 'package:participant_id/widgets/page_body.dart';
import 'package:url_launcher/url_launcher.dart';

import '../enums/nav_drawer_enum.dart';
import '../widgets/bottom_button.dart';
import '../widgets/nav_drawer.dart';

class PageStart extends StatefulWidget {
  const PageStart({super.key});

  @override
  State<PageStart> createState() => _PageStartState();
}

class _PageStartState extends State<PageStart> {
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
        selected: NavDrawerEnum.home,
      ),
      bottomNavigationBar: BottomButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PageGetFirstWord(pi: PersonalInformation()),
            ),
          );
        },
        text: 'create_participant_id'.tr().toUpperCase(),
        isActive: true,
        theme: theme,
        layoutProperties: layoutProperties,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: layoutProperties.edgeInsets,
          ),
          child: PageBody(
            constraints: BoxConstraints(maxWidth: layoutProperties.maxWidth),
            controller: _scrollController,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              PageGetFirstWord(pi: PersonalInformation()),
                        ),
                      );
                    },
                    child: Text(
                      'create_participant_id',
                      style: theme.textTheme.displaySmall,
                      textAlign: TextAlign.center,
                    ).tr(),
                  ),
                  SizedBox(height: layoutProperties.edgeInsets),
                  Text(
                    'short_description',
                    style: theme.textTheme.titleSmall,
                    textAlign: TextAlign.center,
                  ).tr(),
                  SizedBox(height: layoutProperties.edgeInsets),
                  Card(
                    color: theme.colorScheme.secondary,
                    child: Padding(
                      padding: EdgeInsets.all(layoutProperties.edgeInsets),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'its_',
                            style: theme.textTheme.titleLarge!.copyWith(
                              color: theme.colorScheme.onSecondary
                                          .computeLuminance() <
                                      0.5
                                  ? Colors.black
                                  : Colors.white,
                            ),
                          ).tr(),
                          SizedBox(height: layoutProperties.edgeInsets),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final spacing = layoutProperties.edgeInsets;
                              final maxWidth = constraints.maxWidth;
                              final int columns;
                              if (maxWidth >= 760) {
                                columns = 4;
                              } else if (maxWidth >= 340) {
                                columns = 2;
                              } else {
                                columns = 1;
                              }
                              final cardWidth =
                                  ((maxWidth - spacing * (columns - 1)) /
                                          columns)
                                      .clamp(120.0, 260.0);
                              final cardHeight =
                                  (cardWidth * 1.25).clamp(180.0, 280.0);

                              return WrapSuper(
                                spacing: spacing,
                                lineSpacing: spacing,
                                alignment: WrapSuperAlignment.center,
                                children: [
                                  SizedBox(
                                    width: cardWidth,
                                    height: cardHeight,
                                    child: DetailsCard(
                                      padding: layoutProperties.edgeInsets,
                                      theme: theme,
                                      icon: FlutterRemix.shield_check_line,
                                      header: 'secure'.tr(),
                                      headerStyle:
                                          theme.textTheme.headlineLarge!,
                                      explanation: TextSpan(
                                        text: 'md5_explanation'.tr(),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      explanationStyle:
                                          theme.textTheme.bodySmall!,
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    height: cardHeight,
                                    child: DetailsCard(
                                      padding: layoutProperties.edgeInsets,
                                      theme: theme,
                                      icon: Icons.privacy_tip,
                                      header: 'anonymous'.tr(),
                                      headerStyle:
                                          theme.textTheme.headlineLarge!,
                                      explanation: TextSpan(
                                        text: 'anonymous_explanation'.tr(),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      explanationStyle:
                                          theme.textTheme.bodySmall!,
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    height: cardHeight,
                                    child: DetailsCard(
                                      padding: layoutProperties.edgeInsets,
                                      theme: theme,
                                      icon: Icons.repeat,
                                      header: 'reproducible_stable'.tr(),
                                      headerStyle:
                                          theme.textTheme.headlineLarge!,
                                      explanation: TextSpan(
                                        text:
                                            'reproducible_stable_explanation'
                                                .tr(),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      explanationStyle:
                                          theme.textTheme.bodySmall!,
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    height: cardHeight,
                                    child: DetailsCard(
                                      padding: layoutProperties.edgeInsets,
                                      theme: theme,
                                      icon: FlutterRemix.open_source_line,
                                      header: 'open_source'.tr(),
                                      headerStyle:
                                          theme.textTheme.headlineLarge!,
                                      explanation: TextSpan(
                                        text: 'open_source_explanation'.tr(),
                                        style: theme.textTheme.bodySmall,
                                        children: [
                                          TextSpan(
                                            text: 'link_to_repository'.tr(),
                                            style: TextStyle(
                                              color:
                                                  theme.colorScheme.secondary,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = _launchRepo,
                                          ),
                                        ],
                                      ),
                                      explanationStyle:
                                          theme.textTheme.bodySmall!,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _launchRepo() async {
    Uri url = Uri.parse('https://github.com/MoodPatterns/participant_id');
    if (await launchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  }
}
