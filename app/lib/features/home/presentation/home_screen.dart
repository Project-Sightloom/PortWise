import 'package:material_ui/material_ui.dart';

import '../../../core/data/local_read_result.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/theme_selector.dart';
import '../data/empty_port_local_store.dart';
import '../data/port_repository.dart';
import '../domain/port_summary.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.repository = const PortRepository(EmptyPortLocalStore()),
  });

  final PortRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<LocalReadResult<PortSummary>> _port;

  @override
  void initState() {
    super.initState();
    _port = widget.repository.readSelectedPort();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('PortWise'), actions: const [ThemeSelector(), SosButton()]),
    body: ReadingBody(
        child: FutureBuilder<LocalReadResult<PortSummary>>(
          future: _port,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Text('Reading local port information…');
            }
            final result = snapshot.data;
            if (result is LocalData<PortSummary>) {
              return Text(
                '${result.value.name}\nSource: ${result.source}\nVerified: ${result.verifiedAt.toUtc().toIso8601String()}',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Port information is unavailable. No verified port data is loaded.',
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _port = widget.repository.readSelectedPort();
                  }),
                  child: const Text('Retry local read'),
                ),
              ],
            );
          },
        ),
    ),
  );
}
