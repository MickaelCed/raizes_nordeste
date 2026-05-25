import 'package:flutter/material.dart';

class FaseDinamicaPage extends StatefulWidget {
  final Map<String, dynamic> dadosFase;

  const FaseDinamicaPage({super.key, required this.dadosFase});

  @override
  State<FaseDinamicaPage> createState() => _FaseDinamicaPageState();
}

class _FaseDinamicaPageState extends State<FaseDinamicaPage> {
  int? _opcaoSelecionada;
  bool _respondido = false;
  bool _acertou = false;

  @override
  Widget build(BuildContext context) {
    final fase = widget.dadosFase;
    final tipo = fase['tipo'];
    final temImagem = fase['imagem'] != null;

    return Scaffold(
      // Mantém a identidade visual escura das trilhas
      backgroundColor: const Color.fromARGB(255, 50, 50, 48),
      appBar: AppBar(
        title: Text(fase['titulo'] ?? 'Fase'),
        backgroundColor: const Color.fromARGB(255, 40, 40, 38),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. COMPONENTE DINÂMICO DE IMAGEM
            if (temImagem) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  fase['imagem'],
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 120,
                      color: Colors.grey[800],
                      child: const Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                    );
                  },
                ),
              ),
              const SizedBox(height: 25),
            ],

            // 2. CONTEÚDO DO TIPO TEXTO
            if (tipo == 'texto') ...[
              Text(
                fase['conteudo'] ?? '',
                style: const TextStyle(fontSize: 18, height: 1.6, color: Colors.white),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Concluir Leitura", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],

            // 3. CONTEÚDO DO TIPO QUIZ
            if (tipo == 'quiz') ...[
              Text(
                fase['pergunta'] ?? '',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, height: 1.4),
              ),
              const SizedBox(height: 25),
              
              ...List<String>.from(fase['opcoes'] ?? []).asMap().entries.map((entry) {
                final idx = entry.key;
                final textoOpcao = entry.value;
            
                Color tileColor = Colors.white;
                Color textColor = Colors.black87;

                if (_respondido) {
                  if (textoOpcao == fase['resposta_correta']) {
                    tileColor = Colors.green[100]!;
                    textColor = Colors.green[900]!;
                  } else if (_opcaoSelecionada == idx && !_acertou) {
                    tileColor = Colors.red[100]!;
                    textColor = Colors.red[900]!;
                  }
                } else if (_opcaoSelecionada == idx) {
                  tileColor = Colors.orange[100]!;
                  textColor = Colors.orange[900]!;
                }
            
                return Card(
                  color: tileColor,
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: RadioListTile<int>(
                    title: Text(
                      textoOpcao, 
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textColor)
                    ),
                    value: idx,
                    activeColor: Colors.orange[800],
                    groupValue: _opcaoSelecionada,
                    onChanged: _respondido ? null : (value) {
                      setState(() => _opcaoSelecionada = value);
                    },
                  ),
                );
              }),
              
              // NOVO: Exibe a explicação pedagógica/histórica se o quiz foi respondido
              if (_respondido && fase['explicacao'] != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _acertou ? Colors.green.withOpacity(0.5) : Colors.orange.withOpacity(0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(_acertou ? Icons.lightbulb : Icons.info_outline, color: _acertou ? Colors.green : Colors.amber, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            "Você sabia?", 
                            style: TextStyle(color: _acertou ? Colors.green[300] : Colors.amber[300], fontWeight: FontWeight.bold, fontSize: 16)
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        fase['explicacao'],
                        style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 35),
              
              // Botão de ação do Quiz
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[700],
                  disabledBackgroundColor: Colors.grey[700],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _opcaoSelecionada == null 
                  ? null 
                  : () {
                      final listaOpcoes = List<String>.from(fase['opcoes'] ?? []);
                      
                      if (!_respondido) {
                        setState(() {
                          _respondido = true;
                          _acertou = listaOpcoes[_opcaoSelecionada!] == fase['resposta_correta'];
                        });
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_acertou ? "Acertou em cheio! 🎉" : "Ops, resposta incorreta. Leia a explicação! 😢"),
                            backgroundColor: _acertou ? Colors.green : Colors.red,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      } else {
                        if (_acertou) {
                          Navigator.pop(context, true); 
                        } else {
                          setState(() {
                            _respondido = false;
                            _opcaoSelecionada = null;
                          });
                        }
                      }
                    },
                child: Text(
                  !_respondido 
                    ? "Verificar Resposta" 
                    : (_acertou ? "Finalizar Fase" : "Tentar Novamente"),
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}