import 'package:flutter/material.dart';
import '../../config/paleta_colores.dart' as pal;
import '../Registro/registro_screen.dart';
import '../Home/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 1) Controllers: guardan lo que el usuario escribe
  final TextEditingController _emailCtrl = TextEditingController();

  // 4 controllers para los 4 digitos de la clave
  final List<TextEditingController> _pinCtrls = List.generate(
    4, (_) => TextEditingController(),
  );


  // 4 focus nodes: permiten mover el cursos al siguiente casillero
  final List<FocusNode> _pinFocus = 
    List.generate(4, (_) => FocusNode());

  @override
  void dispose(){
    //Siempre liberar controllers y focus nodes
    _emailCtrl.dispose();
    for (final c in _pinCtrls) c.dispose();
    for (final f in _pinFocus) f.dispose();
    super.dispose();
  }

  // Une los 4 dígitos en un string, ej: "1234"
  String get _pinValue => _pinCtrls.map((c) => c.text).join();



  void _onPinChanged(int index, String value) {
    // Si escribió 1 caracter, avanzaal siguiente
    if (value.length == 1 && index < _pinFocus.length - 1) {
      _pinFocus[index + 1].requestFocus();
    }

    // Si borró (queda vacío), vuelve al anterior
    if (value.isEmpty && index > 0) {
      _pinFocus[index - 1].requestFocus();
    }
  }

  String _pinToPassword(String pin) => '${pin}CF!';


  Future<void> _onLogin() async {
  final email = _emailCtrl.text.trim();
  final pin = _pinValue;

  if (email.isEmpty) {
    _showSnack('Ingresá tu correo');
    return;
  }
  if (pin.length < 4) {
    _showSnack('Ingresá los 4 dígitos de tu clave');
    return;
  }

  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: _pinToPassword(pin),
    );

    
    //_showSnack('¡Bienvenida! ✅');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );

    // TODO: navegar a Home
    // Navigator.pushReplacement(...);

  } on FirebaseAuthException catch (e) {
    if (e.code == 'user-not-found') {
      _showSnack('No existe una cuenta con ese correo');
    } else if (e.code == 'wrong-password') {
      _showSnack('Clave incorrecta');
    } else if (e.code == 'invalid-email') {
      _showSnack('Correo inválido');
    } else {
      _showSnack('Error: ${e.code}');
    }
  } catch (_) {
    _showSnack('Ocurrió un error inesperado');
  }
}


  void _onRegister() {
    Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const RegistroScreen()),
  );
  }

  void _onRecover() {
    _showSnack('Recuperar clave (Firebase manda mail si lo implementamos)');
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
  return Scaffold(
      backgroundColor: pal.fondo,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 60),

                  //LOGO
                  Center(
                    child: Image.asset(
                      'assets/logo.png',
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 28),

                  //TEXTO: correo
                  Text(
                    'Ingresa con tu correo',
                    style: TextStyle(
                      color: pal.texto,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // INPUT EMAIL
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Correo electrónico',
                      filled: true,
                      fillColor: pal.blanco,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: pal.primario, width: 1.2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: pal.primario, width: 1.6),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // TEXTO: PIN
                  Text(
                    'Ingresa con tu clave',
                    style: TextStyle(
                      color: pal.texto,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // PIN 4 CASILLEROS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(4, (i) {
                      return _PinBox(
                        controller: _pinCtrls[i],
                        focusNode: _pinFocus[i],
                        backgroundColor: pal.acento,
                        onChanged: (v) => _onPinChanged(i, v),
                      );
                    }),
                  ),

                  const SizedBox(height: 30),

                  // BOTON INICIAR
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _onLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pal.primario,
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Iniciar sesión',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // BOTON REGISTRARSE (outlined)
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _onRegister,
                      style: OutlinedButton.styleFrom(
                        shape: const StadiumBorder(),
                        side: BorderSide(color: pal.primario, width: 1.4),
                      ),
                      child: Text(
                        'Registrarse',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: pal.primario,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  //RECUPERAR
                  Center(
                    child: GestureDetector(
                      onTap: _onRecover,
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(color: pal.texto, fontSize: 13),
                          children: [
                            const TextSpan(text: '¿Olvidaste tu clave? '),
                            TextSpan(
                              text: 'Recuperar ahora',
                              style: TextStyle(
                                color: pal.primario,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Widget separado para el casillero del PIN (más prolijo y reutilizable)
class _PinBox extends StatelessWidget {
  const _PinBox({
    required this.controller,
    required this.focusNode,
    required this.backgroundColor,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final Color backgroundColor;
  final ValueChanged<String> onChanged;

@override
Widget build(BuildContext context) {
  return SizedBox(
    width: 56,
    height: 56,
    child: Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none, 
        ),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
}
