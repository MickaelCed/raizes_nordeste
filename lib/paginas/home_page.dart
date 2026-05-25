import 'package:flutter/material.dart';
import 'package:raizes_nordeste/classes/auth_service.dart';
import 'package:raizes_nordeste/paginas/perfil_page.dart';
import 'modulos_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Variável que controla o estado de login do usuário
  bool _isLoggedIn = false;
  // Singleton com os dados de login e funções de requisição
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _verificarLogin();
  }

  // Simula a checagem do token
  void _verificarLogin() {
    setState(() {
      _isLoggedIn = _authService.token != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Raízes do Nordeste", style: TextStyle(color: Colors.white, fontSize: 38)),
        backgroundColor: const Color.fromARGB(255, 46, 139, 87),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("images/background.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Bem-vindo",
                style: TextStyle(fontSize: 46, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),

              // Se o usuário ESTIVER logado, mostra Cursos e Perfil
              if (_isLoggedIn) ...[
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ModulosPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                  child: const Text("Entrar nos Cursos", style: TextStyle(fontSize: 28)),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PerfilPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                  child: const Text("Ver Meu Perfil", style: TextStyle(fontSize: 28)),
                ),
              ]
              // Se NÃO estiver logado, mostra apenas Login e Registro
              else ...[
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, "/login");
                  },
                  style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                  child: const Text("Fazer Login", style: TextStyle(fontSize: 28)),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, "/registro");
                  },
                  style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                  child: const Text("Criar Conta", style: TextStyle(fontSize: 28)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}