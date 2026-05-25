import 'package:flutter/material.dart';
import 'package:raizes_nordeste/classes/auth_service.dart';
import 'package:raizes_nordeste/widgets/snackbar_helper.dart';

final AuthService _authService = AuthService();

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login", style: TextStyle(color: Colors.white, fontSize: 38)),
        backgroundColor: const Color.fromARGB(255, 46, 139, 87),
        iconTheme: const IconThemeData(color: Colors.white),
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
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Entrar", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                
                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: "Usuário",
                    filled: true,
                    fillColor: Colors.white70,
                  ),
                ),
                const SizedBox(height: 15),
                
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Senha",
                    filled: true,
                    fillColor: Colors.white70,
                  ),
                ),
                const SizedBox(height: 40),
                
                ElevatedButton(
                  onPressed: () async {
                    // Chamar a função de login da API
                    String user = _usernameController.text;
                    String pass = _passwordController.text;

                    final resultado = await _authService.login(user, pass);

                    if (!mounted) return;

                    if (resultado['sucesso'] == true) {
                      SnackBarHelper.mostrarSucesso(context, resultado['mensagem']);

                      Navigator.pushReplacementNamed(context, '/');
                    } else {
                      // Mensagem de erro dinâmica vinda direto do backend
                      SnackBarHelper.mostrarErro(context, resultado['mensagem']);
                    }
                  },
                  style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                  child: const Text("Login", style: TextStyle(fontSize: 32)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}