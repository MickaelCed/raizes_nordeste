import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final String _baseUrl = 'https://backend-nordeste.onrender.com';
  
  // Dados em memória para acesso instantâneo na UI
  String? _token;
  int _pontos = 0;
  List<dynamic> _trilhasCache = [];
  List<int> _trilhasCompletas = []; // Nova lista em memória

  String? get token => _token;
  int get pontos => _pontos;
  List<dynamic> get trilhasCache => _trilhasCache;
  List<int> get trilhasCompletas => _trilhasCompletas; // Getter para usar no mapa/UI

  // Carrega tudo do aparelho para a memória ao iniciar o app
  Future<void> carregarSessaoLocal() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _pontos = prefs.getInt('cache_pontos') ?? 0;
    
    final String? trilhasString = prefs.getString('cache_trilhas');
    if (trilhasString != null) {
      _trilhasCache = json.decode(trilhasString);
    }

    // Carrega o cache das trilhas concluídas
    final String? completasString = prefs.getString('cache_trilhas_completas');
    if (completasString != null) {
      final List<dynamic> descompactadas = json.decode(completasString);
      _trilhasCompletas = descompactadas.map((id) => int.parse(id.toString())).toList();
    }
  }

  // Atualiza os dados após buscar do backend
  Future<void> atualizarDadosGlobais(int novosPontos, List<dynamic> novasTrilhas, List<dynamic> novasCompletas) async {
    _pontos = novosPontos;
    _trilhasCache = novasTrilhas;
    
    // Tratamento seguro: converte qualquer ID vindo como String para int
    _trilhasCompletas = novasCompletas.map<int>((id) => int.parse(id.toString())).toList();

    // Salva no disco em background para a próxima inicialização
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('cache_pontos', novosPontos);
    await prefs.setString('cache_trilhas', json.encode(novasTrilhas));
    await prefs.setString('cache_trilhas_completas', json.encode(_trilhasCompletas));
  }

  // FUNÇÃO DE REGISTRO
  Future<Map<String, dynamic>> registrar(String username, String email, String password) async {
    final url = Uri.parse('$_baseUrl/register');

    try {
      final resposta = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      final respostaBody = jsonDecode(resposta.body);

      if (resposta.statusCode == 201) {
        return {'sucesso': true, 'mensagem': respostaBody['message'] ?? 'Sucesso!'};
      } else {
        return {'sucesso': false, 'mensagem': respostaBody['message'] ?? 'Erro desconhecido.'};
      }
      
    } catch (e) {
      print("Erro de conexão no registro: $e");
      return {'sucesso': false, 'mensagem': 'Não foi possível conectar ao servidor, tente novamente mais tarde.'};
    }
  }

  // FUNÇÃO DE LOGIN
  Future<Map<String, dynamic>> login(String username, String password) async {
    final url = Uri.parse('$_baseUrl/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      final dados = jsonDecode(response.body);
      if (response.statusCode == 200) {
        _token = dados['access_token']; 
        _pontos = dados['pontos'] != null ? int.parse(dados['pontos'].toString()) : 0;
        
        // Tratamento seguro: captura as trilhas completas que vieram no login
        final List<dynamic> completasCruas = dados['trilhas_completas'] ?? [];
        _trilhasCompletas = completasCruas.map((id) => int.parse(id.toString())).toList();

        // Salva tudo no SharedPreferences logo após o login de sucesso
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('cache_pontos', _pontos);
        await prefs.setString('cache_trilhas_completas', json.encode(_trilhasCompletas));

        return {
          'sucesso': true,
          'mensagem': dados['message'] ?? 'Logado com sucesso!'
        };
      } else {
        return {
          'sucesso': false,
          'mensagem': dados['message'] ?? 'Erro ao realizar login'
        };
      }
    } catch (e) {
      return {
        'sucesso': false,
        'mensagem': 'Não foi possível conectar ao servidor no momento.'
      };
    }
  }
}