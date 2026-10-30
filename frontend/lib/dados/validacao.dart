/// Confere os dois dígitos verificadores do CPF.
bool cpfValido(String cpf) {
  if (!RegExp(r'^\d{11}$').hasMatch(cpf)) return false;
  // 000.000.000-00, 111.111.111-11 etc. passam na conta mas não existem
  if (RegExp(r'^(\d)\1{10}$').hasMatch(cpf)) return false;
  final d = cpf.split('').map(int.parse).toList();
  int digito(int tamanho) {
    var soma = 0;
    for (var i = 0; i < tamanho; i++) {
      soma += d[i] * (tamanho + 1 - i);
    }
    final resto = (soma * 10) % 11;
    return resto == 10 ? 0 : resto;
  }

  return digito(9) == d[9] && digito(10) == d[10];
}
