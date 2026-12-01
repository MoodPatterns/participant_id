import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:participant_id/pages/page_get_birthday.dart';
import 'package:participant_id/utils/models/personal_information.dart';
import 'package:participant_id/widgets/bottom_button.dart';

import '../utils/const/app_data.dart';
import '../utils/helper_functions/navigation_utils.dart';
import '../widgets/page_body.dart';

class PageGetMotherMaidenName extends StatefulWidget {
  final PersonalInformation pi;

  const PageGetMotherMaidenName({super.key, required this.pi});

  @override
  State<PageGetMotherMaidenName> createState() => _PageGetMotherMaidenNameState();
}

class _PageGetMotherMaidenNameState extends State<PageGetMotherMaidenName> {
  late PersonalInformation pi;

  @override
  void initState() {
    pi = widget.pi;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    final ScrollController scrollController = ScrollController();

    var mq = MediaQuery.of(context);

    var layoutProperties = AppData.layoutProperties(mq.size.width);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title:
              const Text('question_x_of_y').tr(namedArgs: {'x': '2', 'y': '6'}),
        ),
          bottomNavigationBar: BottomButton(
            onPressed: () {
              Navigator.of(context).push(
                NavigationUtils.noTransitionRoute(PageGetBirthday(pi: pi)),
              );
            },
            text: 'next'.tr().toUpperCase(),
            isActive: !(pi.motherMaidenName == null || pi.motherMaidenName == ""),
            theme: theme,
            layoutProperties: layoutProperties,
          ),
        body: Padding(
          padding: EdgeInsets.all(layoutProperties.edgeInsets),
          child: PageBody(
            constraints: BoxConstraints(maxWidth: layoutProperties.maxWidth),
            controller: scrollController,
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'mother_maiden_name_question',
                    style: theme.textTheme.titleLarge,
                    textScaler: TextScaler.linear(layoutProperties.textScalingFactor),
                    textAlign: TextAlign.center,
                  ).tr(),
                  SizedBox(height: layoutProperties.edgeInsets,),
                  Card(
                    color: theme.colorScheme.tertiary,
                    child: Padding(
                      padding: EdgeInsets.all(layoutProperties.edgeInsets),
                      child: Text(
                        'mother_maiden_name_explanation',
                        style: theme.textTheme.labelMedium!.copyWith(color: theme.colorScheme.onTertiary),
                        textScaler: TextScaler.linear(layoutProperties.textScalingFactor),
                        textAlign: TextAlign.center,
                      ).tr(),
                    ),
                  ),
                  SizedBox(height: layoutProperties.edgeInsets*2,),
                  MediaQuery(
                    data: mq.copyWith(
                      textScaler: TextScaler.linear(layoutProperties.textScalingFactor),
                    ),
                    child: TextFormField(
                      initialValue: pi.motherMaidenName,
                      autofocus: true,
                      decoration: InputDecoration(
                        icon: const Icon(Icons.comment),
                        hintText: 'mother_maiden_name_hint'.tr(),
                        labelText: 'mother_maiden_name_label'.tr(),
                      ),
                      onChanged: (String? value) {
                        setState(() {
                          pi.motherMaidenName = value;
                        });
                      },
                      onFieldSubmitted: (String? s) {
                        if (!(pi.motherMaidenName == null || pi.motherMaidenName == "")) {
                          Navigator.of(context).push(
                            NavigationUtils.noTransitionRoute(
                              PageGetBirthday(pi: pi),
                            ),
                          );
                        }
                      },
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
