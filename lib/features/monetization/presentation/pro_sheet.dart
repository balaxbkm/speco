import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/components.dart';
import '../application/monetization_service.dart';

Future<void> showProSheet(BuildContext context, {bool limit = false}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (limit)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  context.l10n.limitReached(AdConfig.freePresetLimit),
                  style: SpecoText.section,
                ),
              ),
            const ProCard(),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.notNow),
            ),
          ],
        ),
      ),
    );

/// Ink card with every purchase state. The price only ever comes from the
/// store.
class ProCard extends ConsumerStatefulWidget {
  const ProCard({super.key});
  @override
  ConsumerState<ProCard> createState() => _ProCardState();
}

class _ProCardState extends ConsumerState<ProCard> {
  bool _storeDown = false, _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(monetizationProvider.notifier).loadPrice());
  }

  Future<void> _buy() async {
    setState(() => _busy = true);
    final ok = await ref.read(monetizationProvider.notifier).buy();
    if (mounted) {
      setState(() {
        _busy = false;
        _storeDown = !ok;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(monetizationProvider);
    final c = context.colors, l = context.l10n;
    final note = switch (m) {
      _ when m.isPro => null,
      _ when _storeDown => l.storeDown,
      _ when m.purchaseFailed => l.purchaseFailed,
      _ => null,
    };
    return SpecoCard(
      color: c.customContainer,
      radius: Corner.hero,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.proName,
            style: SpecoText.small.copyWith(color: c.onCustomContainerMuted),
          ),
          Text(
            m.isPro ? l.owned : l.removeAdsForever,
            style: SpecoText.headline.copyWith(
              fontSize: 21,
              letterSpacing: -.3,
              color: c.onCustomContainer,
            ),
          ),
          if (!m.isPro) ...[
            const SizedBox(height: 2),
            Text(
              l.proBody,
              style: SpecoText.small.copyWith(color: c.onCustomContainerMuted),
            ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    note,
                    style: SpecoText.small.copyWith(color: c.onCustomContainer),
                  ),
                ),
              ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: c.onCustomContainer,
                foregroundColor: c.customContainer,
                disabledBackgroundColor: c.onCustomContainerMuted,
                disabledForegroundColor: c.customContainer,
              ),
              onPressed: _busy || m.status == ProStatus.pending ? null : _buy,
              child: Text(
                m.status == ProStatus.pending
                    ? l.pending
                    : m.price == null
                    ? l.buyNoPrice
                    : l.buy(m.price!),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
