import 'package:material_ui/material_ui.dart';

import '../../features/presets/domain/exam_preset.dart';
import '../theme/speco_colors.dart';
import '../theme/speco_icons.dart';
import '../theme/speco_theme.dart';
import '../utils/format.dart';

/// Page frame: optional back button, headline, body and fixed actions.
class SpecoScaffold extends StatelessWidget {
  const SpecoScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions,
    this.trailing,
    this.close = false,
    this.onBack,
    this.controller,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 24),
  });

  final String title;
  final List<Widget> children;
  final Widget? actions, trailing;
  final bool close;
  final VoidCallback? onBack;
  final ScrollController? controller;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Scaffold(
    // Here rather than in the body, so messages float above the buttons.
    bottomNavigationBar: actions == null ? null : ActionBar(child: actions!),
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          ScreenHeader(
            title: title,
            close: close,
            onBack: onBack,
            trailing: trailing,
          ),
          Expanded(
            child: _Centered(
              child: ListView(
                controller: controller,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: padding,
                children: children,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: child,
    ),
  );
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.close = false,
    this.onBack,
    this.trailing,
  });
  final String title;
  final bool close;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
    child: Row(
      children: [
        IconButton(
          tooltip: close ? context.l10n.closeLabel : context.l10n.back,
          onPressed: onBack ?? () => Navigator.maybePop(context),
          icon: Icon(close ? SpecoIcons.close : SpecoIcons.arrowBack),
        ),
        const SizedBox(width: 2),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: SpecoText.headline,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Bottom bar on its own surface, clear of the system navigation area.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.bar,
      border: Border(top: BorderSide(color: context.colors.hairline)),
    ),
    child: SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class SpecoCard extends StatelessWidget {
  const SpecoCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.radius = Corner.card,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null ? true : null,
    label: semanticLabel,
    container: true,
    child: Material(
      color: color ?? context.colors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: color == null
            ? BorderSide(color: context.colors.hairline)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.text, {
    super.key,
    this.note,
    this.action,
    this.onAction,
  });
  final String text;
  final String? note, action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            fit: note == null ? FlexFit.tight : FlexFit.loose,
            child: Semantics(
              header: true,
              child: Text(text, style: SpecoText.section),
            ),
          ),
          if (note != null)
            Flexible(
              child: Text(
                note!,
                textAlign: TextAlign.end,
                style: SpecoText.small.copyWith(color: context.colors.inkMuted),
              ),
            ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                textStyle: SpecoText.label.copyWith(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              child: Text(action!),
            ),
        ],
      ),
    ),
  );
}

/// Title, optional sub-line, and a trailing value or chevron.
class RowCard extends StatelessWidget {
  const RowCard({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.leading,
    this.trailing,
    this.onTap,
    this.ink = false,
  });
  final String title;
  final String? subtitle, value;
  final Widget? leading, trailing;
  final VoidCallback? onTap;

  /// Near-black card, used for Pro.
  final bool ink;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = ink ? c.onCustomContainer : c.ink;
    final muted = ink ? c.onCustomContainerMuted : c.inkMuted;
    return SpecoCard(
      onTap: onTap,
      color: ink ? c.customContainer : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: Row(
          children: [
            if (leading != null) ...[
              IconTheme.merge(
                data: IconThemeData(color: fg),
                child: leading!,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: SpecoText.card.copyWith(color: fg)),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: SpecoText.small.copyWith(color: muted),
                    ),
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: 8),
              Text(value!, style: SpecoText.small.copyWith(color: muted)),
            ],
            if (trailing != null)
              trailing!
            else if (onTap != null) ...[
              const SizedBox(width: 8),
              Icon(SpecoIcons.chevronRight, size: 20, color: muted),
            ],
          ],
        ),
      ),
    );
  }
}

enum PillTone { neutral, edited, warning }

class SpecPill extends StatelessWidget {
  const SpecPill(this.text, {super.key, this.tone = PillTone.neutral});
  final String text;
  final PillTone tone;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      PillTone.neutral => (c.container, c.ink),
      PillTone.edited => (c.custom, c.onCustom),
      PillTone.warning => (c.nearContainer, c.onNearContainer),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Corner.field),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(text, style: SpecoText.pill.copyWith(color: fg)),
      ),
    );
  }
}

List<Widget> presetPills(BuildContext context, ExamPreset p) => [
  SpecPill(
    p.isPdf ? p.pageSize!.label : '${dimensionText(p)} px',
    tone:
        p.changed.any(
          {SpecField.width, SpecField.height, SpecField.pageSize}.contains,
        )
        ? PillTone.edited
        : PillTone.neutral,
  ),
  SpecPill(
    '${rangeText(p.window)} KB',
    tone: p.changed.any({SpecField.minKb, SpecField.maxKb}.contains)
        ? PillTone.edited
        : PillTone.neutral,
  ),
  SpecPill(p.format.label),
];

IconData kindIcon(DocumentKind k) => switch (k) {
  DocumentKind.photo => SpecoIcons.accountBox,
  DocumentKind.signature => SpecoIcons.signature,
  DocumentKind.thumb => SpecoIcons.fingerprint,
  DocumentKind.declaration => SpecoIcons.description,
  DocumentKind.pdf => SpecoIcons.pictureAsPdf,
};

class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: context.colors.container,
      borderRadius: BorderRadius.circular(Corner.tile),
    ),
    child: Icon(icon, color: context.colors.primary),
  );
}

class PresetCard extends StatelessWidget {
  const PresetCard({
    super.key,
    required this.preset,
    this.onTap,
    this.trailing,
    this.showExam = false,
  });
  final ExamPreset preset;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showExam;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SpecoCard(
      onTap: onTap,
      child: Row(
        children: [
          IconTile(kindIcon(preset.kind)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        showExam ? preset.title : preset.document,
                        style: SpecoText.card,
                      ),
                    ),
                    trailing ??
                        Icon(
                          SpecoIcons.chevronRight,
                          size: 20,
                          color: c.inkMuted,
                        ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ...presetPills(context, preset),
                    if (preset.checkNotice)
                      SpecPill(
                        context.l10n.checkNotice,
                        tone: PillTone.warning,
                      ),
                  ],
                ),
                if (preset.photoCapture == PhotoCapture.live)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: InfoLine(
                      context.l10n.portalLive,
                      icon: SpecoIcons.schedule,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class InfoLine extends StatelessWidget {
  const InfoLine(this.text, {super.key, this.icon = SpecoIcons.info});
  final String text;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: context.colors.inkMuted),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: SpecoText.small.copyWith(color: context.colors.inkMuted),
        ),
      ),
    ],
  );
}

class DisclaimerBanner extends StatelessWidget {
  const DisclaimerBanner({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: InfoLine(context.l10n.disclaimer),
  );
}

/// The one solid green card a screen may have.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.body,
    this.titleStyle,
    this.strongEyebrow = false,
    this.onTap,
  });
  final IconData icon;
  final String eyebrow, title, body;
  final TextStyle? titleStyle;
  final bool strongEyebrow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SpecoCard(
    onTap: onTap,
    color: SpecoColors.hero,
    radius: Corner.hero,
    padding: const EdgeInsets.all(20),
    child: SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: strongEyebrow
                    ? SpecoColors.onHero
                    : SpecoColors.onHeroMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  eyebrow,
                  style: strongEyebrow
                      ? SpecoText.label.copyWith(
                          color: SpecoColors.onHero,
                          fontWeight: FontWeight.w600,
                        )
                      : SpecoText.small.copyWith(
                          color: SpecoColors.onHeroMuted,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style:
                (titleStyle ??
                        SpecoText.headline.copyWith(
                          fontSize: 20,
                          height: 1.4,
                          letterSpacing: -.3,
                        ))
                    .copyWith(color: SpecoColors.onHero),
          ),
          const SizedBox(height: 2),
          Text(
            body,
            style: SpecoText.small.copyWith(color: SpecoColors.onHeroMuted),
          ),
        ],
      ),
    ),
  );
}

(Color solid, Color bg, Color fg, IconData icon) statusStyle(
  BuildContext context,
  SizeStatus s,
) {
  final c = context.colors;
  return s.passes
      ? (
          c.ready,
          c.readyContainer,
          c.onReadyContainer,
          SpecoIcons.checkCircleFill,
        )
      : (c.over, c.overContainer, c.onOverContainer, SpecoIcons.errorFill);
}

String statusText(BuildContext context, SizeStatus s) => switch (s) {
  SizeStatus.over => context.l10n.overLimit,
  SizeStatus.under => context.l10n.underLimit,
  _ => context.l10n.portalReady,
};

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final SizeStatus status;
  @override
  Widget build(BuildContext context) {
    final (solid, bg, fg, icon) = statusStyle(context, status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Corner.field),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: solid),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                statusText(context, status),
                style: SpecoText.label.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Big KB figure. Grows with text size up to 130%.
class Readout extends StatelessWidget {
  const Readout(
    this.value, {
    super.key,
    this.color,
    this.unitColor,
    this.dim = false,
  });
  final String value;
  final Color? color, unitColor;
  final bool dim;
  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: AnimatedOpacity(
      duration: Motion.quick,
      opacity: dim ? .45 : 1,
      child: Text.rich(
        TextSpan(
          text: value,
          children: [
            TextSpan(
              text: ' KB',
              style: TextStyle(
                fontSize: 18,
                letterSpacing: 0,
                fontWeight: FontWeight.w600,
                color: unitColor ?? context.colors.inkMuted,
              ),
            ),
          ],
        ),
        style: SpecoText.readout.copyWith(color: color ?? context.colors.ink),
      ),
    ),
  );
}

/// Ruler with the allowed band and a marker at the current size.
class KbRuler extends StatelessWidget {
  const KbRuler({super.key, required this.window, required this.bytes});
  final KbWindow window;
  final int? bytes;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final kb = (bytes ?? 0) / 1000;
    final top = window.maxKb * 1.6;
    final end = kb > top * .95 ? kb * 1.1 : top;
    final ok = bytes == null || window.status(bytes!).passes;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: bytes == null
          ? null
          : context.l10n.kbLimitSemantics(
              kbText(bytes!, window: window),
              trimNumber(window.minKb),
              trimNumber(window.maxKb),
            ),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: kb / end),
          duration: reduce ? Duration.zero : Motion.settle,
          curve: Curves.easeOutCubic,
          builder: (context, at, _) => CustomPaint(
            size: const Size(double.infinity, 54),
            painter: _RulerPainter(
              window: window,
              end: end,
              at: bytes == null ? null : at,
              line: c.outline,
              band: c.readyContainer,
              edge: c.ready,
              marker: ok ? c.ready : c.over,
              label: c.inkMuted,
              scaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.3),
            ),
          ),
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter({
    required this.window,
    required this.end,
    required this.at,
    required this.line,
    required this.band,
    required this.edge,
    required this.marker,
    required this.label,
    required this.scaler,
  });
  final KbWindow window;
  final double end;
  final double? at;
  final Color line, band, edge, marker, label;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    const base = 34.0, pad = 5.0;
    final w = size.width - pad * 2;
    double x(double kb) => pad + w * (kb / end);
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 1;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTRB(x(window.minKb), base - 14, x(window.maxKb), base),
      const Radius.circular(Corner.ruler),
    );
    canvas
      ..drawRRect(rect, Paint()..color = band)
      ..drawLine(Offset(pad, base), Offset(pad + w, base), stroke);
    for (var i = 0; i <= 16; i++) {
      final tx = pad + w * i / 16;
      canvas.drawLine(
        Offset(tx, base),
        Offset(tx, base - (i % 4 == 0 ? 9 : 5)),
        stroke,
      );
    }
    canvas.drawRRect(
      rect,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final marks = [0.0, if (window.minKb > 0) window.minKb, window.maxKb];
    var last = double.negativeInfinity;
    for (final (i, m) in marks.indexed) {
      final t = TextPainter(
        text: TextSpan(
          text: trimNumber(m),
          style: SpecoText.small.copyWith(
            fontFamily: 'Inter',
            fontSize: 11,
            height: 1.2,
            color: label,
            fontFeatures: SpecoText.pill.fontFeatures,
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final tx = (x(m) - t.width / 2).clamp(0.0, size.width - t.width);
      // Drop the zero, never a limit, when labels would touch.
      final next = i + 1 < marks.length ? x(marks[i + 1]) - 10 : 1e9;
      if (tx > last && (i > 0 || tx + t.width < next)) {
        t.paint(canvas, Offset(tx, base + 4));
        last = tx + t.width + 4;
      }
      t.dispose();
    }
    if (at != null) {
      final mx = (pad + w * at!).clamp(pad, pad + w);
      final p = Paint()
        ..color = marker
        ..strokeWidth = 2.5;
      canvas
        ..drawLine(Offset(mx, 8), Offset(mx, base + 1), p)
        ..drawCircle(Offset(mx, 7), 5, p);
    }
  }

  @override
  bool shouldRepaint(_RulerPainter o) =>
      o.at != at || o.end != end || o.window != window || o.line != line;
}

/// Readout, badge and ruler. The step buttons nudge the target size.
class SizeCard extends StatelessWidget {
  const SizeCard({
    super.key,
    required this.window,
    required this.bytes,
    required this.working,
    this.onLess,
    this.onMore,
    this.steppers = true,
  });
  final KbWindow window;
  final int? bytes;
  final bool working, steppers;
  final VoidCallback? onLess, onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final status = bytes == null ? null : window.status(bytes!);
    final bad = status != null && !status.passes;
    return SpecoCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Readout(
                  bytes == null ? '--' : kbText(bytes!, window: window),
                  color: bad ? c.over : null,
                  dim: working,
                ),
              ),
              if (working)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    context.l10n.working,
                    style: SpecoText.label.copyWith(color: c.inkMuted),
                  ),
                )
              else if (status != null)
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: StatusBadge(status),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (steppers) ...[
                CircleAction(
                  icon: SpecoIcons.remove,
                  label: context.l10n.decreaseSize,
                  onTap: onLess,
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: KbRuler(window: window, bytes: bytes),
              ),
              if (steppers) ...[
                const SizedBox(width: 6),
                CircleAction(
                  icon: SpecoIcons.add,
                  label: context.l10n.increaseSize,
                  onTap: onMore,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// 40dp circle inside a 48dp touch area.
class CircleAction extends StatelessWidget {
  const CircleAction({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return IconButton(
      tooltip: label,
      onPressed: onTap,
      style: IconButton.styleFrom(
        fixedSize: const Size(40, 40),
        minimumSize: const Size(40, 40),
        tapTargetSize: MaterialTapTargetSize.padded,
        backgroundColor: c.primaryContainer,
        foregroundColor: c.onPrimaryContainer,
        disabledBackgroundColor: c.container,
      ),
      icon: Icon(icon, size: 22),
    );
  }
}

class CheckRow {
  const CheckRow(this.label, this.value, this.note, this.status);
  final String label, value, note;
  final SizeStatus status;
}

class ValidationChecklist extends StatelessWidget {
  const ValidationChecklist(this.rows, {super.key});
  final List<CheckRow> rows;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SpecoCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          for (final r in rows)
            MergeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Row(
                  children: [
                    Icon(
                      statusStyle(context, r.status).$4,
                      size: 20,
                      color: r.status == SizeStatus.near
                          ? c.near
                          : statusStyle(context, r.status).$1,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            flex: 2,
                            child: Text(r.label, style: SpecoText.body),
                          ),
                          Flexible(
                            flex: 3,
                            child: Wrap(
                              alignment: WrapAlignment.end,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                Text(
                                  r.value,
                                  style: SpecoText.value.copyWith(
                                    color: switch (r.status) {
                                      SizeStatus.near => c.near,
                                      SizeStatus.over ||
                                      SizeStatus.under => c.over,
                                      _ => c.ink,
                                    },
                                  ),
                                ),
                                Text(
                                  r.note,
                                  style: SpecoText.small.copyWith(
                                    color: c.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ToggleCard extends StatelessWidget {
  const ToggleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.child,
  });
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Shown below while on.
  final Widget? child;
  @override
  Widget build(BuildContext context) => SpecoCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        MergeSemantics(
          child: InkWell(
            onTap: () => onChanged(!value),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: SpecoText.card),
                        Text(
                          subtitle,
                          style: SpecoText.small.copyWith(
                            color: context.colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(value: value, onChanged: onChanged),
                ],
              ),
            ),
          ),
        ),
        if (value && child != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: child,
          ),
      ],
    ),
  );
}

class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.scroll = false,
  });
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chips = [
      for (final e in options.entries)
        Semantics(
          selected: e.key == selected,
          inMutuallyExclusiveGroup: true,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => onSelected(e.key),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Align(
                widthFactor: 1,
                heightFactor: 1,
                child: AnimatedContainer(
                  duration: Motion.quick,
                  constraints: const BoxConstraints(minHeight: 34),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: e.key == selected ? c.primary : c.card,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: e.key == selected ? c.primary : c.hairline,
                    ),
                  ),
                  child: Text(
                    e.value,
                    style: SpecoText.label.copyWith(
                      color: e.key == selected ? c.onPrimary : c.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    return scroll
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (final (i, chip) in chips.indexed)
                  Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                    child: chip,
                  ),
              ],
            ),
          )
        : Wrap(spacing: 8, children: chips);
  }
}

class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.high,
        borderRadius: BorderRadius.circular(Corner.field),
      ),
      child: Row(
        children: [
          for (final e in options.entries)
            Expanded(
              child: Semantics(
                button: true,
                selected: e.key == selected,
                inMutuallyExclusiveGroup: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(e.key),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: AnimatedContainer(
                      duration: Motion.quick,
                      constraints: const BoxConstraints(minHeight: 40),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: e.key == selected
                            ? c.segmentOn
                            : c.segmentOn.withValues(alpha: 0),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        e.value,
                        style: SpecoText.card.copyWith(
                          color: e.key == selected ? c.ink : c.inkMuted,
                          fontWeight: e.key == selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Label above a field. A thick ink border marks a changed value.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.suffix,
    this.error,
    this.edited = false,
    this.numeric = false,
    this.onChanged,
    this.hint,
    this.maxLength,
    this.autofocus = false,
    this.action = TextInputAction.next,
    this.capitals = TextCapitalization.none,
    this.onDone,
  });
  final String label;
  final TextEditingController controller;
  final String? suffix, error, hint;
  final bool edited, numeric, autofocus;
  final ValueChanged<String>? onChanged;

  /// Runs when the keyboard's Done key is pressed.
  final VoidCallback? onDone;
  final int? maxLength;
  final TextInputAction action;
  final TextCapitalization capitals;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Corner.field),
      borderSide: BorderSide(color: c.custom, width: 2),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: SpecoText.small.copyWith(color: c.inkMuted),
          ),
        ),
        const SizedBox(height: 4),
        Semantics(
          label: edited ? '$label, ${context.l10n.edited}' : label,
          child: TextField(
            controller: controller,
            autofocus: autofocus,
            onChanged: onChanged,
            maxLength: maxLength,
            textInputAction: action,
            onSubmitted: onDone == null ? null : (_) => onDone!(),
            textCapitalization: capitals,
            keyboardType: numeric
                ? const TextInputType.numberWithOptions(decimal: true)
                : null,
            style: numeric ? SpecoText.input : SpecoText.body,
            decoration: InputDecoration(
              hintText: hint,
              counterText: '',
              errorText: error,
              enabledBorder: edited ? ink : null,
              focusedBorder: edited ? ink : null,
              suffixIcon: suffix == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: Text(
                        suffix!,
                        style: SpecoText.small.copyWith(color: c.inkMuted),
                      ),
                    ),
              suffixIconConstraints: const BoxConstraints(),
            ),
          ),
        ),
      ],
    );
  }
}

/// Two buttons side by side, stacked when text is large.
class ButtonPair extends StatelessWidget {
  const ButtonPair({super.key, required this.first, required this.second});
  final Widget first, second;
  @override
  Widget build(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(16) > 23
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [second, const SizedBox(height: 8), first],
        )
      : Row(
          children: [
            Expanded(child: first),
            const SizedBox(width: 10),
            Expanded(child: second),
          ],
        );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      children: [
        Icon(icon, size: 40, color: context.colors.inkMuted),
        const SizedBox(height: 12),
        Text(title, style: SpecoText.section, textAlign: TextAlign.center),
        if (body != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              body!,
              textAlign: TextAlign.center,
              style: SpecoText.body.copyWith(color: context.colors.inkMuted),
            ),
          ),
        if (action != null)
          Padding(padding: const EdgeInsets.only(top: 16), child: action),
      ],
    ),
  );
}

class NoticeCard extends StatelessWidget {
  const NoticeCard(this.text, {super.key, this.warning = false});
  final String text;
  final bool warning;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      child: SpecoCard(
        color: warning ? c.nearContainer : null,
        child: Text(
          text,
          style: SpecoText.body.copyWith(
            color: warning ? c.onNearContainer : c.ink,
          ),
        ),
      ),
    );
  }
}

void showNote(
  BuildContext context,
  String text, {
  String? action,
  VoidCallback? onAction,
}) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(text),
      persist: false,
      action: action == null
          ? null
          : SnackBarAction(label: action, onPressed: onAction!),
    ),
  );

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String yes,
  required String no,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(no),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: context.colors.over),
            onPressed: () => Navigator.pop(context, true),
            child: Text(yes),
          ),
        ],
      ),
    ) ??
    false;
