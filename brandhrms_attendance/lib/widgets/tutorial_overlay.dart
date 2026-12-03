import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/language_service.dart';
import '../services/tutorial_controller.dart';

/// Floats above MaterialApp's navigator during App Tutorial playback:
/// - Absorbs all touch input on the underlying real screens
/// - Highlights the active target widget inside a glowing cutout box
/// - Shows a separate explanation popup + top "Exit Tutorial" bar
class TutorialOverlay extends StatefulWidget {
  const TutorialOverlay({super.key});

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay> {
  static const Color brandPrimary = Color(0xFF0F9D8A);
  static const Color brandAccent = Color(0xFF84B83C);

  Rect? _targetRect;
  Rect? _previousRect;
  int? _measuredStepIndex;
  int _measuredRevision = -1;
  bool _measuredSettled = false;
  bool _measureScheduled = false;

  @override
  void initState() {
    super.initState();
    TutorialController.instance.addListener(_onTutorialChanged);
  }

  @override
  void dispose() {
    TutorialController.instance.removeListener(_onTutorialChanged);
    super.dispose();
  }

  void _onTutorialChanged() {
    if (!mounted) return;
    final controller = TutorialController.instance;
    if (!controller.isActive) {
      _targetRect = null;
      _previousRect = null;
      _measuredStepIndex = null;
      _measuredRevision = -1;
      _measuredSettled = false;
      _measureScheduled = false;
      setState(() {});
      return;
    }
    _maybeScheduleRectMeasure(controller);
    setState(() {});
  }

  void _maybeScheduleRectMeasure(TutorialController controller) {
    final needsMeasure = _measuredStepIndex != controller.currentIndex ||
        _measuredRevision != controller.layoutRevision ||
        (!_measuredSettled && !controller.isTransitioning) ||
        _targetRect == null;
    if (!needsMeasure || _measureScheduled) return;

    _measureScheduled = true;
    final stepIndex = controller.currentIndex;
    final revision = controller.layoutRevision;
    final settled = !controller.isTransitioning;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) return;
      final ctrl = TutorialController.instance;
      if (!ctrl.isActive || ctrl.currentIndex != stepIndex) return;

      final rect = _measureTargetRect(
        ctrl.currentStep.targetKey,
        MediaQuery.of(context),
      );
      if (!mounted) return;

      setState(() {
        if (rect != null) {
          _previousRect = _targetRect ?? rect;
          _targetRect = rect;
        } else if (settled) {
          _targetRect = null;
        }
        _measuredStepIndex = stepIndex;
        _measuredRevision = revision;
        _measuredSettled = settled;
      });
    });
  }

  Rect? _measureTargetRect(GlobalKey? key, MediaQueryData media) {
    final ctx = key?.currentContext;
    if (ctx == null || !ctx.mounted) return null;
    final renderObj = ctx.findRenderObject();
    if (renderObj is! RenderBox || !renderObj.hasSize) return null;

    final offset = renderObj.localToGlobal(Offset.zero);
    final raw = (offset & renderObj.size).inflate(6);

    final minTop = media.padding.top + 66.0;
    final maxBottom = media.size.height - media.padding.bottom - 8.0;
    const minLeft = 6.0;
    final maxRight = media.size.width - 6.0;

    final clamped = Rect.fromLTRB(
      math.max(raw.left, minLeft),
      math.max(raw.top, minTop),
      math.min(raw.right, maxRight),
      math.min(raw.bottom, maxBottom),
    );
    if (clamped.width < 20 || clamped.height < 20) return null;
    return clamped;
  }

  @override
  Widget build(BuildContext context) {
    final controller = TutorialController.instance;
    if (!controller.isActive) {
      return const SizedBox.shrink();
    }

    _maybeScheduleRectMeasure(controller);
    final step = controller.currentStep;
    final size = MediaQuery.of(context).size;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    // Position the separate popup above or below the target box without overlapping it
    // VoiceLeaveTopOverlay slides down from the top, so keep popup at bottom on that step
    final bool placePopupAtTop =
        step.id != TutorialStepId.voiceLeaveOverlay &&
        _targetRect != null &&
        _targetRect!.center.dy > (size.height * 0.52);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          controller.exitTutorial();
        }
      },
      child: Stack(
        children: [
          // 1. Touch blocker + smoothly animated target highlight box
          Positioned.fill(
            child: AbsorbPointer(
              absorbing: true,
              child: (controller.isCompleted || _targetRect == null)
                  ? CustomPaint(
                      painter: _SpotlightPainter(
                        targetRect: null,
                        borderColor: brandPrimary,
                        glowColor: brandAccent,
                      ),
                    )
                  : TweenAnimationBuilder<Rect?>(
                      tween: RectTween(
                        begin: _previousRect ?? _targetRect!,
                        end: _targetRect!,
                      ),
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      builder: (context, animatedRect, _) {
                        return CustomPaint(
                          painter: _SpotlightPainter(
                            targetRect: animatedRect ?? _targetRect,
                            borderColor: brandPrimary,
                            glowColor: brandAccent,
                          ),
                        );
                      },
                    ),
            ),
          ),

          // 2. Always-clickable Top Bar with "Exit Tutorial"
          Positioned(
            top: topPadding + 8,
            left: 12,
            right: 12,
            child: _buildTopBar(controller),
          ),

          // 3. Separate Step Explanation Popup (or Completion Card)
          if (controller.isCompleted)
            Positioned(
              left: 16,
              right: 16,
              bottom: bottomPadding + 24,
              child: _buildCompletionPopup(controller),
            )
          else
            Positioned(
              left: 14,
              right: 14,
              top: placePopupAtTop ? topPadding + 72 : null,
              bottom: placePopupAtTop ? null : bottomPadding + 16,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(step.id),
                  child: _buildStepPopup(controller, step),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar(TutorialController controller) {
    return Material(
      color: const Color(0xFF0F172A).withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(14),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: brandPrimary.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: brandPrimary.withValues(alpha: 0.6)),
              ),
              child: Text(
                '${controller.currentIndex + 1}/${controller.totalSteps}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: controller.stepProgress,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  valueColor: const AlwaysStoppedAnimation<Color>(brandAccent),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Semantics(
              label: tr('tut_voice_toggle'),
              button: true,
              child: IconButton(
                onPressed: controller.toggleVoice,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: Icon(
                  controller.isVoiceEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
            Semantics(
              label: controller.isPaused ? tr('tut_resume') : tr('tut_pause'),
              button: true,
              child: IconButton(
                onPressed: controller.togglePause,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: Icon(
                  controller.isPaused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 4),
            FilledButton.icon(
              onPressed: controller.exitTutorial,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              icon: const Icon(Icons.close_rounded, size: 15),
              label: Text(
                tr('exit_tutorial'),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepPopup(TutorialController controller, TutorialStepDef step) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 14,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: brandPrimary.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: brandPrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tr(step.badgeKey),
                    style: const TextStyle(
                      color: brandPrimary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tr('tut_mock_mode_pill'),
                    style: const TextStyle(
                      color: Color(0xFF92400E),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  controller.isPaused
                      ? tr('tut_paused')
                      : (controller.isWaitingForSpeech
                          ? '🔊 ...'
                          : '${controller.remainingStepSeconds}s'),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: controller.isWaitingForSpeech
                        ? brandPrimary
                        : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              tr(step.titleKey),
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              tr(step.descKey),
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.canGoPrevious
                        ? () => controller.previousStep()
                        : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF334155),
                      side: BorderSide(
                        color: controller.canGoPrevious
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFFE2E8F0),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      minimumSize: const Size(0, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.chevron_left_rounded, size: 18),
                    label: Text(
                      tr('tut_previous'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: controller.canGoNext
                        ? () => controller.nextStep()
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: brandPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      minimumSize: const Size(0, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            controller.currentIndex + 1 >= controller.totalSteps
                                ? tr('tut_finish')
                                : tr('tut_next'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          controller.currentIndex + 1 >= controller.totalSteps
                              ? Icons.check_rounded
                              : Icons.chevron_right_rounded,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionPopup(TutorialController controller) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 14,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: brandPrimary, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: brandAccent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF4D7C0F),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr('tut_done_title'),
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              tr('tut_done_desc'),
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.replayTutorial,
                    icon: const Icon(Icons.replay_rounded, size: 18),
                    label: Text(tr('tut_replay')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: controller.exitTutorial,
                    style: FilledButton.styleFrom(
                      backgroundColor: brandPrimary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.exit_to_app_rounded, size: 18),
                    label: Text(tr('exit_tutorial')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final Rect? targetRect;
  final Color borderColor;
  final Color glowColor;

  _SpotlightPainter({
    required this.targetRect,
    required this.borderColor,
    required this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;
    final overlayPaint = Paint()..color = Colors.black.withValues(alpha: 0.58);

    if (targetRect == null) {
      canvas.drawRect(fullRect, overlayPaint);
      return;
    }

    final clamped = Rect.fromLTRB(
      targetRect!.left.clamp(4.0, size.width - 12.0),
      targetRect!.top.clamp(4.0, size.height - 12.0),
      targetRect!.right.clamp(12.0, size.width - 4.0),
      targetRect!.bottom.clamp(12.0, size.height - 4.0),
    );
    final rrect = RRect.fromRectAndRadius(clamped, const Radius.circular(14));

    final bgPath = Path()..addRect(fullRect);
    final holePath = Path()..addRRect(rrect);
    final combined = Path.combine(PathOperation.difference, bgPath, holePath);
    canvas.drawPath(combined, overlayPaint);

    // Outer glow + sharp target frame
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = glowColor.withValues(alpha: 0.45);
    canvas.drawRRect(rrect.inflate(2), glowPaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = borderColor;
    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect;
  }
}
