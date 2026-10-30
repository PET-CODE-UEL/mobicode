String _dois(int n) => n.toString().padLeft(2, '0');

/// 33.75 -> "R$ 33,75"
String reais(double valor) {
  final centavos = (valor * 100).round();
  final inteiro = (centavos ~/ 100).toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
  return 'R\$ $inteiro,${_dois(centavos % 100)}';
}

/// 250 -> "250m", 1100 -> "1,1km"
String distancia(int metros) {
  if (metros < 1000) return '${metros}m';
  final km = (metros / 100).round() / 10;
  return '${km.toStringAsFixed(km == km.roundToDouble() ? 0 : 1).replaceAll('.', ',')}km';
}

/// "14/01/2026"
String data(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}/${d.year}';

/// "6:22"
String hora(DateTime d) => '${d.hour}:${_dois(d.minute)}';

/// 42 -> "42 min", 70 -> "1h 10 min", 120 -> "2h"
String duracao(int minutos) {
  if (minutos < 60) return '$minutos min';
  final h = minutos ~/ 60;
  final m = minutos % 60;
  return m == 0 ? '${h}h' : '${h}h $m min';
}

/// "12345678900" -> "123.456.789-00"
String cpf(String digitos) {
  if (digitos.length != 11) return digitos;
  return '${digitos.substring(0, 3)}.${digitos.substring(3, 6)}.${digitos.substring(6, 9)}-${digitos.substring(9)}';
}

/// "43999990000" -> "(43) 99999-0000"
String celular(String digitos) {
  if (digitos.length != 11) return digitos;
  return '(${digitos.substring(0, 2)}) ${digitos.substring(2, 7)}-${digitos.substring(7)}';
}

String creditos(int n) => n == 1 ? '1 crédito' : '$n créditos';
