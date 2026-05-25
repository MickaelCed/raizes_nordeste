import 'package:flutter/material.dart';
import 'package:raizes_nordeste/classes/auth_service.dart';
import 'paginas/home_page.dart';
import 'paginas/modulos_page.dart';
import 'paginas/login_page.dart';
import 'paginas/registro_page.dart';
import 'paginas/perfil_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o cache global
  await AuthService().carregarSessaoLocal();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      //theme: ThemeData(fontFamily: 'MaidenOrange'),
      
      // Rota/pág
      initialRoute: '/', 
      
      // Registramos as rotas associadas às págs do app.
      routes: {
        '/': (context) => const HomePage(),
        '/modulos': (context) => const ModulosPage(),
        '/perfil': (context) => const PerfilPage(),
        '/login': (context) => const LoginPage(),
        '/registro': (context) => const RegistroPage(),
      },
    );
  }
}