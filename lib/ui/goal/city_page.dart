import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/places.dart';
import '../../l10n/app_localizations.dart';
import '../../state/weather_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../theme.dart';

/// Whose weather raises the goal.
class CityPage extends StatefulWidget {
  const CityPage({super.key});

  @override
  State<CityPage> createState() => _CityPageState();
}

class _CityPageState extends State<CityPage> {
  String _search = '';

  /// "istanbul" finds "İstanbul", "sanli" finds "Şanlıurfa".
  static String _plain(String s) {
    const from = 'çğışöüâéãó';
    const to = 'cgisouaeao';
    var text = s.replaceAll('İ', 'i').replaceAll('I', 'i').toLowerCase();
    for (var i = 0; i < from.length; i++) {
      text = text.replaceAll(from[i], to[i]);
    }
    return text;
  }

  void _choose(Place place) {
    context.read<WeatherState>().choose(place);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final lang = l10n.localeName;
    final chosen = context.watch<WeatherState>().place;
    final search = _plain(_search.trim());
    final found = [
      for (final p in places)
        if (_plain(p.name.tr).contains(search) ||
            _plain(p.name.en).contains(search))
          p,
    ];
    Widget? tick(bool on) =>
        on ? Icon(AppIcons.check, size: 20, color: c.accent) : null;
    return SubPage(
      title: l10n.heatCity,
      children: [
        TextField(
          textInputAction: TextInputAction.search,
          style: geist(17, 500, color: c.ink),
          decoration: InputDecoration(
            hintText: l10n.searchCity,
            fillColor: c.card,
            prefixIcon: Icon(AppIcons.search, size: 20, color: c.muted),
          ),
          onChanged: (v) => setState(() => _search = v),
        ),
        const SizedBox(height: 12),
        if (search.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              l10n.heatCityBody,
              style: geist(14, 400, color: c.muted),
            ),
          ),
        ],
        if (found.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              l10n.noCity,
              textAlign: TextAlign.center,
              style: geist(15, 400, color: c.muted),
            ),
          )
        else
          RowsCard(
            children: [
              for (final p in found)
                ListRow(
                  title: p.name.of(lang),
                  trailing: tick(p == chosen) ?? const SizedBox.shrink(),
                  onTap: () => _choose(p),
                ),
            ],
          ),
      ],
    );
  }
}
