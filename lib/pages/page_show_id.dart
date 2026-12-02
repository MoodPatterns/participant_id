import 'dart:math';

import 'package:assorted_layout_widgets/assorted_layout_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:participant_id/pages/page_start.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../utils/const/app_data.dart';
import '../utils/helper_functions/navigation_utils.dart';
import '../utils/models/layout_properties.dart';
import '../utils/models/participant_id.dart';
import '../utils/models/personal_information.dart';
import '../widgets/bottom_button.dart';
import '../widgets/page_body.dart';

class PageShowId extends StatefulWidget {
  final PersonalInformation pi;

  const PageShowId({super.key, required this.pi});

  @override
  State<PageShowId> createState() => _PageShowIdState();
}

class _PageShowIdState extends State<PageShowId> {
  ParticipantId? id;
  bool isFinished = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _getId();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void setState(fn) {
    if (mounted && !isFinished) {
      super.setState(fn);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final mq = MediaQuery.of(context);
    final layoutProperties = AppData.layoutProperties(mq.size.width);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _exit();
      },
      child: Scaffold(
        bottomNavigationBar: BottomButton(
          onPressed: _exit,
          text: 'finish'.tr().toUpperCase(),
          isActive: id != null,
          theme: theme,
          layoutProperties: layoutProperties,
          message: 'please_wait'.tr(),
        ),
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.all(layoutProperties.edgeInsets),
            child: PageBody(
              constraints: BoxConstraints(maxWidth: layoutProperties.maxWidth),
              controller: _scrollController,
              child: SingleChildScrollView(
                controller: _scrollController,
                child: id == null
                    ? const Center(
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide =
                              constraints.maxWidth >= AppData.phoneBreakpoint;

                          if (isWide) {
                            final gap = layoutProperties.edgeInsets * 2;
                            final columnWidth =
                                (constraints.maxWidth - gap) / 2;
                            final qrSize = [
                              columnWidth * 0.85,
                              mq.size.height * 0.5,
                              280.0,
                            ].reduce(min).clamp(140.0, 280.0);

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: _buildIdentifiersSection(
                                    theme,
                                    layoutProperties,
                                  ),
                                ),
                                SizedBox(width: gap),
                                Expanded(
                                  child: _buildQrSection(
                                    theme,
                                    layoutProperties,
                                    qrSize,
                                  ),
                                ),
                              ],
                            );
                          }

                          final qrSize = [
                            constraints.maxWidth * 0.6,
                            mq.size.height * 0.4,
                            240.0,
                          ].reduce(min).clamp(120.0, 240.0);

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _buildIdentifiersSection(theme, layoutProperties),
                              SizedBox(height: layoutProperties.edgeInsets * 3),
                              _buildQrSection(theme, layoutProperties, qrSize),
                            ],
                          );
                        },
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIdentifiersSection(
    ThemeData theme,
    LayoutProperties layoutProperties,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'your_participant_id_',
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ).tr(),
        SizedBox(height: layoutProperties.edgeInsets),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: theme.primaryColor,
              width: 2,
            ),
          ),
          onPressed: _copyId,
          child: Padding(
            padding: EdgeInsets.all(layoutProperties.edgeInsets),
            child: Text(
              id!.id,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        SizedBox(height: layoutProperties.edgeInsets * 3),
        Text(
          'your_mnemonic_',
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ).tr(),
        SizedBox(height: layoutProperties.edgeInsets),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: theme.primaryColor,
              width: 2,
            ),
          ),
          onPressed: _copyMnemonic,
          child: Padding(
            padding: EdgeInsets.all(layoutProperties.edgeInsets),
            child: WrapSuper(
              spacing: layoutProperties.edgeInsets,
              lineSpacing: layoutProperties.edgeInsets,
              alignment: WrapSuperAlignment.center,
              children: id!.mnemonic
                  .split(' ')
                  .map((w) => Text(w))
                  .toList(growable: false),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQrSection(
    ThemeData theme,
    LayoutProperties layoutProperties,
    double qrSize,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'your_qr_',
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ).tr(),
        SizedBox(height: layoutProperties.edgeInsets),
        QrImageView(
          data: id!.id,
          version: QrVersions.auto,
          size: qrSize,
          dataModuleStyle: QrDataModuleStyle(
            color: theme.colorScheme.secondary,
          ),
          eyeStyle: QrEyeStyle(
            color: theme.colorScheme.secondary,
            eyeShape: QrEyeShape.square,
          ),
        ),
      ],
    );
  }

  void _exit() {
    isFinished = true;
    Navigator.of(context).pushAndRemoveUntil(
      NavigationUtils.fadeRoute(const PageStart()),
      (route) => false,
    );
  }

  void _getId() async {
    var id = await widget.pi.getParticipantId();

    setState(() {
      this.id = id;
    });
  }

  void _copyId() async {
    await Clipboard.setData(ClipboardData(text: id!.id));
    if (!mounted) return;
    _showCopiedSnackBar();
  }

  void _copyMnemonic() async {
    await Clipboard.setData(ClipboardData(text: id!.mnemonic));
    if (!mounted) return;
    _showCopiedSnackBar();
  }

  void _showCopiedSnackBar() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Builder(
                builder: (context) => Icon(
                  Icons.copy,
                  color: DefaultTextStyle.of(context).style.color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text('copied_to_clipboard'.tr())),
            ],
          ),
        ),
      );
  }
}
