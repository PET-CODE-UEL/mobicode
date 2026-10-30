import 'dart:async';

import 'package:signals/signals_flutter.dart';

/// Hora atual para os tempos de chegada. Atualiza a cada 20 s depois de [iniciarRelogio].
final agora = signal(DateTime.now());

Timer? _timer;

/// Chamado só em main(): nos testes um Timer periódico deixaria o teste pendurado.
void iniciarRelogio() {
  _timer ??= Timer.periodic(const Duration(seconds: 20), (_) => agora.value = DateTime.now());
}
