import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/shell/onboarding/onboarding_illustrations.dart';

/// Three short pages that introduce the app.
class OnboardingPage extends StatefulWidget {
  const new({required this.onDone, super.key});

  /// Called when the user finishes or skips.
  final VoidCallback onDone;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _count = 3;

  final PageController _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == _count - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    final motion = context.motion;
    if (motion.isReduced) return _controller.jumpToPage(page);
    _controller.animateToPage(
      page,
      duration: motion.long,
      curve: AppMotion.standard,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  // Keeps its place on the last page, so nothing moves.
                  child: Visibility.maintain(
                    visible: !_isLast,
                    child: AppTextButton(
                      label: l10n.onboardingSkip,
                      onPressed: _isLast ? null : widget.onDone,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    _Panel(
                      illustration: const RingIllustration(),
                      title: l10n.onboardingTitle1,
                      body: l10n.onboardingBody1,
                    ),
                    _Panel(
                      illustration: const StreakIllustration(),
                      title: l10n.onboardingTitle2,
                      body: l10n.onboardingBody2,
                    ),
                    _Panel(
                      illustration: const HeatmapIllustration(),
                      title: l10n.onboardingTitle3,
                      body: l10n.onboardingBody3,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  spacing: AppSpacing.xl,
                  children: [
                    _PageDots(page: _page, count: _count),
                    PrimaryButton(
                      label: _isLast
                          ? l10n.onboardingGetStarted
                          : l10n.onboardingNext,
                      onPressed: _isLast
                          ? widget.onDone
                          : () => _goTo(_page + 1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const new({
    required this.illustration,
    required this.title,
    required this.body,
  });

  final Widget illustration;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          children: [
            // Decorative: the text below says the same.
            ExcludeSemantics(
              child: SizedBox(height: 220, child: Center(child: illustration)),
            ),
            const SizedBox(height: AppSpacing.x3l),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.headlineLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              body,
              textAlign: TextAlign.center,
              style: AppTypography.bodyLarge.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const new({required this.page, required this.count});

  final int page;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: context.l10n.onboardingProgress(page + 1, count),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: context.motion.medium,
              curve: AppMotion.standard,
              width: i == page ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == page ? colors.primary : colors.progressTrack,
                borderRadius: AppRadii.pill,
              ),
            ),
        ],
      ),
    );
  }
}
