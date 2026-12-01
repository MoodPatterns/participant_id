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
   
    return Padding(
      padding:  EdgeInsets.all(layoutProperties.edgeInsets,),
      child: Row(
        children: [
          const Spacer(),
          Tooltip(
            message: isActive ? '' : message ?? 'input_missing'.tr(),
            child: AnimatedSwitcher(
              duration: MyDurations.animationNormal,
              child: isActive ? ElevatedButton(
                key: const ValueKey(true),
                style: ElevatedButton.styleFrom(backgroundColor: theme.primaryColor, foregroundColor: theme.colorScheme.onPrimary,),
                onPressed: onPressed,
                child: Padding(
                  padding: EdgeInsets.all(layoutProperties.edgeInsets/2),
                  child: Text(
                    text,
                    textScaler: TextScaler.linear(layoutProperties.textScalingFactor),
                  ),
                ),
              ) : ElevatedButton(
                key: const ValueKey(false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.brightness == Brightness.dark ? Colors.white10 : Colors.black12,
                  foregroundColor: theme.brightness == Brightness.dark ? Colors.white38 : Colors.black38,
                ),
                onPressed: (){},
                child: Padding(
                  padding: EdgeInsets.all(layoutProperties.edgeInsets/2),
                  child: Text(
                    text,
                    textScaler: TextScaler.linear(layoutProperties.textScalingFactor),
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }


}