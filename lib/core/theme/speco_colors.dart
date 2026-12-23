import 'package:material_ui/material_ui.dart';

/// Colour tokens from docs/design/phase-1-design-spec.md, section 1.2.
@immutable
class SpecoColors extends ThemeExtension<SpecoColors> {
  const SpecoColors({
    required this.base,
    required this.card,
    required this.container,
    required this.high,
    required this.sheet,
    required this.bar,
    required this.ink,
    required this.inkMuted,
    required this.outline,
    required this.hairline,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.custom,
    required this.onCustom,
    required this.customContainer,
    required this.onCustomContainer,
    required this.onCustomContainerMuted,
    required this.ready,
    required this.readyContainer,
    required this.onReadyContainer,
    required this.near,
    required this.nearContainer,
    required this.onNearContainer,
    required this.over,
    required this.onOver,
    required this.overContainer,
    required this.onOverContainer,
    required this.segmentOn,
  });

  final Color base;
  final Color card;
  final Color container;
  final Color high;
  final Color sheet;
  final Color bar;
  final Color ink;
  final Color inkMuted;
  final Color outline;
  final Color hairline;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color custom;
  final Color onCustom;
  final Color customContainer;
  final Color onCustomContainer;
  final Color onCustomContainerMuted;
  final Color ready;
  final Color readyContainer;
  final Color onReadyContainer;
  final Color near;
  final Color nearContainer;
  final Color onNearContainer;
  final Color over;
  final Color onOver;
  final Color overContainer;
  final Color onOverContainer;
  final Color segmentOn;

  /// The hero card is the same solid green in both themes.
  static const hero = Color(0xFF1F6B4F);
  static const onHero = Color(0xFFFFFFFF);
  static const onHeroMuted = Color(0xFFCFE6DB);

  /// Neutral ink behind photos, the same in both themes.
  static const stage = Color(0xFF1F2A24);

  static const light = SpecoColors(
    base: Color(0xFFF7F5F0),
    card: Color(0xFFFFFFFF),
    container: Color(0xFFEFEDE6),
    high: Color(0xFFECEAE3),
    sheet: Color(0xFFF7F5F0),
    bar: Color(0xFFFFFFFF),
    ink: Color(0xFF1F2A24),
    inkMuted: Color(0xFF5F645E),
    outline: Color(0xFF7F837B),
    hairline: Color(0xFFE5E2DA),
    primary: Color(0xFF1F6B4F),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE7F1EC),
    onPrimaryContainer: Color(0xFF1F6B4F),
    custom: Color(0xFF1F2A24),
    onCustom: Color(0xFFFFFFFF),
    customContainer: Color(0xFF1F2A24),
    onCustomContainer: Color(0xFFFFFFFF),
    onCustomContainerMuted: Color(0xFFB9C4BE),
    ready: Color(0xFF1F6B4F),
    readyContainer: Color(0xFFE7F1EC),
    onReadyContainer: Color(0xFF1F6B4F),
    near: Color(0xFF8A5A12),
    nearContainer: Color(0xFFFBEBD0),
    onNearContainer: Color(0xFF7A4D0B),
    over: Color(0xFFB42318),
    onOver: Color(0xFFFFFFFF),
    overContainer: Color(0xFFFBE4E1),
    onOverContainer: Color(0xFF8F1A11),
    segmentOn: Color(0xFFFFFFFF),
  );

  static const dark = SpecoColors(
    base: Color(0xFF121815),
    card: Color(0xFF1B2320),
    container: Color(0xFF26302B),
    high: Color(0xFF2D3833),
    sheet: Color(0xFF1B2320),
    bar: Color(0xFF1B2320),
    ink: Color(0xFFF1EFE9),
    inkMuted: Color(0xFFAEB6B0),
    outline: Color(0xFF7F8A83),
    hairline: Color(0xFF354039),
    primary: Color(0xFF7CCBA7),
    onPrimary: Color(0xFF06281A),
    primaryContainer: Color(0xFF1D4434),
    onPrimaryContainer: Color(0xFFBFE8D4),
    custom: Color(0xFFF1EFE9),
    onCustom: Color(0xFF1F2A24),
    customContainer: Color(0xFF35413B),
    onCustomContainer: Color(0xFFFFFFFF),
    onCustomContainerMuted: Color(0xFFC3CCC6),
    ready: Color(0xFF7CCBA7),
    readyContainer: Color(0xFF1D4434),
    onReadyContainer: Color(0xFFBFE8D4),
    near: Color(0xFFEBB765),
    nearContainer: Color(0xFF4C3510),
    onNearContainer: Color(0xFFFBE0B0),
    over: Color(0xFFFF9A8F),
    onOver: Color(0xFF4F0A04),
    overContainer: Color(0xFF5E1B14),
    onOverContainer: Color(0xFFFFD9D4),
    segmentOn: Color(0xFF4A5751),
  );

  @override
  SpecoColors copyWith() => this;

  @override
  SpecoColors lerp(SpecoColors? other, double t) {
    if (other == null) return this;
    return SpecoColors(
      base: Color.lerp(base, other.base, t)!,
      card: Color.lerp(card, other.card, t)!,
      container: Color.lerp(container, other.container, t)!,
      high: Color.lerp(high, other.high, t)!,
      sheet: Color.lerp(sheet, other.sheet, t)!,
      bar: Color.lerp(bar, other.bar, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      onPrimaryContainer: Color.lerp(
        onPrimaryContainer,
        other.onPrimaryContainer,
        t,
      )!,
      custom: Color.lerp(custom, other.custom, t)!,
      onCustom: Color.lerp(onCustom, other.onCustom, t)!,
      customContainer: Color.lerp(customContainer, other.customContainer, t)!,
      onCustomContainer: Color.lerp(
        onCustomContainer,
        other.onCustomContainer,
        t,
      )!,
      onCustomContainerMuted: Color.lerp(
        onCustomContainerMuted,
        other.onCustomContainerMuted,
        t,
      )!,
      ready: Color.lerp(ready, other.ready, t)!,
      readyContainer: Color.lerp(readyContainer, other.readyContainer, t)!,
      onReadyContainer: Color.lerp(
        onReadyContainer,
        other.onReadyContainer,
        t,
      )!,
      near: Color.lerp(near, other.near, t)!,
      nearContainer: Color.lerp(nearContainer, other.nearContainer, t)!,
      onNearContainer: Color.lerp(onNearContainer, other.onNearContainer, t)!,
      over: Color.lerp(over, other.over, t)!,
      onOver: Color.lerp(onOver, other.onOver, t)!,
      overContainer: Color.lerp(overContainer, other.overContainer, t)!,
      onOverContainer: Color.lerp(onOverContainer, other.onOverContainer, t)!,
      segmentOn: Color.lerp(segmentOn, other.segmentOn, t)!,
    );
  }
}
