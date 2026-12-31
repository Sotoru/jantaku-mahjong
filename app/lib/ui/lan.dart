import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/controller.dart';
import '../l10n/app_localizations.dart';
import '../net/discovery.dart';
import '../net/host_server.dart';
import 'table.dart';
import 'theme.dart';

/// Name and the last seat token per host survive restarts and page
/// reloads, so a dropped player gets their seat back.
final _prefs = SharedPreferencesAsync();
String _lastName = '';

Future<String?> _tokenFor(String host) => _prefs.getString('seat:$host');
Future<void> _saveToken(String host, String token) =>
    _prefs.setString('seat:$host', token);

Future<void> _openTable(BuildContext context) => Navigator.of(
  context,
).pushReplacement(MaterialPageRoute<void>(builder: (_) => const TableScreen()));

// --- hosting ---------------------------------------------------------------

class HostScreen extends ConsumerStatefulWidget {
  const HostScreen({super.key});

  @override
  ConsumerState<HostScreen> createState() => _HostScreenState();
}

class _HostScreenState extends ConsumerState<HostScreen> {
  final _name = TextEditingController(text: _lastName);
  final _code = TextEditingController();
  int? _timer;
  bool _open = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!HostServer.supported) {
      return Scaffold(
        appBar: AppBar(title: Text(l.hostGame)),
        body: Center(child: Text(l.hostOnlyNative)),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(_open ? l.lobby : l.hostGame)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Widths.page),
          child: _open ? _lobby(l) : _form(l),
        ),
      ),
    );
  }

  Widget _form(AppLocalizations l) => ListView(
    padding: const EdgeInsets.all(Space.lg),
    children: [
      SectionCard(
        title: l.lobby,
        padded: true,
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.yourName),
          ),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(labelText: l.roomCode),
          ),
        ],
      ),
      SectionCard(
        title: l.settingsGame,
        children: [
          ListTile(
            title: Text(l.turnTimer),
            trailing: DropdownButton<int?>(
              underline: const SizedBox.shrink(),
              borderRadius: BorderRadius.circular(Radii.md),
              value: _timer,
              items: [
                DropdownMenuItem(child: Text(l.timerOff)),
                for (final s in [5, 10, 15, 30])
                  DropdownMenuItem(value: s, child: Text(l.seconds(s))),
              ],
              onChanged: (v) => setState(() => _timer = v),
            ),
          ),
        ],
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.md),
          child: Text(_error!, style: const TextStyle(color: Palette.bad)),
        ),
      FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(Sizes.touch),
        ),
        onPressed: () async {
          final code = _code.text.trim();
          if (code.isNotEmpty && !RegExp(r'^\d{4}$').hasMatch(code)) {
            setState(() => _error = l.roomCode);
            return;
          }
          _lastName = _name.text.trim();
          try {
            await ref
                .read(gameProvider.notifier)
                .host(
                  code: code.isEmpty ? null : code,
                  turnSeconds: _timer,
                  name: _lastName.isEmpty ? null : _lastName,
                );
            setState(() => _open = true);
          } on Object catch (e) {
            setState(() => _error = '$e');
          }
        },
        child: Text(l.openRoom),
      ),
    ],
  );

  Widget _lobby(AppLocalizations l) {
    final snap = ref.watch(gameProvider);
    final game = ref.read(gameProvider.notifier);
    final server = game.server;
    if (snap?.phase == Phase.playing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openTable(context);
      });
    }
    final addr = server == null || server.addresses.isEmpty
        ? null
        : 'http://${server.addresses.first}:${server.port}/';
    final code = game.room?.config.code;
    final link = addr == null
        ? null
        : '$addr${code == null ? '#join' : '#code=$code'}';
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Text(l.joinHint),
        const SizedBox(height: Space.md),
        if (link != null)
          Center(
            child: Container(
              // Scanners need dark modules on pure white.
              color: Palette.qrPaper,
              padding: const EdgeInsets.all(Space.sm),
              child: QrImageView(data: link, size: 200),
            ),
          ),
        if (server != null)
          for (final a in server.addresses)
            Center(child: SelectableText('http://$a:${server.port}/')),
        if (code != null) Center(child: Text(l.codeLabel(code))),
        const Divider(),
        for (final (i, p) in (snap?.players ?? const <dynamic>[]).indexed)
          ListTile(
            leading: CircleAvatar(child: Text('${i + 1}')),
            title: Text(p.human ? p.name : l.seatEmpty),
            trailing: p.human && !p.connected ? Text(l.disconnected) : null,
          ),
        if ((snap?.client.spectators ?? 0) > 0)
          Text(l.spectators(snap!.client.spectators)),
        const SizedBox(height: Space.md),
        FilledButton(onPressed: game.start, child: Text(l.startGame)),
      ],
    );
  }
}

// --- joining ---------------------------------------------------------------

class JoinScreen extends ConsumerStatefulWidget {
  const JoinScreen({super.key, this.initialUri, this.initialCode});

  final Uri? initialUri;
  final String? initialCode;

  @override
  ConsumerState<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends ConsumerState<JoinScreen> {
  final _name = TextEditingController(text: _lastName);
  late final _code = TextEditingController(text: widget.initialCode ?? '');
  late final _address = TextEditingController(
    text: widget.initialUri == null ? '' : widget.initialUri!.host,
  );
  bool _busy = false;
  bool _spectate = false;
  String? _error;
  bool _joined = false;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final name = await _prefs.getString('name');
    if (!mounted) return;
    if (_name.text.isEmpty) {
      _name.text =
          name ?? (kIsWeb ? 'Player ${Random().nextInt(90) + 10}' : '');
    }
    // A reloaded host page that held a seat takes it back straight away.
    final uri = widget.initialUri;
    if (uri != null && kIsWeb) {
      final u = _uriFor(uri.host);
      if (await _tokenFor('${u.host}:${u.port}') != null && mounted) {
        _join(u, AppLocalizations.of(context));
      }
    }
  }

  Uri _uriFor(String input) {
    final raw = input.trim();
    final withScheme = raw.contains('://') ? raw : 'ws://$raw';
    final u = Uri.parse(withScheme);
    return Uri(
      scheme: u.scheme == 'https' ? 'wss' : 'ws',
      host: u.host,
      port: u.hasPort ? u.port : HostServer.defaultPort,
      path: '/ws',
    );
  }

  Future<void> _join(Uri uri, AppLocalizations l) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    _lastName = _name.text.trim().isEmpty ? 'Player' : _name.text.trim();
    await _prefs.setString('name', _lastName);
    final key = '${uri.host}:${uri.port}';
    final token = _spectate ? null : await _tokenFor(key);
    try {
      await ref
          .read(gameProvider.notifier)
          .join(
            uri,
            name: _lastName,
            code: _code.text.trim().isEmpty ? null : _code.text.trim(),
            token: token,
            spectate: _spectate,
          );
      _joined = true;
    } on Object {
      setState(() => _error = l.cannotConnect);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final snap = ref.watch(gameProvider);
    final client = snap?.client;
    if (_joined && client != null) {
      final uri = _address.text.isEmpty ? null : _uriFor(_address.text);
      if (client.rejected == 'token' && uri != null) {
        // The seat is gone (new room on the same host): join afresh.
        _joined = false;
        _prefs.remove('seat:${uri.host}:${uri.port}').then((_) {
          if (mounted) _join(uri, l);
        });
      } else if (client.rejected != null) {
        _joined = false;
        _error = switch (client.rejected) {
          'code' => l.rejectCode,
          'full' => l.rejectFull,
          'protocol' => l.rejectProtocol,
          _ => l.rejectToken,
        };
      } else if (client.token != null) {
        if (uri != null) _saveToken('${uri.host}:${uri.port}', client.token!);
      }
      if (snap!.view != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openTable(context);
        });
      }
    }
    final waiting = _joined && client?.seat != null && snap?.view == null;
    return Scaffold(
      appBar: AppBar(title: Text(l.joinGame)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Widths.page),
          child: ListView(
            padding: const EdgeInsets.all(Space.lg),
            children: [
              if (waiting) ...[
                Text(l.waitingHost),
                for (final p in snap!.players)
                  ListTile(title: Text(p.human ? p.name : l.seatEmpty)),
              ] else ...[
                SectionCard(
                  title: l.lobby,
                  padded: true,
                  children: [
                    TextField(
                      controller: _name,
                      decoration: InputDecoration(labelText: l.yourName),
                    ),
                    TextField(
                      controller: _code,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      decoration: InputDecoration(labelText: l.roomCode),
                    ),
                  ],
                ),
                Card(
                  margin: const EdgeInsets.only(bottom: Space.lg),
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile(
                    title: Text(l.spectate),
                    value: _spectate,
                    onChanged: (v) => setState(() => _spectate = v),
                  ),
                ),
                if (!kIsWeb)
                  SectionCard(
                    title: l.roomsFound,
                    children: [
                      StreamBuilder<List<FoundRoom>>(
                        stream: _rooms,
                        builder: (context, s) {
                          final rooms = s.data ?? const [];
                          if (rooms.isEmpty) {
                            return ListTile(title: Text(l.noRooms));
                          }
                          return Column(
                            children: [
                              for (final r in rooms)
                                ListTile(
                                  leading: Icon(
                                    r.needsCode
                                        ? Icons.lock
                                        : Icons.table_restaurant,
                                  ),
                                  title: Text(r.name),
                                  subtitle: Text('${r.uri.host}:${r.uri.port}'),
                                  onTap: _busy
                                      ? null
                                      : () {
                                          _address.text =
                                              '${r.uri.host}:${r.uri.port}';
                                          _join(r.uri, l);
                                        },
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                TextField(
                  controller: _address,
                  decoration: InputDecoration(labelText: l.address),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.sm),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Palette.bad),
                    ),
                  ),
                const SizedBox(height: Space.md),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(Sizes.touch),
                  ),
                  onPressed:
                      _busy ||
                          _address.text.trim().isEmpty &&
                              widget.initialUri == null
                      ? null
                      : () => _join(
                          _address.text.trim().isEmpty
                              ? widget.initialUri!
                              : _uriFor(_address.text),
                          l,
                        ),
                  child: Text(_busy ? l.connecting : l.connect),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  late final Stream<List<FoundRoom>> _rooms = discoverRooms();
}
