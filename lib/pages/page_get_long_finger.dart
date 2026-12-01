import 'package:chips_choice/chips_choice.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:participant_id/enums/long_finger.dart';
import 'package:participant_id/utils/models/personal_information.dart';
import 'package:participant_id/widgets/bottom_button.dart';

import '../utils/const/app_data.dart';
import '../utils/helper_functions/navigation_utils.dart';
import '../widgets/custom_chip.dart';
import '../widgets/page_body.dart';
import 'page_get_dominant_hand.dart';

class PageGetLongFinger extends StatefulWidget {
  final PersonalInformation pi;

  const PageGetLongFinger({super.key, required this.pi});

  @override
  State<PageGetLongFinger> createState() => _PageGetLongFingerState();
}

class _PageGetLongFingerState extends State<PageGetLongFinger> {
  late PersonalInformation pi;
  final List<FingerSelection> options = <FingerSelection>[];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    pi = widget.pi;

    options.addAll([
      FingerSelection(
          'finger_index'.tr(), 'assets/images/misc/longest_index.svg'),
      FingerSelection(
          'finger_equal'.tr(), 'assets/images/misc/longest_equal.svg'),
      FingerSelection(
          'finger_ring'.tr(), 'assets/images/misc/longest_ring.svg'),
    ]);
  }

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
        title:
            const Text('question_x_of_y').tr(namedArgs: {'x': '5', 'y': '6'}),
      ),
      bottomNavigationBar: BottomButton(
        onPressed: () {
          Navigator.of(context).push(
            NavigationUtils.noTransitionRoute(PageGetDominantHand(pi: pi)),
          );
        },
        text: 'next'.tr().toUpperCase(),
        isActive: pi.longFinger != null,
        theme: theme,
        layoutProperties: layoutProperties,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.all(layoutProperties.edgeInsets),
          child: PageBody(
            constraints: BoxConstraints(maxWidth: layoutProperties.maxWidth),
            controller: _scrollController,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'long_finger_question',
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ).tr(),
                  SizedBox(height: layoutProperties.edgeInsets),
                  Card(
                    color: theme.colorScheme.tertiary,
                    child: Padding(
                      padding: EdgeInsets.all(layoutProperties.edgeInsets),
                      child: Text(
                        'long_finger_explanation',
                        style: theme.textTheme.labelMedium!
                            .copyWith(color: theme.colorScheme.onTertiary),
                        textAlign: TextAlign.center,
                      ).tr(args: ['finger_equal'.tr()]),
                    ),
                  ),
                  SizedBox(height: layoutProperties.edgeInsets * 2),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final chipWidth =
                          ((constraints.maxWidth - layoutProperties.edgeInsets * 12) /
                                  3)
                              .clamp(80.0, 150.0);
                      return ChipsChoice<int>.single(
                        wrapped: true,
                        alignment: WrapAlignment.center,
                        runAlignment: WrapAlignment.center,
                        wrapCrossAlignment: WrapCrossAlignment.center,
                        value: pi.longFinger?.index,
                        onChanged: (val) => setState(
                          () => pi.longFinger = LongFinger.values[val],
                        ),
                        choiceItems: C2Choice.listFrom<int, FingerSelection>(
                          source: options,
                          value: (i, v) => i,
                          label: (i, v) => v.label,
                          tooltip: (i, v) => v.assetPath, // this is super hacky
                        ),
                        choiceBuilder: (item, i) {
                          return CustomChip(
                            label: item.label,
                            width: chipWidth,
                            selected: item.selected,
                            onSelect: item.select!,
                            svgPath: item.tooltip!, // this is super hacky
                            layoutProperties: layoutProperties,
                          );
                        },
                      );
                    },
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

class FingerSelection {
  final String label;
  final String assetPath;

  FingerSelection(this.label, this.assetPath);
}
