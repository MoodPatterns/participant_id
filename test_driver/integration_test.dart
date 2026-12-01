import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Host-side driver for `flutter drive`: writes every
/// `binding.takeScreenshot(name)` call to `screenshots/<name>.png`.
Future<void> main() async {
  await integrationDriver(
    onScreenshot: (
      String screenshotName,
      List<int> screenshotBytes, [
      Map<String, Object?>? args,
    ]) async {
      final File image = File('screenshots/$screenshotName.png');
      image.parent.createSync(recursive: true);
      image.writeAsBytesSync(screenshotBytes);
      return true;
    },
  );
}
