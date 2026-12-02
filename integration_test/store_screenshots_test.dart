// Captures the raw store screenshots (one `flutter drive` run per locale and
// device type) using hermetic in-memory services so the run is deterministic
// and never touches real user settings or Hive files.
//
// Run via `tool/run_screenshots.sh`.
//
// Output files (written by `test_driver/integration_test.dart`):
//   screenshots/<device>_<locale>_<NN>_<name>.png
import 'dart:io' show Platform;

import 'package:easy_localization/easy_localization.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:participant_id/main.dart' show MyApp;
import 'package:participant_id/utils/controllers/theme_controller.dart';
import 'package:participant_id/utils/services/theme_service.dart';
import 'package:participant_id/widgets/bottom_button.dart';
import 'package:participant_id/widgets/custom_chip.dart';
import 'package:qr_flutter/qr_flutter.dart';

const String kTargetLocale = String.fromEnvironment(
  'TARGET_LOCALE',
  defaultValue: 'en',
);
const String kDeviceType = String.fromEnvironment('DEVICE_TYPE');
const String kThemeMode = String.fromEnvironment(
  'THEME_MODE',
  defaultValue: 'light',
);

/// Pumps real wall-clock time so route transitions and animations have
/// settled before capturing a screenshot.
Future<void> settle(WidgetTester tester, {int milliseconds = 1200}) async {
  final end = DateTime.now().add(Duration(milliseconds: milliseconds));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Taps the primary [BottomButton]'s [ElevatedButton].
Future<void> tapBottomButton(WidgetTester tester) async {
  final button = find.descendant(
    of: find.byType(BottomButton),
    matching: find.byType(ElevatedButton),
  );
  expect(button, findsOneWidget, reason: 'BottomButton action not found');
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
  await settle(tester, milliseconds: 900);
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Capture localized store screenshots', (tester) async {
    final String prefix = kDeviceType.isEmpty ? '' : '${kDeviceType}_';
    final locale = Locale(kTargetLocale);

    final String sampleFirstWord = switch (kTargetLocale) {
      'de' => 'Hund',
      'es' => 'perro',
      _ => 'dog',
    };
    final String sampleMaidenName = switch (kTargetLocale) {
      'de' => 'Musterfrau',
      'es' => 'García',
      _ => 'Doe',
    };

    Future<void> shoot(String name) async {
      await settle(tester, milliseconds: 500);
      await binding.takeScreenshot('$prefix${kTargetLocale}_$name');
      // ignore: avoid_print
      print('[$kTargetLocale] captured $prefix${kTargetLocale}_$name');
    }

    await EasyLocalization.ensureInitialized();

    final themeMode = switch (kThemeMode.toLowerCase()) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };

    // Hermetic in-memory ThemeController & PackageInfo (never touches Hive).
    await GetIt.I.reset();
    final themeService = _InMemoryThemeService(initialThemeMode: themeMode);
    await themeService.init();
    final themeController = ThemeController(themeService);
    await themeController.loadAll();
    GetIt.I.registerSingleton<ThemeController>(themeController);
    GetIt.I.registerSingleton<PackageInfo>(
      PackageInfo(
        appName: 'Participant Id',
        packageName: 'info.moodpatterns.participant_id',
        version: '1.2.0',
        buildNumber: '12',
      ),
    );

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [
          Locale('en'),
          Locale('de'),
          Locale('es'),
        ],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: locale,
        saveLocale: false,
        child: MyApp(themeController: themeController),
      ),
    );
    await settle(tester, milliseconds: 2000);

    if (Platform.isAndroid) {
      await binding.convertFlutterSurfaceToImage();
      await tester.pump();
    }

    // ---- 01 Start: Home screen with 4 feature cards ----
    await shoot('01_start');

    // ---- 03 First Word (Question 1 of 6) ----
    await tapBottomButton(tester);
    final firstWordField = find.byType(TextFormField);
    expect(firstWordField, findsOneWidget);
    await tester.enterText(firstWordField, sampleFirstWord);
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester, milliseconds: 600);
    await shoot('03_first_word');

    // ---- Question 2 of 6: Mother's maiden name ----
    await tapBottomButton(tester);
    final maidenField = find.byType(TextFormField);
    expect(maidenField, findsOneWidget);
    await tester.enterText(maidenField, sampleMaidenName);
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester, milliseconds: 500);

    // ---- 04 Birthday (Question 3 of 6) ----
    await tapBottomButton(tester);
    // Navigate two 12-year pages back from the maxDate page so a realistic
    // adult birth year (with all 12 months and days enabled) is visible.
    final yearPageView = find.byType(PageView);
    expect(yearPageView, findsOneWidget);
    await tester.drag(yearPageView, const Offset(300, 0));
    await settle(tester, milliseconds: 500);
    await tester.drag(yearPageView, const Offset(300, 0));
    await settle(tester, milliseconds: 500);

    final yearCell = find
        .descendant(
          of: find.byType(GridView),
          matching: find.byType(InkResponse),
        )
        .at(4);
    await tester.ensureVisible(yearCell);
    await tester.tap(yearCell);
    await settle(tester, milliseconds: 500);

    final monthCell = find
        .descendant(
          of: find.byType(GridView),
          matching: find.byType(InkResponse),
        )
        .at(5);
    await tester.ensureVisible(monthCell);
    await tester.tap(monthCell);
    await settle(tester, milliseconds: 500);

    final dayCell = find.descendant(
      of: find.byType(GridView),
      matching: find.text('15'),
    );
    expect(dayCell, findsOneWidget, reason: 'Day 15 not visible');
    await tester.ensureVisible(dayCell);
    await tester.tap(dayCell);
    await settle(tester, milliseconds: 600);
    await shoot('04_birthday');

    // ---- Question 4 of 6: Older siblings ----
    await tapBottomButton(tester);
    final oneSibling = find.text('1');
    expect(oneSibling, findsOneWidget);
    await tester.ensureVisible(oneSibling);
    await tester.tap(oneSibling);
    await settle(tester, milliseconds: 500);

    // ---- 05 Long Finger (Question 5 of 6) ----
    await tapBottomButton(tester);
    final ringFingerChip = find.byType(CustomChip).at(2);
    await tester.ensureVisible(ringFingerChip);
    await tester.tap(ringFingerChip);
    await settle(tester, milliseconds: 700);
    await shoot('05_long_finger');

    // ---- Question 6 of 6: Dominant hand ----
    await tapBottomButton(tester);
    final rightHandChip = find.byType(CustomChip).at(2);
    await tester.ensureVisible(rightHandChip);
    await tester.tap(rightHandChip);
    await settle(tester, milliseconds: 600);

    // ---- 02 Show ID: MD5 hash, BIP39 mnemonic & QR code ----
    await tapBottomButton(tester);
    await settle(tester, milliseconds: 1500);
    expect(
      find.byType(QrImageView),
      findsOneWidget,
      reason: 'Generated QR code should be visible on PageShowId',
    );
    await shoot('02_show_id');

    // ---- 06 Theme: Navigate via Drawer (compact) or NavigationRail (wide) ----
    await tapBottomButton(tester); // Finish -> returns to PageStart
    final menuButton = find.byIcon(Icons.menu);
    if (menuButton.evaluate().isNotEmpty) {
      await tester.tap(menuButton);
      await settle(tester, milliseconds: 600);
    }
    final themeDestination = find.byIcon(Icons.palette_outlined);
    expect(themeDestination, findsOneWidget);
    await tester.tap(themeDestination);
    await settle(tester, milliseconds: 900);
    await shoot('06_theme');

    // ignore: avoid_print
    print('[$kTargetLocale] ALL 6 SCREENSHOTS CAPTURED');
  });
}

/// Pure in-memory [ThemeService] for deterministic screenshot runs without
/// touching Hive on disk.
class _InMemoryThemeService implements ThemeService {
  _InMemoryThemeService({
    ThemeMode initialThemeMode = ThemeService.defaultThemeMode,
  }) : _themeMode = initialThemeMode;

  ThemeMode _themeMode;
  bool _useSubThemes = ThemeService.defaultUseSubThemes;
  bool _useTextTheme = ThemeService.defaultUseTextTheme;
  FlexScheme _usedScheme = ThemeService.defaultUsedScheme;
  int _schemeIndex = ThemeService.defaultSchemeIndex;
  bool _interactionEffects = ThemeService.defaultInteractionEffects;
  bool _useDefaultRadius = ThemeService.defaultUseDefaultRadius;
  double _cornerRadius = ThemeService.defaultCornerRadius;
  bool _inputDecoratorIsFilled = ThemeService.defaultInputDecoratorIsFilled;
  FlexInputBorderType _inputDecoratorBorderType =
      ThemeService.defaultInputDecoratorBorderType;
  bool _inputDecoratorUnfocusedHasBorder =
      ThemeService.defaultInputDecoratorUnfocusedHasBorder;
  FlexSurfaceMode _surfaceMode = ThemeService.defaultSurfaceMode;
  int _blendLevel = ThemeService.defaultBlendLevel;
  FlexAppBarStyle _lightAppBarStyle = ThemeService.defaultLightAppBarStyle;
  FlexAppBarStyle _darkAppBarStyle = ThemeService.defaultDarkAppBarStyle;
  double _appBarOpacity = ThemeService.defaultAppBarOpacity;
  double _appBarElevation = ThemeService.defaultAppBarElevation;
  bool _transparentStatusBar = ThemeService.defaultTransparentStatusBar;
  FlexTabBarStyle _tabBarStyle = ThemeService.defaultTabBarStyle;
  double _bottomNavigationBarOpacity =
      ThemeService.defaultBottomNavigationBarOpacity;
  double _bottomNavigationBarElevation =
      ThemeService.defaultBottomNavigationBarElevation;
  FlexSystemNavBarStyle _navBarStyle = ThemeService.defaultNavBarStyle;
  bool _useNavDivider = ThemeService.defaultUseNavDivider;
  bool _tooltipsMatchBackground = ThemeService.defaultTooltipsMatchBackground;
  bool _swapLightColors = ThemeService.defaultSwapLightColors;
  bool _swapDarkColors = ThemeService.defaultSwapDarkColors;
  bool _lightIsWhite = ThemeService.defaultLightIsWhite;
  bool _darkIsTrueBlack = ThemeService.defaultDarkIsTrueBlack;
  bool _useToDarkMethod = ThemeService.defaultUseToDarkMethod;
  int _darkMethodLevel = ThemeService.defaultDarkMethodLevel;
  bool _useFlexColorScheme = ThemeService.defaultUseFlexColorScheme;
  bool _blendLightOnColors = ThemeService.defaultBlendLightOnColors;
  bool _blendDarkOnColors = ThemeService.defaultBlendDarkOnColors;
  bool _blendLightTextTheme = ThemeService.defaultBlendLightTextTheme;
  bool _blendDarkTextTheme = ThemeService.defaultBlendDarkTextTheme;
  bool _fabUseShape = ThemeService.defaultFabUseShape;
  Color _primaryLight = ThemeService.defaultPrimaryLight;
  Color _primaryVariantLight = ThemeService.defaultPrimaryVariantLight;
  Color _secondaryLight = ThemeService.defaultSecondaryLight;
  Color _secondaryVariantLight = ThemeService.defaultSecondaryVariantLight;
  Color _primaryDark = ThemeService.defaultPrimaryDark;
  Color _primaryVariantDark = ThemeService.defaultPrimaryVariantDark;
  Color _secondaryDark = ThemeService.defaultSecondaryDark;
  Color _secondaryVariantDark = ThemeService.defaultSecondaryVariantDark;

  @override
  Future<void> init() async {}

  @override
  Future<ThemeMode> themeMode() async => _themeMode;
  @override
  Future<void> saveThemeMode(ThemeMode value) async => _themeMode = value;

  @override
  Future<bool> useSubThemes() async => _useSubThemes;
  @override
  Future<void> saveUseSubThemes(bool value) async => _useSubThemes = value;

  @override
  Future<bool> useTextTheme() async => _useTextTheme;
  @override
  Future<void> saveUseTextTheme(bool value) async => _useTextTheme = value;

  @override
  Future<FlexScheme> usedScheme() async => _usedScheme;
  @override
  Future<void> saveUsedScheme(FlexScheme value) async => _usedScheme = value;

  @override
  Future<int> schemeIndex() async => _schemeIndex;
  @override
  Future<void> saveSchemeIndex(int value) async => _schemeIndex = value;

  @override
  Future<bool> interactionEffects() async => _interactionEffects;
  @override
  Future<void> saveInteractionEffects(bool value) async =>
      _interactionEffects = value;

  @override
  Future<bool> useDefaultRadius() async => _useDefaultRadius;
  @override
  Future<void> saveUseDefaultRadius(bool value) async =>
      _useDefaultRadius = value;

  @override
  Future<double> cornerRadius() async => _cornerRadius;
  @override
  Future<void> saveCornerRadius(double value) async => _cornerRadius = value;

  @override
  Future<bool> inputDecoratorIsFilled() async => _inputDecoratorIsFilled;
  @override
  Future<void> saveInputDecoratorIsFilled(bool value) async =>
      _inputDecoratorIsFilled = value;

  @override
  Future<FlexInputBorderType> inputDecoratorBorderType() async =>
      _inputDecoratorBorderType;
  @override
  Future<void> saveInputDecoratorBorderType(FlexInputBorderType value) async =>
      _inputDecoratorBorderType = value;

  @override
  Future<bool> inputDecoratorUnfocusedHasBorder() async =>
      _inputDecoratorUnfocusedHasBorder;
  @override
  Future<void> saveInputDecoratorUnfocusedHasBorder(bool value) async =>
      _inputDecoratorUnfocusedHasBorder = value;

  @override
  Future<FlexSurfaceMode> surfaceMode() async => _surfaceMode;
  @override
  Future<void> saveSurfaceMode(FlexSurfaceMode value) async =>
      _surfaceMode = value;

  @override
  Future<int> blendLevel() async => _blendLevel;
  @override
  Future<void> saveBlendLevel(int value) async => _blendLevel = value;

  @override
  Future<FlexAppBarStyle> lightAppBarStyle() async => _lightAppBarStyle;
  @override
  Future<void> saveLightAppBarStyle(FlexAppBarStyle value) async =>
      _lightAppBarStyle = value;

  @override
  Future<FlexAppBarStyle> darkAppBarStyle() async => _darkAppBarStyle;
  @override
  Future<void> saveDarkAppBarStyle(FlexAppBarStyle value) async =>
      _darkAppBarStyle = value;

  @override
  Future<double> appBarOpacity() async => _appBarOpacity;
  @override
  Future<void> saveAppBarOpacity(double value) async => _appBarOpacity = value;

  @override
  Future<double> appBarElevation() async => _appBarElevation;
  @override
  Future<void> saveAppBarElevation(double value) async =>
      _appBarElevation = value;

  @override
  Future<bool> transparentStatusBar() async => _transparentStatusBar;
  @override
  Future<void> saveTransparentStatusBar(bool value) async =>
      _transparentStatusBar = value;

  @override
  Future<FlexTabBarStyle> tabBarStyle() async => _tabBarStyle;
  @override
  Future<void> saveTabBarStyle(FlexTabBarStyle value) async =>
      _tabBarStyle = value;

  @override
  Future<double> bottomNavigationBarOpacity() async =>
      _bottomNavigationBarOpacity;
  @override
  Future<void> saveBottomNavigationBarOpacity(double value) async =>
      _bottomNavigationBarOpacity = value;

  @override
  Future<double> bottomNavigationBarElevation() async =>
      _bottomNavigationBarElevation;
  @override
  Future<void> saveBottomNavigationBarElevation(double value) async =>
      _bottomNavigationBarElevation = value;

  @override
  Future<FlexSystemNavBarStyle> navBarStyle() async => _navBarStyle;
  @override
  Future<void> saveNavBarStyle(FlexSystemNavBarStyle value) async =>
      _navBarStyle = value;

  @override
  Future<bool> useNavDivider() async => _useNavDivider;
  @override
  Future<void> saveUseNavDivider(bool value) async => _useNavDivider = value;

  @override
  Future<bool> tooltipsMatchBackground() async => _tooltipsMatchBackground;
  @override
  Future<void> saveTooltipsMatchBackground(bool value) async =>
      _tooltipsMatchBackground = value;

  @override
  Future<bool> swapLightColors() async => _swapLightColors;
  @override
  Future<void> saveSwapLightColors(bool value) async =>
      _swapLightColors = value;

  @override
  Future<bool> swapDarkColors() async => _swapDarkColors;
  @override
  Future<void> saveSwapDarkColors(bool value) async => _swapDarkColors = value;

  @override
  Future<bool> lightIsWhite() async => _lightIsWhite;
  @override
  Future<void> saveLightIsWhite(bool value) async => _lightIsWhite = value;

  @override
  Future<bool> darkIsTrueBlack() async => _darkIsTrueBlack;
  @override
  Future<void> saveDarkIsTrueBlack(bool value) async =>
      _darkIsTrueBlack = value;

  @override
  Future<bool> useToDarkMethod() async => _useToDarkMethod;
  @override
  Future<void> saveUseToDarkMethod(bool value) async =>
      _useToDarkMethod = value;

  @override
  Future<int> darkMethodLevel() async => _darkMethodLevel;
  @override
  Future<void> saveDarkMethodLevel(int value) async => _darkMethodLevel = value;

  @override
  Future<bool> useFlexColorScheme() async => _useFlexColorScheme;
  @override
  Future<void> saveUseFlexColorScheme(bool value) async =>
      _useFlexColorScheme = value;

  @override
  Future<bool> blendLightOnColors() async => _blendLightOnColors;
  @override
  Future<void> saveBlendLightOnColors(bool value) async =>
      _blendLightOnColors = value;

  @override
  Future<bool> blendDarkOnColors() async => _blendDarkOnColors;
  @override
  Future<void> saveBlendDarkOnColors(bool value) async =>
      _blendDarkOnColors = value;

  @override
  Future<bool> blendLightTextTheme() async => _blendLightTextTheme;
  @override
  Future<void> saveBlendLightTextTheme(bool value) async =>
      _blendLightTextTheme = value;

  @override
  Future<bool> blendDarkTextTheme() async => _blendDarkTextTheme;
  @override
  Future<void> saveBlendDarkTextTheme(bool value) async =>
      _blendDarkTextTheme = value;

  @override
  Future<bool> fabUseShape() async => _fabUseShape;
  @override
  Future<void> saveFabUseShape(bool value) async => _fabUseShape = value;

  @override
  Future<Color> primaryLight() async => _primaryLight;
  @override
  Future<void> savePrimaryLight(Color value) async => _primaryLight = value;

  @override
  Future<Color> primaryVariantLight() async => _primaryVariantLight;
  @override
  Future<void> savePrimaryVariantLight(Color value) async =>
      _primaryVariantLight = value;

  @override
  Future<Color> secondaryLight() async => _secondaryLight;
  @override
  Future<void> saveSecondaryLight(Color value) async => _secondaryLight = value;

  @override
  Future<Color> secondaryVariantLight() async => _secondaryVariantLight;
  @override
  Future<void> saveSecondaryVariantLight(Color value) async =>
      _secondaryVariantLight = value;

  @override
  Future<Color> primaryDark() async => _primaryDark;
  @override
  Future<void> savePrimaryDark(Color value) async => _primaryDark = value;

  @override
  Future<Color> primaryVariantDark() async => _primaryVariantDark;
  @override
  Future<void> savePrimaryVariantDark(Color value) async =>
      _primaryVariantDark = value;

  @override
  Future<Color> secondaryDark() async => _secondaryDark;
  @override
  Future<void> saveSecondaryDark(Color value) async => _secondaryDark = value;

  @override
  Future<Color> secondaryVariantDark() async => _secondaryVariantDark;
  @override
  Future<void> saveSecondaryVariantDark(Color value) async =>
      _secondaryVariantDark = value;
}
