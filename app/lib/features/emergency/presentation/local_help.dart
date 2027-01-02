import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/net/website.dart';
import '../../../l10n/app_localizations.dart';
import '../../ports/data/port_directory.dart';
import '../../ports/presentation/port_choice.dart';
import '../../../core/storage/text_store.dart';
import '../data/dialer.dart';
import '../data/emergency_lines.dart';

class LocalHelp extends StatefulWidget {
  const LocalHelp({super.key, this.dial = openDialer});
  final Dialer dial;

  @override
  State<LocalHelp> createState() => _LocalHelpState();
}

class _LocalHelpState extends State<LocalHelp> {
  static const _channel = MethodChannel('portwise/emergency');
  late final AppLifecycleListener _life;
  String? _code;
  final _port = PortChoice(PreferencesTextStore(PortChoice.key));
  bool _manual = false;
  bool _playing = false;
  bool _failed = false;
  bool _noDialer = false;
  int _sequence = 0;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onInactive: _quiet, onResume: _country);
    _country();
  }

  Future<void> _country() async {
    if (_manual) return;
    String? code;
    try {
      code = (await _channel.invokeMethod<String>('country'))?.toUpperCase();
    } on PlatformException {
      // Manual search is always available, even with no SIM or network.
    } on MissingPluginException {
      // Other platforms have no Android radio.
    }
    if (mounted && !_manual) setState(() => _code = code);
  }

  Future<void> _sound(bool on) async {
    final seq = ++_sequence;
    if (mounted) {
      setState(() {
        _playing = on;
        _failed = false;
      });
    }
    var ok = false;
    try {
      ok = await _channel.invokeMethod<bool>('sound', on) == true;
    } catch (_) {
      // Report unsupported or muted output to the user.
    }
    if (!ok && mounted && seq == _sequence) {
      setState(() {
        _playing = false;
        _failed = true;
      });
    }
  }

  void _quiet() {
    if (_playing) unawaited(_sound(false));
  }

  @override
  void dispose() {
    _life.dispose();
    _port.dispose();
    if (_playing) {
      unawaited(
        _channel
            .invokeMethod<bool>('sound', false)
            .catchError((Object _) => false),
      );
    }
    super.dispose();
  }

  Future<void> _choose() async {
    _quiet();
    final l = AppLocalizations.of(context);
    var filter = '';
    final codes = emergencyRegions.keys.toList()
      ..sort((a, b) => emergencyRegions[a]!.compareTo(emergencyRegions[b]!));
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final countries = filter.isEmpty
              ? const <String>{}
              : {for (final port in searchPorts(filter)) port.countryCode};
          final matches = codes
              .where(
                (id) =>
                    '$id ${emergencyRegions[id]!}'.toLowerCase().contains(
                      filter,
                    ) ||
                    (id == 'IN' && 'भारत इंडिया الهند'.contains(filter)) ||
                    countries.contains(id),
              )
              .toList();
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: l.sosLookup,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (value) =>
                      update(() => filter = value.trim().toLowerCase()),
                ),
                if (matches.isEmpty) Text(l.sosNoLine),
                Expanded(
                  child: ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (context, index) {
                      final id = matches[index];
                      return ListTile(
                        title: Text(emergencyRegions[id]!),
                        trailing: Text(id),
                        onTap: () => Navigator.pop(context, id),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    if (mounted && code != null) {
      setState(() {
        _manual = true;
        _code = code;
        _noDialer = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final entry = emergencyLines[_code];
    final colors = Theme.of(context).colorScheme;
    final source = entry == null ? null : emergencySource(entry);
    final name = emergencyRegions[_code];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _choose,
              icon: Icon(entry == null ? Icons.public : Icons.expand_more),
              label: Text(name ?? l.sosLookup),
            ),
            Text(
              name == null
                  ? l.sosCountry
                  : entry == null
                  ? l.sosNoLine
                  : l.sosConfirm,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (entry == null || _code == 'IQ' || _code == 'IQ-KR')
              ListenableBuilder(
                listenable: _port,
                builder: (context, _) {
                  final port = _port.value;
                  final region = _code == 'IQ'
                      ? 'IQ-KR'
                      : _code == 'IQ-KR'
                      ? 'IQ'
                      : port?.countryCode;
                  if (region == null ||
                      region == _code ||
                      !emergencyRegions.containsKey(region)) {
                    return const SizedBox.shrink();
                  }
                  return OutlinedButton(
                    onPressed: () => setState(() {
                      _manual = true;
                      _code = region;
                      _noDialer = false;
                    }),
                    child: Text(
                      region.startsWith('IQ')
                          ? emergencyRegions[region]!
                          : '${port!.name} · ${emergencyRegions[region]}',
                    ),
                  );
                },
              ),
            if (entry != null) ...[
              if (_code == 'TN') Text(l.sosTunisia),
              if (_code == 'GN') Text(l.sosGuinea),
              if (_code == 'SA') Text(l.sosSaudi),
              for (final (icon, label, number) in [
                (Icons.local_police_outlined, l.sosPolice, entry.police),
                (
                  Icons.medical_services_outlined,
                  l.sosAmbulance,
                  entry.ambulance,
                ),
                (Icons.local_fire_department_outlined, l.sosFire, entry.fire),
              ])
                if (number != null)
                  FilledButton(
                    onPressed: () async {
                      _quiet();
                      final ok = await widget.dial(number);
                      if (mounted) setState(() => _noDialer = !ok);
                    },
                    child: Row(
                      children: [
                        Icon(icon),
                        const SizedBox(width: 10),
                        Expanded(child: Text(label)),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              number,
                              textDirection: TextDirection.ltr,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.call_outlined, size: 18),
                      ],
                    ),
                  )
                else
                  Text('$label · ${l.sosNoLine}'),
              if (_noDialer) Text(l.sosNoDialer),
            ],
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.error,
                  foregroundColor: colors.onError,
                ),
                icon: Icon(
                  _playing
                      ? Icons.stop_circle_outlined
                      : Icons.campaign_outlined,
                ),
                label: Text(_playing ? l.sosStop : l.sosSiren),
                onPressed: () => _sound(!_playing),
              ),
              Text(
                _failed ? l.sosSilent : l.sosSound,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (source != null)
              TextButton(
                onPressed: () {
                  _quiet();
                  openWebsite(source);
                },
                child: Text('${l.source} · ${source.host} · 2027-01-02'),
              ),
            if (_code == 'LK')
              TextButton(
                onPressed: () => openWebsite(
                  Uri.https(
                    'www.gov.uk',
                    '/foreign-travel-advice/sri-lanka/health',
                  ),
                ),
                child: Text('${l.sosAmbulance} · GOV.UK'),
              ),
          ],
        ),
      ),
    );
  }
}
