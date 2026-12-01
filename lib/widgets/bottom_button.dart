import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:participant_id/utils/const/durations.dart';
import 'package:participant_id/utils/models/layout_properties.dart';

class BottomButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final bool isActive;
  final ThemeData theme;
  final LayoutProperties layoutProperties;
  final String? message;

  const BottomButton({super.key, required this.onPressed, required this.text, required this.isActive, required this.theme, required this.layoutProperties, this.message});
  

  @override
  Widget build(BuildContext context) {
    final disabledBg = theme.brightness == Brightness.dark
        ? Colors.white10
        : Colors.black12;
    final disabledFg = theme.brightness == Brightness.dark
        ? Colors.white38
        : Colors.black38;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.all(layoutProperties.edgeInsets),
        child: Center(
          heightFactor: 1,
          child: Tooltip(
            message: isActive ? '' : message ?? 'input_missing'.tr(),
            child: AnimatedSwitcher(
              duration: MyDurations.animationNormal,
              child: ElevatedButton(
                key: ValueKey(isActive),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: theme.colorScheme.onPrimary,
                  disabledBackgroundColor: disabledBg,
                  disabledForegroundColor: disabledFg,
                ),
                onPressed: isActive ? onPressed : null,
                child: Padding(
                  padding: EdgeInsets.all(layoutProperties.edgeInsets / 2),
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}