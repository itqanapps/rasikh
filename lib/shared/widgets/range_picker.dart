import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../format/formatters.dart';
import '../format/ranges.dart';
import 'directional_chevron.dart';
import 'number_stepper.dart';
import 'quran_text.dart';
import 'segmented_control.dart';
import 'surah_picker.dart';

/// How a range is entered.
enum RangeUnit { ayahs, pages }

/// Picks a range of ayahs: a surah with its first and last ayah, or a span
/// of mushaf pages.
///
/// With a [suggested] range it offers quick choices (as suggested, half of
/// it, a bit more). Reports every change through [onChanged].
class RangePicker extends ConsumerStatefulWidget {
  const RangePicker({
    super.key,
    required this.initial,
    this.suggested,
    required this.onChanged,
    this.layout = madaniLayout,
  });

  final AyahRange initial;
  final AyahRange? suggested;
  final ValueChanged<AyahRange> onChanged;
  final MushafLayout layout;

  @override
  ConsumerState<RangePicker> createState() => _RangePickerState();
}

class _RangePickerState extends ConsumerState<RangePicker> {
  late RangeUnit _unit;
  late int _surah;
  late int _fromAyah;
  late int _toAyah;
  late int _fromPage;
  late int _toPage;

  MushafLayout get _layout => widget.layout;

  @override
  void initState() {
    super.initState();
    _load(widget.initial);
  }

  /// Fills both entry modes from [range]; [unit] defaults to ayahs when the
  /// range lies in one surah, else pages.
  void _load(AyahRange range, {RangeUnit? unit}) {
    final from = AyahRef.fromIndex(range.start);
    final to = AyahRef.fromIndex(range.end);
    final oneSurah = from.surah == to.surah;
    _surah = from.surah;
    _fromAyah = from.ayah;
    _toAyah = oneSurah ? to.ayah : Quran.surah(from.surah).ayahCount;
    _fromPage = _layout.pageOf(range.start);
    _toPage = _layout.pageOf(range.end);
    _unit = unit ?? (oneSurah ? RangeUnit.ayahs : RangeUnit.pages);
  }

  AyahRange get _value => switch (_unit) {
    RangeUnit.ayahs => AyahRange(
      AyahRef(_surah, _fromAyah).index,
      AyahRef(_surah, _toAyah).index,
    ),
    RangeUnit.pages => AyahRange(
      _layout.pageRange(_fromPage).start,
      _layout.pageRange(_toPage).end,
    ),
  };

  void _update(VoidCallback change) {
    setState(change);
    widget.onChanged(_value);
  }

  void _half() {
    final s = widget.suggested!;
    _update(() => _load(AyahRange(s.start, s.start + (s.length + 1) ~/ 2 - 1)));
  }

  void _more() {
    final s = widget.suggested!;
    _update(() {
      if (_unit == RangeUnit.pages) {
        _toPage = (_toPage + 1).clamp(_fromPage, _layout.pageCount);
      } else {
        final extra = math.max(1, (s.length * 0.4).ceil());
        _toAyah = (_toAyah + extra).clamp(
          _fromAyah,
          Quran.surah(_surah).ayahCount,
        );
      }
    });
  }

  Future<void> _pickSurah() async {
    final surah = await showSurahPicker(context, selected: _surah);
    if (surah == null || !mounted) return;
    _update(() {
      _surah = surah;
      _fromAyah = 1;
      _toAyah = Quran.surah(surah).ayahCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.rangeFormatter(context);
    final c = context.colors;
    final ayahs = _unit == RangeUnit.ayahs;
    final value = _value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedControl<RangeUnit>(
          segments: [
            Segment(RangeUnit.ayahs, l10n.rangeByAyahs),
            Segment(RangeUnit.pages, l10n.rangeByPages),
          ],
          selected: _unit,
          onChanged: (unit) => _update(() => _load(value, unit: unit)),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (ayahs) ...[
          _SurahButton(surah: _surah, onTap: _pickSurah),
          const SizedBox(height: AppSpacing.md),
        ],
        NumberStepperPair(
          first: NumberStepper(
            label: ayahs ? l10n.rangeFromAyah : l10n.rangeFromPage,
            value: ayahs ? _fromAyah : _fromPage,
            min: 1,
            max: ayahs ? _toAyah : _toPage,
            onChanged: (v) =>
                _update(() => ayahs ? _fromAyah = v : _fromPage = v),
          ),
          second: NumberStepper(
            label: ayahs ? l10n.rangeToAyah : l10n.rangeToPage,
            value: ayahs ? _toAyah : _toPage,
            min: ayahs ? _fromAyah : _fromPage,
            max: ayahs ? Quran.surah(_surah).ayahCount : _layout.pageCount,
            onChanged: (v) => _update(() => ayahs ? _toAyah = v : _toPage = v),
          ),
        ),
        if (widget.suggested != null) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ActionChip(
                label: Text(l10n.rangeAsSuggested),
                onPressed: () => _update(() => _load(widget.suggested!)),
              ),
              ActionChip(label: Text(l10n.rangeHalf), onPressed: _half),
              ActionChip(label: Text(l10n.rangeMore), onPressed: _more),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: c.primarySoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: QuranText(
                  ayahs ? fmt.range(value) : fmt.pages(RangeSet.single(value)),
                  fontSize: 20,
                  bold: true,
                  color: c.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                ayahs
                    ? fmt.ayahCount(value.length)
                    : fmt.pageCount((_toPage - _fromPage + 1).toDouble()),
                style: TextStyle(fontSize: 13, color: c.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SurahButton extends StatelessWidget {
  const _SurahButton({required this.surah, required this.onTap});

  final int surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context).rangeSurah,
                  style: TextStyle(fontSize: 13, color: c.muted),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: QuranText(
                    AppLocalizations.of(context).surahName(surah),
                    fontSize: 20,
                    bold: true,
                    maxLines: 1,
                    // At the end side, next to the chevron.
                    textAlign: Directionality.of(context) == TextDirection.rtl
                        ? TextAlign.left
                        : TextAlign.right,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                DirectionalChevron(color: c.muted, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
