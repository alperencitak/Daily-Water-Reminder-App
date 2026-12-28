import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ai/period.dart' show clock;
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../modules/module.dart';
import '../../modules/module_data.dart';
import '../../modules/module_state.dart';
import '../../state/premium_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../plus/paywall_screen.dart';
import '../plus/plus_hint.dart';
import '../theme.dart';
import 'break_page.dart';

class VitaminsPage extends StatelessWidget {
  const VitaminsPage({super.key});

  Future<void> _edit(BuildContext context, [Vitamin? old]) =>
      openSheet<void>(context, (_) => _VitaminSheet(old));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = context.lang;
    final state = context.watch<ModuleState>();
    final all = state.data.vitamins;
    final taken = state.takenToday;
    final plus = context.select<PremiumState, bool>((p) => p.isPlus);
    final full = !plus && all.isNotEmpty;
    return SubPage(
      title: Module.vitamins.title.of(lang),
      bottom: PrimaryButton(
        icon: full ? AppIcons.lock : AppIcons.plus,
        label: l10n.vitaminAdd,
        onTap: () => full ? openPaywall(context) : _edit(context),
      ),
      children: [
        if (all.isEmpty)
          SurfaceCard(
            child: CardTitle(
              l10n.vitaminsEmpty,
              subtitle: l10n.vitaminsEmptyBody,
            ),
          )
        else ...[
          RowsCard(
            children: [
              for (final v in all)
                Row(
                  children: [
                    Pressable(
                      label: v.name,
                      selected: taken.contains(v.id),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        state.setTaken(v, !taken.contains(v.id));
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 14, 16, 14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: taken.contains(v.id)
                                ? Module.vitamins.color
                                : null,
                            border: taken.contains(v.id)
                                ? null
                                : Border.all(color: c.muted, width: 1.6),
                          ),
                          child: taken.contains(v.id)
                              ? const Icon(
                                  AppIcons.check,
                                  size: 17,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListRow(
                        title: v.name,
                        value: clock(v.minutes),
                        onTap: () => _edit(context, v),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          WeekCard(
            title: l10n.lastDays,
            color: Module.vitamins.color,
            values: [
              for (final d in lastDays(7))
                (state.data.taken[dayKey(d)]?.length ?? 0).toDouble(),
            ],
            format: (v) => l10n.takenCount(v.round()),
          ),
        ],
        if (full) ...[const SizedBox(height: 12), PlusHint(l10n.vitaminsMore)],
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
          child: Text(
            l10n.vitaminsNote,
            style: geist(14, 400, color: c.muted, height: 1.45),
          ),
        ),
      ],
    );
  }
}

class _VitaminSheet extends StatefulWidget {
  const _VitaminSheet(this.old);

  final Vitamin? old;

  @override
  State<_VitaminSheet> createState() => _VitaminSheetState();
}

class _VitaminSheetState extends State<_VitaminSheet> {
  late final _name = TextEditingController(text: widget.old?.name);
  late int _minutes = widget.old?.minutes ?? 9 * 60;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final state = context.read<ModuleState>();
    final old = widget.old;
    final name = _name.text.trim();
    return Column(
      children: [
        SheetHeader(old == null ? l10n.vitaminAdd : old.name),
        const SizedBox(height: 20),
        TextField(
          controller: _name,
          autofocus: old == null,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          style: geist(17, 500, color: c.ink),
          decoration: InputDecoration(
            hintText: l10n.vitaminHint,
            counterText: '',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 6),
        ListRow(
          icon: AppIcons.bell,
          title: l10n.remindAt,
          value: clock(_minutes),
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: _minutes ~/ 60,
                minute: _minutes % 60,
              ),
            );
            if (picked != null) {
              setState(() => _minutes = picked.hour * 60 + picked.minute);
            }
          },
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          label: l10n.save,
          onTap: name.isEmpty
              ? null
              : () {
                  state.saveVitamin(old, name, _minutes);
                  Navigator.pop(context);
                },
        ),
        if (old != null)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.danger),
            onPressed: () {
              state.removeVitamin(old);
              Navigator.pop(context);
            },
            child: Text(l10n.deleteLabel),
          ),
      ],
    );
  }
}
