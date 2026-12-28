import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ai/ai_client.dart';
import '../../ai/analysis.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/analysis_state.dart';
import '../../state/app_state.dart';
import '../icons.dart';
import '../kit.dart';
import '../log_drink.dart';
import '../plus/paywall_screen.dart';
import '../ruler.dart';
import '../theme.dart';
import '../widgets/aurora.dart';
import 'ai_access.dart';

/// Finds out how much a glass or bottle holds from a photo of it.
Future<void> showMeasureSheet(BuildContext context) async {
  if (!await mayAskAi(context, AiFeature.measure) || !context.mounted) return;
  final result = await openSheet<_Result>(
    context,
    (_) => const _MeasureSheet(),
  );
  if (result == null || !context.mounted) return;
  if (result.paywall) return openPaywall(context);
  if (result.log) {
    await logDrink(context, result.ml);
  } else {
    final state = context.read<AppState>();
    final text = AppLocalizations.of(context)
        .cupSaved(volumeOf(context)(result.ml));
    await state.updateSettings(state.settings.copyWith(cupMl: result.ml));
    if (context.mounted) showNote(context, text);
  }
}

typedef _Result = ({int ml, bool log, bool paywall});

class _MeasureSheet extends StatefulWidget {
  const _MeasureSheet();

  @override
  State<_MeasureSheet> createState() => _MeasureSheetState();
}

class _MeasureSheetState extends State<_MeasureSheet> {
  Uint8List? _photo;
  Measurement? _found;
  String? _problem;
  bool _busy = false;
  int _ml = defaultCupMl;

  Future<void> _pick(ImageSource source) async {
    final l10n = AppLocalizations.of(context);
    final state = context.read<AnalysisState>();
    final lang = context.lang;
    XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 82,
        requestFullMetadata: false,
      );
    } on Exception catch (e) {
      debugPrint('Picker: $e');
      if (mounted) setState(() => _problem = l10n.photoFailed);
      return;
    }
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photo = bytes;
      _busy = true;
      _problem = null;
      _found = null;
    });
    try {
      final result = await state.measure(bytes, lang);
      if (!mounted) return;
      setState(() {
        if (result.found) {
          _found = result;
          _ml = (result.ml / 10).round() * 10;
        } else {
          _problem = l10n.measureNotFound;
        }
      });
    } on AiException catch (e) {
      if (!mounted) return;
      if (e.failure == AiFailure.freeUsedUp) {
        Navigator.pop<_Result>(context, (ml: 0, log: false, paywall: true));
        return;
      }
      setState(
        () => _problem = e.failure == AiFailure.unavailable
            ? l10n.measureUnavailable
            : failureText(l10n, e.failure).split('. ').first,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final volume = volumeOf(context);
    final photo = _photo;
    final found = _found;
    return Column(
      children: [
        SheetHeader(
          found == null ? l10n.measureTitle : found.container,
          body: found == null ? l10n.measureHow : found.note,
        ),
        const SizedBox(height: 20),
        if (photo != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              alignment: Alignment.bottomLeft,
              children: [
                Image.memory(
                  photo,
                  height: found == null ? 260 : 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                if (_busy)
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: LinearProgressIndicator(minHeight: 5),
                  ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xB3070C18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: AiTag(label: _busy ? l10n.measureWorking : null),
                  ),
                ),
              ],
            ),
          ),
        if (_problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              _problem!,
              textAlign: TextAlign.center,
              style: geist(15, 500, color: c.warning, height: 1.4),
            ),
          ),
        if (found != null) ...[
          const SizedBox(height: 18),
          Text.rich(
            TextSpan(
              text: volume.number(_ml),
              style: geist(60, 600, color: c.ink, height: 1, tabular: true),
              children: [
                TextSpan(
                  text: ' ${volume.suffix}',
                  style: geist(22, 500, color: c.muted),
                ),
              ],
            ),
          ),
          if (!found.sure)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.measureUnsure,
                style: geist(14, 500, color: c.warning),
              ),
            ),
          const SizedBox(height: 14),
          Ruler(
            value: _ml.toDouble(),
            min: minCupMl.toDouble(),
            max: maxCupMl.toDouble(),
            step: 10,
            label: volume.number,
            semanticValue: volume.call,
            onChanged: (v) => setState(() => _ml = v.round()),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            icon: AppIcons.glassWater,
            label: l10n.saveAsCup,
            onTap: () => Navigator.pop<_Result>(context, (
              ml: _ml,
              log: false,
              paywall: false,
            )),
          ),
          const SizedBox(height: 8),
          SoftButton(
            icon: AppIcons.plus,
            label: l10n.addAmount(volume(_ml)),
            expand: true,
            onTap: () => Navigator.pop<_Result>(context, (
              ml: _ml,
              log: true,
              paywall: false,
            )),
          ),
        ] else if (!_busy) ...[
          const SizedBox(height: 18),
          PrimaryButton(
            icon: AppIcons.camera,
            label: l10n.takePhoto,
            onTap: () => _pick(ImageSource.camera),
          ),
          const SizedBox(height: 8),
          SoftButton(
            icon: AppIcons.image,
            label: l10n.fromGallery,
            expand: true,
            onTap: () => _pick(ImageSource.gallery),
          ),
          if (freeUseText(context, AiFeature.measure) case final text?)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: geist(14, 400, color: c.muted),
              ),
            ),
        ],
      ],
    );
  }
}
