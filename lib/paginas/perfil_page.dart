import 'package:flutter/material.dart';
import 'package:raizes_nordeste/classes/auth_service.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final _authService = AuthService();
  
  // Variáveis para exibir os dados do usuário
  String _nome = "Usuário";
  String _email = "usuario@email.com";
  int _pontos = 0;

  @override
  void initState() {
    super.initState();
    _carregarDadosPerfil();
  }

  void _carregarDadosPerfil() {
    setState(() {
      // Puxa os dados atualizados diretamente do seu AuthService global
      // Caso o nome/email não existam diretamente no AuthService, ajuste os campos abaixo
      _pontos = _authService.pontos;
      // Exemplo de fallback caso os campos de strings ainda precisem ser mapeados no seu AuthService:
      // _nome = _authService.nomeUsuario ?? "Explorador do Nordeste";
      // _email = _authService.emailUsuario ?? "explorador@raizes.com";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Meu Perfil",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              
              // Imagem de Perfil Default (Avatar) com sombra sutil
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 65,
                    backgroundColor: Colors.green[100],
                    child: Icon(
                      Icons.person,
                      size: 75,
                      color: Colors.green[700],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // Nome do Usuário
              Text(
                _nome,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),

              // E-mail do Usuário
              Text(
                _email,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                ),
              ),
              
              const SizedBox(height: 35),
              const Divider(thickness: 1.2),
              const SizedBox(height: 25),

              // Card de Conquistas / Painel de Estrelas
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.amber.withOpacity(0.6), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Ícone grande de Estrela animado por cor
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber[50],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 45,
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Textos da Pontuação
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Total de Estrelas",
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "$_pontos ✨",
                          style: const TextStyle(
                            fontSize: 32,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Botão opcional para deslogar (sair do app)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Adicione sua lógica de logout aqui, ex: _authService.logout();
                  },
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text(
                    "Sair da Conta",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[700],
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}