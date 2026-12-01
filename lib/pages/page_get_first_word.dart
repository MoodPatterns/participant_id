import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:participant_id/pages/page_get_mother_maiden_name.dart';
import 'package:participant_id/utils/models/personal_information.dart';
import 'package:participant_id/widgets/bottom_button.dart';

import '../utils/const/app_data.dart';
import '../utils/helper_functions/navigation_utils.dart';
import '../widgets/page_body.dart';

class PageGetFirstWord extends StatefulWidget {
  final PersonalInformation pi;

  const PageGetFirstWord({super.key, required this.pi});

  @override
  State<PageGetFirstWord> createState() => _PageGetFirstWordState();
}

class _PageGetFirstWordState extends State<PageGetFirstWord> {
  late PersonalInformation pi;
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    pi = widget.pi;
    _textController = TextEditingController(text: pi.firstWord ?? '');
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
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
            const Text('question_x_of_y').tr(namedArgs: {'x': '1', 'y': '6'}),
      ),
      bottomNavigationBar: BottomButton(
        onPressed: () {
          Navigator.of(context).push(
            NavigationUtils.noTransitionRoute(PageGetMotherMaidenName(pi: pi)),
          );
        },
        text: 'next'.tr().toUpperCase(),
        isActive: !(pi.firstWord == null || pi.firstWord == ''),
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
                    'first_word_question',
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ).tr(),
                  SizedBox(height: layoutProperties.edgeInsets),
                  Card(
                    color: theme.colorScheme.tertiary,
                    child: Padding(
                      padding: EdgeInsets.all(layoutProperties.edgeInsets),
                      child: Text(
                        'first_word_explanation',
                        style: theme.textTheme.labelMedium!
                            .copyWith(color: theme.colorScheme.onTertiary),
                        textAlign: TextAlign.center,
                      ).tr(),
                    ),
                  ),
                  SizedBox(height: layoutProperties.edgeInsets * 2),
                  TextFormField(
                    controller: _textController,
                    autofocus: true,
                    decoration: InputDecoration(
                      icon: const Icon(Icons.record_voice_over),
                      hintText: 'first_word_hint'.tr(),
                      labelText: 'first_word_label'.tr(),
                    ),
                    onChanged: (String value) {
                      setState(() {
                        pi.firstWord = value;
                      });
                    },
                    onFieldSubmitted: (String s) {
                      if (!(pi.firstWord == null || pi.firstWord == '')) {
                        Navigator.of(context).push(
                          NavigationUtils.noTransitionRoute(
                            PageGetMotherMaidenName(pi: pi),
                          ),
                        );
                      }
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
