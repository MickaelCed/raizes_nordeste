import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:raizes_nordeste/trilhas/trilha.dart';
import 'fase_dinamica_page.dart'; 
import 'package:raizes_nordeste/classes/auth_service.dart';
import 'package:http/http.dart' as http;

class FasesPage extends StatefulWidget {
  final Trilha trilha;

  const FasesPage({super.key, required this.trilha});

  @override
  State<FasesPage> createState() => _FasesPageState();
}

class _FasesPageState extends State<FasesPage> {
  final _authService = AuthService();

  // Lista local para rastrear as fases concluídas nesta sessão (ID da fase)
  final List<int> _fasesConcluidas = [];

  List<Map<String, dynamic>> _fases = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _buscarFasesDoBackend();
  }

  Future<void> _buscarFasesDoBackend() async {
    try {
      final token = _authService.token;
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      // Monta a URL passando o ID da trilha atual
      final url = Uri.parse('https://backend-nordeste.onrender.com/trilhas/${widget.trilha.id}/fases');
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> dadosBrutos = json.decode(response.body);

        final List<Map<String, dynamic>> fasesConvertidas = List<Map<String, dynamic>>.from(
          dadosBrutos.map((fase) {
            dynamic conteudoTratado = fase['conteudo'];
            if (conteudoTratado is String) {
              try {
                conteudoTratado = json.decode(conteudoTratado);
              } catch (_) {}
            }

            // Criamos explicitamente um Map<String, dynamic> aqui dentro
            return <String, dynamic>{
              "id": int.parse(fase['id'].toString()),
              "titulo": fase['titulo'] ?? '',
              "tipo": fase['tipo_conteudo'] ?? 'texto',
              "ordem": fase['ordem'] ?? 0,
              if (conteudoTratado is Map) ...Map<String, dynamic>.from(conteudoTratado)
              else "conteudo": conteudoTratado ?? '',
            };
          }),
        );

        if (!mounted) return;
        setState(() {
          _fases = fasesConvertidas;
          _isLoading = false; // Funciona perfeitamente agora
        });
      } else {
        throw Exception("Erro do servidor: ${response.statusCode}");
      }
    } catch (e) {
      print("Erro ao buscar fases: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _atualizarProgresso(int faseId) {
    if (!_fasesConcluidas.contains(faseId)) {
      setState(() {
        _fasesConcluidas.add(faseId);
      });
    }

    // Se concluiu a última fase, aqui dispararíamos a lógica de concluir a trilha no BD
    if (_fasesConcluidas.length == _fases.length) {
      _mostrarDialogoTrilhaConcluida();
    }
  }

  // Função auxiliar para disparar o POST
  Future<void> _enviarConclusaoAoBackend(int trilhaId) async {
    final token = _authService.token;
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final response = await http.post(
      Uri.parse('https://backend-nordeste.onrender.com/users/concluir-trilha'),
      headers: headers,
      body: jsonEncode({'trilha_id': trilhaId}),
    );

    if (response.statusCode != 200) {
      throw Exception("Falha no servidor ao computar pontos.");
    }
  }

  void _mostrarDialogoTrilhaConcluida() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("🎉 Parabéns!"),
        content: Text("Você concluiu a trilha ${widget.trilha.titulo} e ganhou ${widget.trilha.pontos} pontos!"),
        actions: [
          TextButton(
            onPressed: () async {
              // 1. Mostra um indicador de carregamento simples para o usuário não clicar duas vezes
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.green)),
              );
              
              try {
                // 2. Chama a função no AuthService para avisar o backend
                await _enviarConclusaoAoBackend(widget.trilha.id);

                if (!mounted) return;
                Navigator.pop(context); // Fecha o CircularProgressIndicator
                Navigator.pop(context); // Fecha o AlertDialog do Parabéns
                
                // 3. Volta para o mapa passando 'true', avisando que a trilha foi concluída
                Navigator.pop(context, true); 
              } catch (e) {
                if (!mounted) return;
                Navigator.pop(context); // Fecha o carregamento
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Erro ao salvar progresso: $e"), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text("Pegar Recompensa"),
          )
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 50, 50, 48),
      appBar: AppBar(title: Text(widget.trilha.titulo)),
      // INTERFACE ADAPTADA: Se estiver carregando, mostra o loading centralizado
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : _fases.isEmpty
              ? const Center(child: Text("Nenhuma fase cadastrada.", style: TextStyle(color: Colors.white)))
              : ListView.builder(
                  itemCount: _fases.length,
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                  itemBuilder: (context, index) {
                    final fase = _fases[index];
                    final faseId = fase['id'] as int;

                    // Lógica de status da fase
                    final bool jaConcluida = _fasesConcluidas.contains(faseId);
                    final bool disponivel = index == _fasesConcluidas.length;
                    final bool bloqueada = index > _fasesConcluidas.length;

                    // Definição de cores baseada no status
                    Color corCirculo = Colors.grey[300]!;
                    IconData icone = Icons.lock;
                    if (jaConcluida) {
                      corCirculo = Colors.green;
                      icone = Icons.check;
                    } else if (disponivel) {
                      corCirculo = Colors.orange;
                      icone = fase['tipo'] == 'quiz' ? Icons.quiz : Icons.menu_book;
                    }

                    return Column(
                      children: [
                        GestureDetector(
                          onTap: bloqueada ? null : () async {
                            // Abre a tela dinâmica da fase e aguarda o resultado
                            final completou = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FaseDinamicaPage(dadosFase: fase),
                              ),
                            );

                            if (completou == true) {
                              _atualizarProgresso(faseId);
                            }
                          },
                          child: CircleAvatar(
                            radius: 35,
                            backgroundColor: corCirculo,
                            child: Icon(icone, color: Colors.white, size: 30),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          fase['titulo'],
                          style: TextStyle(
                            fontWeight: disponivel ? FontWeight.bold : FontWeight.normal,
                            color: bloqueada ? Colors.grey : Colors.white,
                          ),
                        ),
                        // Adiciona uma linha conectando os círculos (exceto no último)
                        if (index < _fases.length - 1)
                          Container(
                            width: 4,
                            height: 50,
                            color: jaConcluida ? Colors.green : Colors.grey[300],
                          ),
                      ],
                    );
                  },
                ),
    );
  }
}