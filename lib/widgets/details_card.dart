import 'package:auto_size_text/auto_size_text.dart';
import 'package:flip_card/flip_card.dart';
import 'package:material_ui/material_ui.dart';

class DetailsCard extends StatelessWidget {
  final double padding;
  final ThemeData theme;
  final IconData icon;
  final String header;
  final TextStyle headerStyle;
  final TextSpan explanation;
  final TextStyle explanationStyle;

  const DetailsCard({
    super.key,
    required this.padding,
    required this.theme,
    required this.icon,
    required this.header,
    required this.headerStyle,
    required this.explanation,
    required this.explanationStyle,
  });

  final MouseCursor cursor = SystemMouseCursors.click;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: theme.primaryColor,
      child: MouseRegion(
        cursor: cursor,
        child: FlipCard(
          front: Card(
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    flex: 3,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Icon(icon),
                    ),
                  ),
                  Flexible(
                    flex: 1,
                    child: AutoSizeText(
                      header,
                      style: theme.textTheme.titleLarge,
                      maxLines: 2,
                      minFontSize: 12,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
          back: Card(
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: SingleChildScrollView(
                primary: false,
                child: Text.rich(explanation),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
