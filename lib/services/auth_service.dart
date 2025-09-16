import 'dart:math';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../models/usuario.dart';
import '../config/email_config.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final DatabaseService _db = DatabaseService();

  // Gerar PIN de 6 dígitos
  String _generatePin() {
    final random = Random();
    return List.generate(6, (index) => random.nextInt(10)).join();
  }

  // Validar email
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Cadastrar cliente e criar usuário administrador
  Future<Map<String, dynamic>> cadastrarCliente({
    required String nome,
    required String email,
    String? telefone,
    String? cpf,
    String? endereco,
  }) async {
    try {
      if (!_isValidEmail(email)) {
        throw Exception('Email inválido');
      }

      final conn = await _db.getConnection();

      // Verificar se email já existe
      final existingClient = await conn.query(
        'SELECT id FROM clientes WHERE email = ?',
        [email],
      );

      if (existingClient.isNotEmpty) {
        throw Exception('Email já cadastrado');
      }

      // Inserir cliente
      final clientResult = await conn.query(
        '''INSERT INTO clientes (nome, email, telefone, cpf, endereco) 
           VALUES (?, ?, ?, ?, ?)''',
        [nome, email, telefone, cpf, endereco],
      );

      final clienteId = clientResult.insertId!;

      // Criar usuário administrador (primeiro cadastro = nível 0)
      final existingUsers = await conn.query(
        'SELECT COUNT(*) as count FROM usuarios',
      );
      final userCount = existingUsers.first['count'] as int;
      final nivel = userCount == 0 ? 0 : 1; // Primeiro usuário é super admin

      final userResult = await conn.query(
        '''INSERT INTO usuarios (cliente_id, email, nome, nivel) 
           VALUES (?, ?, ?, ?)''',
        [clienteId, email, nome, nivel],
      );

      await _db.closeConnection();

      return {
        'success': true,
        'message': 'Cliente cadastrado com sucesso!',
        'cliente_id': clienteId,
        'usuario_id': userResult.insertId,
        'is_super_admin': nivel == 0,
      };
    } catch (e) {
      await _db.closeConnection();
      return {'success': false, 'message': 'Erro ao cadastrar cliente: $e'};
    }
  }

  // Login e envio de PIN
  Future<Map<String, dynamic>> login(String email) async {
    try {
      if (!_isValidEmail(email)) {
        throw Exception('Email inválido');
      }

      final conn = await _db.getConnection();

      // Buscar usuário
      final result = await conn.query(
        '''SELECT u.*, c.nome as cliente_nome 
           FROM usuarios u 
           JOIN clientes c ON u.cliente_id = c.id 
           WHERE u.email = ? AND u.is_active = 1''',
        [email],
      );

      if (result.isEmpty) {
        await _db.closeConnection();
        return {
          'success': false,
          'message': 'Usuário não encontrado ou inativo',
        };
      }

      final userData = result.first;
      final usuario = Usuario.fromJson(userData.fields);

      // Gerar PIN
      final pin = _generatePin();
      final pinExpires = DateTime.now().add(const Duration(minutes: 10));

      // Salvar PIN no banco
      await conn.query(
        'UPDATE usuarios SET pin_atual = ?, pin_expires_at = ? WHERE id = ?',
        [pin, pinExpires.toIso8601String(), usuario.id],
      );

      await _db.closeConnection();

      // Enviar PIN por email
      final emailSent = await _sendPinByEmail(email, usuario.nome, pin);

      return {
        'success': true,
        'message': emailSent
            ? 'PIN enviado para seu email!'
            : 'PIN enviado para seu email!', // 'Login realizado! PIN: $pin (email não enviado)',
        'usuario_id': usuario.id,
        // 'pin_debug': pin, // Removido para produção - PIN só deve aparecer no email
        'email_sent': emailSent,
      };
    } catch (e) {
      await _db.closeConnection();
      return {'success': false, 'message': 'Erro no login: $e'};
    }
  }

  // Validar PIN
  Future<Map<String, dynamic>> validarPin(int usuarioId, String pin) async {
    try {
      final conn = await _db.getConnection();

      final result = await conn.query(
        '''SELECT u.*, c.nome as cliente_nome 
           FROM usuarios u 
           JOIN clientes c ON u.cliente_id = c.id 
           WHERE u.id = ? AND u.pin_atual = ? AND u.pin_expires_at > NOW()''',
        [usuarioId, pin],
      );

      if (result.isEmpty) {
        await _db.closeConnection();
        return {'success': false, 'message': 'PIN inválido ou expirado'};
      }

      final userData = result.first;
      final usuario = Usuario.fromJson(userData.fields);

      // Limpar PIN após validação
      await conn.query(
        'UPDATE usuarios SET pin_atual = NULL, pin_expires_at = NULL WHERE id = ?',
        [usuarioId],
      );

      await _db.closeConnection();

      return {
        'success': true,
        'message': 'Login realizado com sucesso!',
        'usuario': usuario,
        'cliente_nome': userData['cliente_nome'],
      };
    } catch (e) {
      await _db.closeConnection();
      return {'success': false, 'message': 'Erro na validação do PIN: $e'};
    }
  }

  // Enviar PIN por email via SMTP
  Future<bool> _sendPinByEmail(String email, String nome, String pin) async {
    try {
      print('🔧 Configurando SMTP...');
      print('📧 Servidor: ${EmailConfig.smtpHost}:${EmailConfig.smtpPort}');
      print('👤 Username: ${EmailConfig.username}');
      print('👥 Para: $email');

      // Configuração do servidor SMTP
      final smtpServer = SmtpServer(
        EmailConfig.smtpHost,
        port: EmailConfig.smtpPort,
        username: EmailConfig.username,
        password: EmailConfig.password,
        allowInsecure: EmailConfig.allowInsecure,
        ssl: EmailConfig.ssl,
        ignoreBadCertificate: EmailConfig.ignoreBadCertificate,
      );

      print('✉️ Criando mensagem de email...');

      // Criar mensagem
      final message = Message()
        ..from = Address(EmailConfig.fromEmail, EmailConfig.fromName)
        ..recipients.add(email)
        ..subject = 'Código de Verificação - EvoFinance'
        ..text =
            '''
Olá $nome!

Seu código de verificação para acessar o EvoFinance é:

$pin

Este código é válido por 10 minutos.

Se você não solicitou este código, ignore este email.

---
EvoFinance - Sistema de Gestão Financeira
© ${DateTime.now().year} Evolusoftware ME
Este é um email automático. Não responda esta mensagem.
        '''
        ..html =
            '''
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
            <div style="background-color: #ff8c00; color: black; padding: 20px; text-align: center;">
              <h1>EvoFinance</h1>
              <p>Sistema de Gestão Financeira</p>
            </div>
            <div style="padding: 30px; background-color: #f5f5f5;">
              <h2>Olá, $nome!</h2>
              <p>Seu código de verificação para acessar o EvoFinance é:</p>
              <div style="background-color: white; border: 2px solid #ff8c00; border-radius: 8px; padding: 20px; text-align: center; margin: 20px 0;">
                <h1 style="color: #ff8c00; font-size: 36px; margin: 0; letter-spacing: 8px;">$pin</h1>
              </div>
              <p><strong>Este código é válido por 10 minutos.</strong></p>
              <p>Se você não solicitou este código, ignore este email.</p>
              <hr style="border: none; border-top: 1px solid #ddd; margin: 30px 0;">
              <p style="color: #666; font-size: 12px;">
                Este é um email automático. Não responda esta mensagem.<br>
                © ${DateTime.now().year} Evolusoftware ME - Todos os direitos reservados.
              </p>
            </div>
          </div>
        ''';

      print('📤 Enviando email...');

      // Enviar email
      final sendReport = await send(message, smtpServer);
      print('✅ Email enviado com sucesso!');
      print('📋 Relatório: ${sendReport.toString()}');
      return true;
    } catch (e) {
      print('❌ Erro ao enviar email: $e');
      print('🔍 Tipo do erro: ${e.runtimeType}');

      // Análise específica do erro
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('authentication') || errorStr.contains('login')) {
        print('🚨 Erro de autenticação - verifique usuário/senha');
      } else if (errorStr.contains('ssl') || errorStr.contains('tls')) {
        print('🔐 Erro SSL/TLS - problema de certificado ou configuração');
      } else if (errorStr.contains('connection') ||
          errorStr.contains('socket')) {
        print('🌐 Erro de conexão - servidor pode estar inacessível');
      }

      return false;
    }
  }

  // Buscar usuário por ID
  Future<Usuario?> buscarUsuario(int usuarioId) async {
    try {
      final conn = await _db.getConnection();

      final result = await conn.query(
        'SELECT * FROM usuarios WHERE id = ? AND is_active = 1',
        [usuarioId],
      );

      await _db.closeConnection();

      if (result.isNotEmpty) {
        return Usuario.fromJson(result.first.fields);
      }
      return null;
    } catch (e) {
      await _db.closeConnection();
      return null;
    }
  }
}
