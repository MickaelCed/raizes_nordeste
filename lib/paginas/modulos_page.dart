import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:raizes_nordeste/classes/auth_service.dart';
import 'package:raizes_nordeste/paginas/fases_page.dart';
import 'package:raizes_nordeste/trilhas/trilha.dart';
import 'package:http/http.dart' as http;

class ModulosPage extends StatefulWidget {
  const ModulosPage({super.key});

  @override
  State<ModulosPage> createState() => _ModulosPageState();
}

class _ModulosPageState extends State<ModulosPage> {
  final alturaMapa = 660.0;
  final larguraMapa = 370.0;

  final _authService = AuthService();

  List<Trilha> _trilhas = [];
  int _pontos = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _inicializarDados();
  }

  Future<void> _inicializarDados() async {
    if (1 == 1) {
      setState(() {
        _trilhas = _authService.trilhasCache.map((json) => Trilha.fromJson(json)).toList();
        _pontos = _authService.pontos;
        _isLoading = false;
      });
    }
    await _buscarDadosDoBackend();
  }

  Future<void> _buscarDadosDoBackend() async {
    try {
      final headers = {
        'Content-Type': 'application/json',
        if (_authService.token != null) 'Authorization': 'Bearer ${_authService.token}',
      };

      final respostas = await Future.wait([
        http.get(Uri.parse('https://backend-nordeste.onrender.com/users/dashboard'), headers: headers),
        http.get(Uri.parse('https://backend-nordeste.onrender.com/trilhas'), headers: headers),
      ]);

      final resDashboard = respostas[0];
      final resTrilhas = respostas[1];

      if (resDashboard.statusCode == 200 && resTrilhas.statusCode == 200) {
        final dadosDashboard = json.decode(resDashboard.body);
        final List<dynamic> dadosTrilhas = json.decode(resTrilhas.body);

        // Captura a lista de concluídas que vem do endpoint do Dashboard
        final List<dynamic> completasCruas = dadosDashboard['trilhas_completas'] ?? [];

        // Atualiza os dados globais incluindo a nova lista tratada
        await _authService.atualizarDadosGlobais(
          dadosDashboard['pontos'] != null 
              ? int.parse(dadosDashboard['pontos'].toString()) 
              : 0,
          dadosTrilhas,
          completasCruas,
        );

        if (!mounted) return;

        setState(() {
          _pontos = _authService.pontos;
          _trilhas = _authService.trilhasCache.map((json) => Trilha.fromJson(json)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Erro ao sincronizar com o backend: $e");
      if (_trilhas.isEmpty && mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Função auxiliar para exibir a mensagem de erro amigável
  void _mostrarAvisoPontosInsuficientes(BuildContext context, int pontosNecessarios) {
    ScaffoldMessenger.of(context).clearSnackBars(); // Remove avisos anteriores ativos
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.lock, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Trilha bloqueada! Você precisa de no mínimo ⭐ $pontosNecessarios pontos para acessar.",
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red[700],
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _abrirMenuInferior(BuildContext context, Trilha trilhaSelecionada, List<Trilha> todasAsTrilhas) {
    List<Trilha> listaOrdenada = [
      trilhaSelecionada, 
      ...todasAsTrilhas.where((t) => t.id != trilhaSelecionada.id)
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 420,
          child: Column(
            children: [
              Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: listaOrdenada.length,
                  itemBuilder: (context, index) {
                    final t = listaOrdenada[index];
                    bool isSelected = index == 0;
                    
                    // Verifica se essa trilha específica está na lista de concluídas
                    bool estaConcluida = _authService.trilhasCompletas.contains(int.parse(t.id.toString()));
                    
                    // Validação de pontos para a trilha da lista
                    bool temPontosSuficientes = _pontos >= (t.pontos_necessarios ?? 0);

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: !temPontosSuficientes 
                            ? Colors.grey[300] 
                            : (estaConcluida ? Colors.green[600] : Colors.green[100]),
                        child: Icon(
                          !temPontosSuficientes ? Icons.lock : Icons.map, 
                          color: !temPontosSuficientes 
                              ? Colors.grey[600] 
                              : (estaConcluida ? Colors.white : Colors.green), 
                          size: 24
                        ),
                      ),
                      title: Text(
                        t.titulo, 
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 22, 
                          color: temPontosSuficientes ? Colors.black : Colors.grey[600],
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Text(
                          t.tipo.toUpperCase(), 
                          style: TextStyle(
                            fontSize: 18, 
                            color: temPontosSuficientes ? Colors.grey[700] : Colors.grey[400],
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      trailing: Text(
                        "⭐ ${t.pontos_necessarios}",
                        style: TextStyle(
                          fontSize: 15, 
                          color: temPontosSuficientes ? Colors.black : Colors.grey[500],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      tileColor: isSelected && temPontosSuficientes
                          ? const Color.fromARGB(112, 76, 175, 79) 
                          : null,
                      onTap: () async {
                        // Se o usuário não pontuou o suficiente, barra o avanço aqui
                        if (!temPontosSuficientes) {
                          _mostrarAvisoPontosInsuficientes(context, t.pontos_necessarios ?? 0);
                          return;
                        }

                        Navigator.pop(context);

                        final trilhaConcluidaSucesso = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FasesPage(trilha: t),
                          ),
                        );

                        if (trilhaConcluidaSucesso == true) {
                          _buscarDadosDoBackend();
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Mapa de Trilhas", 
          style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.green))
        : _trilhas.isEmpty 
          ? Center(
              child: Text(
                "Erro ao carregar trilhas.\nVerifique a conexão.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey[700], fontWeight: FontWeight.w500),
              ),
            )
          : Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("images/praia.jpg"),
                  opacity: 0.5,
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  InteractiveViewer(
                    boundaryMargin: const EdgeInsets.all(100),
                    minScale: 0.5,
                    maxScale: 3.0,
                    child: Center(
                      child: Stack(
                        children: [
                          SvgPicture.asset(
                            "assets/images/regiao_nordeste.svg",
                            width: larguraMapa,
                            height: alturaMapa,
                          ),
                          ..._trilhas.map((trilha) {
                            bool pinoConcluido = _authService.trilhasCompletas.contains(int.parse(trilha.id.toString()));
                            
                            // Validação de pontos para o pino do mapa
                            bool temPontosSuficientes = _pontos >= (trilha.pontos_necessarios ?? 0);

                            return Positioned(
                              left: trilha.pos_x, 
                              top: trilha.pos_y,
                              child: GestureDetector(
                                onTap: () {
                                  if (!temPontosSuficientes) {
                                    _mostrarAvisoPontosInsuficientes(context, trilha.pontos_necessarios ?? 0);
                                    return;
                                  }
                                  _abrirMenuInferior(context, trilha, _trilhas);
                                },
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Indicador de estrelas necessárias
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: temPontosSuficientes 
                                            ? Colors.black.withOpacity(0.75)
                                            : Colors.red[900]!.withOpacity(0.85), // Fica vermelho se bloqueado
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            temPontosSuficientes ? Icons.star : Icons.lock, 
                                            color: temPontosSuficientes ? Colors.amber : Colors.white, 
                                            size: 10
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            "${trilha.pontos_necessarios}",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    
                                    // O pino do mapa
                                    Container(
                                      width: 28, 
                                      height: 28,
                                      decoration: BoxDecoration(
                                        // Cinza se bloqueado, verde se concluído, laranja se disponível
                                        color: !temPontosSuficientes 
                                            ? Colors.grey[400] 
                                            : (pinoConcluido ? Colors.green : Colors.orange),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 3),
                                        boxShadow: const [BoxShadow(blurRadius: 5, color: Colors.black26)],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  
                  Positioned(
                    top: 20,
                    right: 20,
                    child: SafeArea(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10), 
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.amber, width: 2.5), 
                          boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black12)],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 26), 
                            const SizedBox(width: 8),
                            Text(
                              "$_pontos",
                              style: const TextStyle(
                                fontSize: 18, 
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
    );
  }
}