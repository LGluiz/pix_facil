/// Tipos oficiais de chave Pix aceitos pelo Banco Central (RF02).
enum PixKeyType {
  cpf('cpf', 'CPF', '000.000.000-00'),
  cnpj('cnpj', 'CNPJ', '00.000.000/0000-00'),
  phone('phone', 'Telefone', '(11) 99999-9999'),
  email('email', 'E-mail', 'nome@exemplo.com'),
  random('random', 'Chave aleatória', 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx');

  const PixKeyType(this.code, this.label, this.hint);

  final String code;
  final String label;
  final String hint;

  static PixKeyType fromCode(String? code) {
    for (final PixKeyType type in PixKeyType.values) {
      if (type.code == code) return type;
    }
    return PixKeyType.random;
  }
}
