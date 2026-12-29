import 'package:flutter/widgets.dart';

import 'app/socio_app.dart';
import 'data/in_memory_socio_repository.dart';
import 'data/socio_repository.dart';

void main() {
  // The prototype runs entirely on the in-memory repository. Swap this line
  // for an HTTP-backed implementation of SocioRepository when the backend
  // exists; nothing else in the app needs to change.
  final SocioRepository repository = InMemorySocioRepository();
  runApp(SocioApp(repository: repository));
}
