import 'dart:io';

import 'package:flutter/material.dart';
import 'package:matrix/matrix.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

late Client client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
  }
  final dir = await getApplicationSupportDirectory();
  final db = await MatrixSdkDatabase.init(
    'lies',
    database: await databaseFactoryFfi.openDatabase('${dir.path}/lies.db'),
    sqfliteFactory: databaseFactoryFfi,
  );
  client = Client('lies', database: db);
  await client.init();
  runApp(const LiesApp());
}

class LiesApp extends StatelessWidget {
  const LiesApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'LIÊS',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF13B847)),
    ),
    home: client.isLogged() ? const RoomsPage() : const LoginPage(),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  String? _error;

  Future<void> _login() async {
    try {
      await client.checkHomeserver(Uri.parse('https://matrix.org'));
      await client.login(
        LoginType.mLoginPassword,
        identifier: AuthenticationUserIdentifier(user: _user.text),
        password: _pass.text,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RoomsPage()),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('LIÊS', style: TextStyle(fontSize: 48)),
            TextField(
              controller: _user,
              decoration: const InputDecoration(labelText: 'login_gabagool1'),
            ),
            TextField(
              controller: _pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'parol_gabagoo2l'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _login,
              child: const Text('zaloguj_gabagool4'),
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    ),
  );
}

class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('LIÊS')),
    body: StreamBuilder(
      stream: client.onSync.stream,
      builder: (_, __) => ListView(
        children: [
          for (final room in client.rooms)
            ListTile(title: Text(room.getLocalizedDisplayname())),
        ],
      ),
    ),
  );
}
