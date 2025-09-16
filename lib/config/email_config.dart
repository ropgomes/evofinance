class EmailConfig {
  static const String smtpHost =
      'smtp.evolusoftware.com.br'; // Usando mail. em vez de smtp.
  static const int smtpPort = 587; // STARTTLS é mais comum
  static const String fromEmail = 'nao-responda@evolusoftware.com.br';
  static const String fromName = 'EvoFinance';

  // Email completo como username
  static const String username = 'nao-responda@evolusoftware.com.br';

  // IMPORTANTE: Substitua pela senha real do email
  // Em produção, considere usar variáveis de ambiente
  static const String password = 'Evo@250505';

  // Configurações mais permissivas para teste
  static const bool allowInsecure = true;
  static const bool ssl = false; // STARTTLS
  static const bool ignoreBadCertificate = true;
}
