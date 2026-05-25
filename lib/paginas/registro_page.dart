import 'package:flutter/material.dart';
import 'package:raizes_nordeste/classes/auth_service.dart';
import 'package:raizes_nordeste/widgets/snackbar_helper.dart';

final AuthService _authService = AuthService();

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cadastro", style: TextStyle(color: Colors.white, fontSize: 38)),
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
                const Text("Nova Conta", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                
                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: "Nome de Usuário",
                    filled: true,
                    fillColor: Colors.white70,
                  ),
                ),
                const SizedBox(height: 15),
                
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: "E-mail",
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
                    // Chamar a função de registro da API 
                    String user  = _usernameController.text;
                    String email = _emailController.text;
                    String pass  = _passwordController.text;

                    final resultado = await _authService.registrar(
                      user, email, pass, 
                    );

                    if (resultado['sucesso'] == true) {
                      print("Registrado com sucesso! Token guardado");

                      // Msg sucesso 
                      SnackBarHelper.mostrarSucesso(context, resultado['mensagem']);

                      Navigator.pushReplacementNamed(context, '/');
                    } else {
                      // Msg erro
                      SnackBarHelper.mostrarErro(context, resultado['mensagem']);
                    }
                  },
                  style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                  child: const Text("Cadastrar", style: TextStyle(fontSize: 30)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}