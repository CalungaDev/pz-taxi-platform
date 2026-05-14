class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;

  static ApiException fromStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return ApiException('Dados invalidos. Verifica os campos.');
      case 401:
        return ApiException('Sessao expirada ou credenciais invalidas.');
      case 403:
        return ApiException('Sem permissao para esta operacao.');
      case 409:
        return ApiException('Conflito de dados.');
      case 500:
        return ApiException('Erro interno do servidor.');
      default:
        return ApiException('Nao foi possivel conectar ao servidor.');
    }
  }
}
