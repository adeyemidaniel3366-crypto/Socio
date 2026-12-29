import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/socio_app.dart';
import 'data/in_memory_socio_repository.dart';
import 'data/socio_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  // Settings survive restarts; the remaining prototype data is still in-memory
  // until the account-backed database layer is introduced.
  final SocioRepository repository = InMemorySocioRepository(
    preferences: preferences,
  );
  runApp(SocioApp(repository: repository));
}
