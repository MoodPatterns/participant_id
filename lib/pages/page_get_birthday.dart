import 'package:date_picker_plus/date_picker_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:participant_id/pages/page_get_older_siblings.dart';
import 'package:participant_id/utils/models/personal_information.dart';
import 'package:participant_id/widgets/bottom_button.dart';

import '../utils/const/app_data.dart';
import '../utils/helper_functions/navigation_utils.dart';
import '../widgets/page_body.dart';

class PageGetBirthday extends StatefulWidget {
  final PersonalInformation pi;

  const PageGetBirthday({super.key, required this.pi});

  @override
  State<PageGetBirthday> createState() => _PageGetBirthdayState();
}

class _PageGetBirthdayState extends State<PageGetBirthday> {
  late PersonalInformation pi;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    pi = widget.pi;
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
            const Text('question_x_of_y').tr(namedArgs: {'x': '3', 'y': '6'}),
      ),
      bottomNavigationBar: BottomButton(
        onPressed: () {
          Navigator.of(context).push(
            NavigationUtils.noTransitionRoute(PageGetOlderSiblings(pi: pi)),
          );
        },
        text: 'next'.tr().toUpperCase(),
        isActive: pi.birthDay != null,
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'birthday_question',
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ).tr(),
                  SizedBox(height: layoutProperties.edgeInsets),
                  Card(
                    color: theme.colorScheme.tertiary,
                    child: Padding(
                      padding: EdgeInsets.all(layoutProperties.edgeInsets),
                      child: Text(
                        'birthday_explanation',
                        style: theme.textTheme.labelMedium!
                            .copyWith(color: theme.colorScheme.onTertiary),
                        textAlign: TextAlign.center,
                      ).tr(),
                    ),
                  ),
                  SizedBox(height: layoutProperties.edgeInsets * 2),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: DatePicker(
                        selectedDate: pi.birthDay ?? DateTime(2000, 1, 1),
                        initialPickerType: PickerType.years,
                        minDate: DateTime(1900, 1, 1),
                        maxDate: DateTime.now()
                            .subtract(const Duration(days: 365 * 6)),
                        onDateSelected: (value) {
                          setState(() {
                            pi.birthDay = value;
                          });
                        },
                      theme: DatePickerPlusTheme(
                        headerTheme: HeaderTheme(
                          leadingDateTextStyle: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        daysPickerTheme: DaysPickerTheme(
                          daysOfTheWeekTheme: DaysOfTheWeekTheme(
                            textStyle: (theme.textTheme.labelLarge ?? const TextStyle()).copyWith(
                              color: theme.brightness == Brightness.dark ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          enabledCellsTextStyle: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                            color: theme.brightness == Brightness.dark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.normal,
                          ),
                          disabledCellsTextStyle: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                            color: theme.brightness == Brightness.dark ? Colors.white54 : Colors.black26,
                            fontWeight: FontWeight.normal,
                          ),
                          selectedCellTextStyle: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        monthsPickerTheme: MonthsPickerTheme(
                          enabledCellsTextStyle: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                            color: theme.brightness == Brightness.dark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.normal,
                          ),
                          disabledCellsTextStyle: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                            color: theme.brightness == Brightness.dark ? Colors.white54 : Colors.black26,
                            fontWeight: FontWeight.normal,
                          ),
                          selectedCellTextStyle: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        yearsPickerTheme: YearsPickerTheme(
                          enabledCellsTextStyle: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                            color: theme.brightness == Brightness.dark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.normal,
                          ),
                          disabledCellsTextStyle: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                            color: theme.brightness == Brightness.dark ? Colors.white54 : Colors.black26,
                            fontWeight: FontWeight.normal,
                          ),
                          selectedCellTextStyle: (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ),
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
}
