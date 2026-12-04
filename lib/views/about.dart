import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/verstro/pages/about_page.dart' show kVerstroSourceUrl;
import 'package:fl_clash/verstro/update/update_flow.dart';
import 'package:fl_clash/verstro/update/update_service.dart';
import 'package:fl_clash/verstro/verstro_flags.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class Contributor {
  final String avatar;
  final String name;

  const Contributor({required this.avatar, required this.name});
}

class AboutView extends ConsumerWidget {
  const AboutView({super.key, this.updateService});

  final UpdateService? updateService;

  static const _maxContentWidth = 720.0;

  static const _contributors = [
    Contributor(avatar: 'assets/images/avatar/june2.jpg', name: 'June2'),
    Contributor(avatar: 'assets/images/avatar/arue.jpg', name: 'Arue'),
  ];

  Future<void> _checkUpdate(BuildContext context, WidgetRef ref) async {
    if (ref.read(loadingProvider(LoadingTag.checkUpdate))) return;
    final l10n = context.appLocalizations;
    await globalState.loadingRun(
      () => runUpdateCheck(
        context,
        isUser: true,
        service: updateService,
        onAlreadyLatest: () => dialogs.showBanner(l10n.vUpdAlreadyLatest),
      ),
      title: context.appLocalizations.checkUpdate,
      tag: LoadingTag.checkUpdate,
    );
  }

  Widget _buildLinkItem({
    required Glyph glyph,
    required String title,
    required String url,
    required String label,
  }) {
    return ListItem(
      leading: _GlyphBadge(glyph: glyph),
      title: Text(title),
      subtitle: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const GlyphIcon(AppGlyphs.openExternal),
      onTap: () {
        dialogs.openUrl(url);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final isLoading = ref.watch(loadingProvider(LoadingTag.checkUpdate));
    final badgeRowHeight = _GlyphBadge.rowHeightOf(context);
    return Scaffold(
      isLoading: isLoading,
      title: appLocalizations.vAboutTitle,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: ListView(
            padding: context.listInsets.page().copyWith(
              top: context.contentTopPadding,
              bottom: 32 + context.bottomInset,
            ),
            children: [
              _AboutHero(
                isCheckingUpdate: isLoading,
                onCheckUpdate: kRel002TestBuild
                    ? null
                    : () => unawaited(_checkUpdate(context, ref)),
                onEnterDeveloperMode: () {
                  ref
                      .read(appSettingProvider.notifier)
                      .update((state) => state.copyWith(developerMode: true));
                  dialogs.showBanner(
                    appLocalizations.developerModeEnableTip,
                    level: BannerLevel.success,
                  );
                },
              ),
              const SizedBox(height: 8),
              if (!kRel002TestBuild)
                generateSection(
                  title: appLocalizations.update,
                  items: [
                    ConfigToggleItem(
                      leading: const _GlyphBadge(
                        glyph: AppGlyphs.autoCheckUpdate,
                      ),
                      minHeight: badgeRowHeight,
                      title: (l) => l.autoCheckUpdate,
                      selector: appSettingProvider.select(
                        (state) => state.autoCheckUpdate,
                      ),
                      onChanged: (ref, value) => ref
                          .read(appSettingProvider.notifier)
                          .update(
                            (state) => state.copyWith(autoCheckUpdate: value),
                          ),
                    ),
                  ],
                ),
              generateSection(
                title: appLocalizations.vAboutContactSection,
                items: [
                  _buildLinkItem(
                    glyph: AppGlyphs.send,
                    title: appLocalizations.vAboutTelegramGroup,
                    url: 'https://t.me/verstro_chat',
                    label: '@verstro_chat',
                  ),
                  _AboutDetail(appLocalizations.vSupportPublicGroupPrivacy),
                  _buildLinkItem(
                    glyph: AppGlyphs.send,
                    title: appLocalizations.vAboutEmail,
                    url: 'mailto:feedback@verstro.com',
                    label: 'feedback@verstro.com',
                  ),
                  _AboutDetail(appLocalizations.vSupportFeedbackPrivacy),
                ],
              ),
              generateSection(
                title: appLocalizations.vAboutWebsiteSection,
                items: [
                  _buildLinkItem(
                    glyph: AppGlyphs.language,
                    title: appLocalizations.vAboutVisitWebsite,
                    url: 'https://verstro.com',
                    label: 'verstro.com',
                  ),
                ],
              ),
              generateSection(
                title: appLocalizations.vAboutPrivacySection,
                items: [_AboutDetail(appLocalizations.vAboutPrivacyBody)],
              ),
              generateSection(
                title: appLocalizations.vAboutOssSection,
                items: [
                  _AboutDetail(appLocalizations.vAboutOssBody),
                  _buildLinkItem(
                    glyph: AppGlyphs.code,
                    title: appLocalizations.vAboutSourceCode,
                    url: kVerstroSourceUrl,
                    label: 'verstro.com/opensource',
                  ),
                  _buildLinkItem(
                    glyph: AppGlyphs.code,
                    title: appLocalizations.project,
                    url: 'https://github.com/chen08209/FlClash',
                    label: 'github.com/chen08209/FlClash',
                  ),
                  _buildLinkItem(
                    glyph: AppGlyphs.cpu,
                    title: appLocalizations.core,
                    url: 'https://github.com/chen08209/Clash.Meta/tree/FlClash',
                    label: 'github.com/chen08209/Clash.Meta',
                  ),
                ],
              ),
              generateSection(
                title: appLocalizations.vAboutCreditsSection,
                items: [_AboutDetail(appLocalizations.vAboutCreditsBody)],
              ),
              generateSection(
                title: appLocalizations.otherContributors,
                items: [
                  for (final contributor in _contributors)
                    ListItem(
                      leading: Container(
                        width: 40,
                        height: 40,
                        foregroundDecoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage(contributor.avatar),
                            fit: BoxFit.cover,
                          ),
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.colorScheme.primaryContainer,
                        ),
                      ),
                      title: Text(contributor.name),
                      subtitle: Text(appLocalizations.appIconDesign),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutDetail extends StatelessWidget {
  const _AboutDetail(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return ListItem(
      minVerticalPadding: 12,
      title: Text(
        text,
        style: AppTextStyle.subheadline
            .of(context)
            .copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _AboutHero extends StatelessWidget {
  final bool isCheckingUpdate;
  final VoidCallback? onCheckUpdate;
  final VoidCallback onEnterDeveloperMode;

  const _AboutHero({
    required this.isCheckingUpdate,
    required this.onCheckUpdate,
    required this.onEnterDeveloperMode,
  });

  static const _logoSize = 96.0;
  static const _logoInset = 14.0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final appLocalizations = context.appLocalizations;
    final package = globalState.packageInfo;
    final version = installedVersionLabel(package.version);
    return Padding(
      padding: context.listInsets.page(top: infoSectionSpacing),
      child: Column(
        children: [
          _DeveloperModeDetector(
            onEnterDeveloperMode: onEnterDeveloperMode,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: context.raisedSurfaceLevel.colorOf(colorScheme),
                shape: AppShape.all(AppCorner.fit(_logoSize)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(_logoInset),
                child: Image.asset(
                  'assets/images/icon.png',
                  width: _logoSize - _logoInset * 2,
                  height: _logoSize - _logoInset * 2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            appDisplayName,
            style: AppTextStyle.title2.of(context, emphasized: true),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _Pill(
                label: package.buildNumber.isEmpty
                    ? version
                    : '$version (${package.buildNumber})',
                color: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
              ),
              _Pill(
                label: 'GPL-3.0',
                color: context.raisedSurfaceLevel.colorOf(colorScheme),
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              appLocalizations.vAboutSlogan,
              textAlign: TextAlign.center,
              style: AppTextStyle.subheadline
                  .of(context)
                  .copyWith(color: colorScheme.onSurfaceVariant, height: 1.5),
            ),
          ),
          if (onCheckUpdate != null) ...[
            const SizedBox(height: 20),
            TonalButton(
              size: TonalButtonSize.bar,
              glyph: AppGlyphs.sync,
              label: isCheckingUpdate
                  ? appLocalizations.vAboutChecking
                  : appLocalizations.checkUpdate,
              onPressed: isCheckingUpdate ? null : onCheckUpdate,
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  final Color foregroundColor;

  const _Pill({
    required this.label,
    required this.color,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(color: color, shape: AppShape.full),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Text(
          label,
          style: AppTextStyle.caption1
              .of(context, emphasized: true)
              .copyWith(color: foregroundColor),
        ),
      ),
    );
  }
}

class _GlyphBadge extends StatelessWidget {
  final Glyph glyph;

  const _GlyphBadge({required this.glyph});

  /// A row with a subtitle stands this tall around the badge, so a row
  /// without one takes the height too to keep the same margins.
  static double rowHeightOf(BuildContext context) =>
      MeasureScope.of(context).listTwoLineRowHeight(ListTextScope.of(context));

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.raisedSurfaceLevel.colorOf(colorScheme),
        shape: AppShape.md,
      ),
      child: SizedBox.square(
        dimension: 40,
        child: Center(
          child: GlyphIcon(
            glyph,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _DeveloperModeDetector extends StatefulWidget {
  final Widget child;
  final VoidCallback onEnterDeveloperMode;

  const _DeveloperModeDetector({
    required this.child,
    required this.onEnterDeveloperMode,
  });

  @override
  State<_DeveloperModeDetector> createState() => _DeveloperModeDetectorState();
}

class _DeveloperModeDetectorState extends State<_DeveloperModeDetector> {
  int _counter = 0;
  Timer? _timer;

  void _handleTap() {
    _counter++;
    if (_counter >= 5) {
      widget.onEnterDeveloperMode();
      _resetCounter();
    } else {
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 1), _resetCounter);
    }
  }

  void _resetCounter() {
    _counter = 0;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: _handleTap, child: widget.child);
  }
}
