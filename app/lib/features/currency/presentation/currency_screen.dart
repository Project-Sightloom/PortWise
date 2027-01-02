import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/data_credit.dart';
import '../../../shared/widgets/data_missing.dart';
import '../../../shared/widgets/live_builder.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../data/rate_data.dart';
import '../domain/rate_table.dart';
import 'rate_lines.dart';

/// A converter that works both ways and, once rates are saved, offline.
class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({
    super.key,
    required this.from,
    required this.to,
    this.data,
  });

  final String from;
  final String to;
  final RateData? data;

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  late String _from = widget.from;

  /// Two different currencies to begin with.
  late String _to = widget.to != widget.from
      ? widget.to
      : widget.from == 'USD'
      ? 'INR'
      : 'USD';
  String _amount = '';

  void _swap() => setState(() {
    final from = _from;
    _from = _to;
    _to = from;
  });

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      body: ReadingBody(
        title: labels.curTitle,
        actions: const [SosButton()],
        child: LiveBuilder<String, RateTable>(
          data: widget.data ?? rateData,
          query: rateQuery,
          builder: (context, state, refresh) => state.reading == null
              ? DataMissing(
                  title: labels.curTitle,
                  state: state,
                  onRetry: refresh,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._form(labels, state.reading!.value),
                    DataCredit(
                      reading: state.reading!,
                      stale: state.stale,
                      busy: state.busy,
                      onRefresh: refresh,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  List<Widget> _form(AppLocalizations labels, RateTable rates) {
    final text = Theme.of(context).textTheme;
    final minor = parseAmount(_amount, _from);
    final result = minor == null ? null : rates.convert(minor, _from, _to);
    final known = rates.has(_from) && rates.has(_to);
    const gap = SizedBox(height: AppSpacing.section);
    return [
      TextField(
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        maxLength: 15,
        decoration: InputDecoration(
          labelText: labels.curAmount,
          errorText: _amount.trim().isNotEmpty && minor == null
              ? labels.tripBadAmount
              : null,
        ),
        onChanged: (value) => setState(() => _amount = value),
      ),
      _picker(labels.curFrom, _from, (value) => _from = value),
      Align(
        child: IconButton(
          tooltip: labels.trSwap,
          icon: const Icon(Icons.swap_vert),
          onPressed: _swap,
        ),
      ),
      _picker(labels.curTo, _to, (value) => _to = value),
      gap,
      if (!known)
        Text(labels.curNoRate)
      else ...[
        if (result != null)
          Semantics(
            liveRegion: true,
            child: Text(
              '≈ ${formatAmount(result, _to)}',
              textDirection: TextDirection.ltr,
              style: text.headlineMedium,
            ),
          )
        else if (minor != null)
          Text(labels.curTooLarge),
        RateLines(rates: rates, from: {_from}, to: _to),
      ],
      gap,
      Text(labels.curNote),
      Text(
        labels.curRateDate(
          MaterialLocalizations.of(context).formatMediumDate(rates.oldest),
        ),
      ),
    ];
  }

  Widget _picker(String label, String value, ValueChanged<String> onChanged) =>
      DropdownButtonFormField<String>(
        // Swapping changes the value from outside the field.
        key: ValueKey('$label $value'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final code in currencyDecimals.keys)
            DropdownMenuItem(value: code, child: Text(code)),
        ],
        onChanged: (code) {
          if (code != null) setState(() => onChanged(code));
        },
      );
}
