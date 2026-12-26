import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/card_expand.dart';
import '../../widgets/grouped.dart';
import '../../widgets/money.dart';
import '../../widgets/spring_card.dart';
import 'cover_logic.dart';
import 'insurance_form_screen.dart';
import '../../design/dates.dart';
import 'road_tax_form_screen.dart';

/// The current insurance policy in detail, Renew, and past policies.
class InsuranceScreen extends ConsumerWidget {
  const InsuranceScreen({super.key, required this.vehicleId});
  final int vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(insurancesProvider(vehicleId));
    final c = all.value == null ? null : currentInsurance(all.value!);
    final roadTax = currentRoadTax(
      ref.watch(roadTaxesProvider(vehicleId)).value ?? const [],
    );
    final now = DateTime.now();
    return _CoverScaffold(
      title: 'Insurance',
      async: all,
      body: (List<Insurance> list) {
        if (c == null) {
          return _Empty(
            what: 'insurance',
            addRoute: '/insurance/new?vehicle=$vehicleId',
          );
        }
        final past = [
          for (final i in list)
            if (i.id != c.id) i,
        ]..sort((a, b) => b.expiryDate.compareTo(a.expiryDate));
        return _CoverDetail(
          label: 'Insurance',
          note: c.provider,
          start: c.startDate,
          expiry: c.expiryDate,
          now: now,
          details: [
            ('Cover', insuranceTypeLabel(c.insuranceType)),
            ('Insurer', c.provider),
            ('Policy number', c.policyNumber),
            ('On the policy', c.vehicleDetails),
            (
              'Premium',
              c.premium == null ? null : moneyOf(context).text(c.premium!),
            ),
            if (c.status != InsuranceStatus.active)
              ('Status', insuranceStatusLabel(c.status)),
          ],
          notes: c.notes,
          editRoute: '/insurance/${c.id}/edit?vehicle=$vehicleId',
          renewRoute: '/insurance/new?vehicle=$vehicleId&renew=1',
          // Home shows the two as one, and opens this page.
          roadTaxRoute:
              roadTax != null &&
                  daysUntil(roadTax.expiryDate, c.expiryDate) == 0
              ? '/road-tax?vehicle=$vehicleId'
              : null,
          pastLabel: 'Past policies',
          past: [
            for (final p in past)
              _Past(
                title: [
                  insuranceTypeLabel(p.insuranceType),
                  ?p.provider,
                ].join(' · '),
                subtitle:
                    '${fmtDate.format(p.startDate)} – '
                    '${fmtDate.format(p.expiryDate)}',
                value: p.premium == null
                    ? ''
                    : moneyOf(context).text(p.premium!),
                route: '/insurance/${p.id}/edit?vehicle=$vehicleId',
              ),
          ],
        );
      },
    );
  }
}

/// The current road tax in detail, Renew, and past road tax.
class RoadTaxScreen extends ConsumerWidget {
  const RoadTaxScreen({super.key, required this.vehicleId});
  final int vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(roadTaxesProvider(vehicleId));
    final c = all.value == null ? null : currentRoadTax(all.value!);
    final now = DateTime.now();
    return _CoverScaffold(
      title: 'Road tax',
      async: all,
      body: (List<RoadTax> list) {
        if (c == null) {
          return _Empty(
            what: 'road tax',
            addRoute: '/road-tax/new?vehicle=$vehicleId',
          );
        }
        final past = [
          for (final r in list)
            if (r.id != c.id) r,
        ]..sort((a, b) => b.expiryDate.compareTo(a.expiryDate));
        return _CoverDetail(
          label: 'Road tax',
          note: null,
          // Road tax runs for a year; only its end is recorded.
          start: addMonths(c.expiryDate, -12),
          expiry: c.expiryDate,
          now: now,
          details: [
            ('Type', roadTaxTypeLabel(c.roadTaxType)),
            ('Receipt number', c.receiptNumber),
            (
              'Paid',
              c.amount == null ? null : moneyOf(context).text(c.amount!),
            ),
          ],
          notes: c.notes,
          editRoute: '/road-tax/${c.id}/edit?vehicle=$vehicleId',
          renewRoute: '/road-tax/new?vehicle=$vehicleId&renew=1',
          pastLabel: 'Past road tax',
          past: [
            for (final p in past)
              _Past(
                title: roadTaxTypeLabel(p.roadTaxType),
                subtitle: 'Until ${fmtDate.format(p.expiryDate)}',
                value: p.amount == null ? '' : moneyOf(context).text(p.amount!),
                route: '/road-tax/${p.id}/edit?vehicle=$vehicleId',
              ),
          ],
        );
      },
    );
  }
}

/// Where the first card sits on a page opened from a Home card, so that card
/// can be lined up with it as it opens.
Offset coverHeaderOffset(MediaQueryData media) =>
    Offset(20, media.padding.top + kToolbarHeight + 4);

class _CoverScaffold<T> extends StatelessWidget {
  const _CoverScaffold({
    required this.title,
    required this.async,
    required this.body,
  });
  final String title;
  final AsyncValue<List<T>> async;
  final Widget Function(List<T>) body;

  @override
  Widget build(BuildContext context) => GlassScaffold(
    title: title,
    body: switch (async) {
      AsyncData(:final value) => body(value),
      AsyncError(:final error) => Center(child: Text("Couldn't load: $error")),
      _ => const Center(child: CircularProgressIndicator()),
    },
  );
}

class _Past {
  const _Past({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.route,
  });
  final String title;
  final String subtitle;
  final String value;
  final String route;
}

class _CoverDetail extends StatelessWidget {
  const _CoverDetail({
    required this.label,
    required this.note,
    required this.start,
    required this.expiry,
    required this.now,
    required this.details,
    required this.notes,
    required this.editRoute,
    required this.renewRoute,
    required this.pastLabel,
    required this.past,
    this.roadTaxRoute,
  });

  /// What the cover is, as in the page's title.
  final String label;
  final String? note;
  final DateTime start;
  final DateTime expiry;
  final DateTime now;
  final List<(String, String?)> details;
  final String? notes;

  /// Corrects this record; [renewRoute] starts the next one.
  final String editRoute;
  final String renewRoute;

  /// The road tax ending on the same day, if any.
  final String? roadTaxRoute;
  final String pastLabel;
  final List<_Past> past;

  @override
  Widget build(BuildContext context) {
    final colors = MilewardColors.of(context);
    final text = Theme.of(context).textTheme;
    final days = daysUntil(expiry, now);
    final expired = days < 0;
    final progress = termProgress(start, expiry, now);
    final soon = !expired && days <= kExpiringSoonDays;
    final status = expired
        ? colors.danger
        : (soon ? colors.caution : colors.ok);
    final shown = [
      for (final (label, value) in details)
        if (value != null && value.trim().isNotEmpty) (label, value),
    ];

    return PullToClose(
      builder: (context, physics, controller) => ListView(
        controller: controller,
        physics: physics,
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          BentoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The title above already names the page.
                CardLabel(expired ? 'Status' : 'Ends in', dot: status),
                const SizedBox(height: 14),
                if (expired)
                  Text(
                    'Expired',
                    style: text.titleLarge?.copyWith(
                      color: colors.danger,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  BigFigure(
                    '$days',
                    unit: days == 1 ? 'day' : 'days',
                    size: 32,
                  ),
                const SizedBox(height: 4),
                Text(
                  [?note, fmtDayMonth.format(expiry)].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
                const SizedBox(height: 18),
                Semantics(
                  label: '${(progress * 100).round()}% of the term gone',
                  excludeSemantics: true,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      color: status,
                      backgroundColor: colors.separator,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        fmtDate.format(start),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        fmtDate.format(expiry),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PageAction(
            icon: Icons.autorenew_rounded,
            label: 'Renew ${label.toLowerCase()}',
            path: renewRoute,
          ),
          if (roadTaxRoute != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: BentoCard(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: BentoListRow(
                  title: 'Road tax',
                  subtitle: 'Ends on the same day',
                  value: 'View',
                  onTap: () => context.push(roadTaxRoute!),
                ),
              ),
            ),
          // Edit sits with the details it changes, away from Renew.
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Row(
              children: [
                const Expanded(child: SectionLabel('Details')),
                LaunchSource(
                  fill: groundBehindCards(context),
                  bare: true,
                  builder: (context, origin) => TextButton(
                    onPressed: () {
                      CardLaunch.mark(origin);
                      context.push(editRoute);
                    },
                    child: Text(
                      'Edit',
                      semanticsLabel: 'Edit ${label.toLowerCase()}',
                    ),
                  ),
                ),
              ],
            ),
          ),
          BentoCard(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                for (final (i, (label, value)) in shown.indexed)
                  _DetailRow(label: label, value: value, divider: i > 0),
                if (notes != null && notes!.trim().isNotEmpty)
                  BentoListRow(
                    title: 'Notes',
                    subtitle: notes!.trim(),
                    divider: shown.isNotEmpty,
                  ),
              ],
            ),
          ),
          if (past.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 26, 4, 8),
              child: SectionLabel(pastLabel),
            ),
            BentoCard(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  for (final (i, p) in past.indexed)
                    BentoListRow(
                      key: ValueKey(p.route),
                      title: p.title,
                      subtitle: p.subtitle,
                      value: p.value,
                      muted: true,
                      divider: i > 0,
                      onTap: () => context.push(p.route),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Label on the left in grey, value on the right.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.divider,
  });
  final String label;
  final String value;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = MilewardColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? Border(top: BorderSide(color: colors.separator, width: 0.5))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: text.bodyLarge?.copyWith(color: colors.secondaryLabel),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: text.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.what, required this.addRoute});
  final String what;
  final String addRoute;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        BentoCard(
          onTap: () => context.push(addRoute),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No $what tracked yet', style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Add it to get a reminder before it ends.',
                style: text.bodySmall?.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
