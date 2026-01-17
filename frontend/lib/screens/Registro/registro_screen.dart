import 'package:flutter/material.dart';
import '../../config/paleta_colores.dart' as pal;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  // Controllers
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();

  // PIN (4 dígitos) + Repetir PIN (4 dígitos)
  final List<TextEditingController> _pinCtrls =
      List.generate(4, (_) => TextEditingController());
  final List<TextEditingController> _pin2Ctrls =
      List.generate(4, (_) => TextEditingController());

  final List<FocusNode> _pinFocus = List.generate(4, (_) => FocusNode());
  final List<FocusNode> _pin2Focus = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();

    for (final c in _pinCtrls) c.dispose();
    for (final c in _pin2Ctrls) c.dispose();

    for (final f in _pinFocus) f.dispose();
    for (final f in _pin2Focus) f.dispose();

    super.dispose();
  }

  String get _pinValue => _pinCtrls.map((c) => c.text).join();
  String get _pin2Value => _pin2Ctrls.map((c) => c.text).join();

  String _pinToPassword(String pin) => '${pin}CF!';

  void _onPinChanged(
    int index,
    String value, {
    required List<FocusNode> focusNodes,
  }) {
    // avanza
    if (value.length == 1 && index < focusNodes.length - 1) {
      focusNodes[index + 1].requestFocus();
    }
    // retrocede
    if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _onConfirm() async {
  final name = _nombreCtrl.text.trim();
  final email = _emailCtrl.text.trim();
  final pin = _pinValue;
  final pin2 = _pin2Value;

  if (name.isEmpty) {
    _showSnack('Ingresá tu nombre');
    return;
  }
  if (email.isEmpty) {
    _showSnack('Ingresá tu correo');
    return;
  }
  if (pin.length < 4) {
    _showSnack('Ingresá los 4 dígitos de tu clave');
    return;
  }
  if (pin != pin2) {
    _showSnack('Las claves no coinciden');
    return;
  }

  try {
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: _pinToPassword(pin),
    );

     await _saveName(name);
     
    _showSnack('Cuenta creada extosamente');

    // opcional: volver al login
    Navigator.pop(context);

  } on FirebaseAuthException catch (e) {
    if (e.code == 'email-already-in-use') {
      _showSnack('Ese correo ya está registrado');
    } else if (e.code == 'weak-password') {
      _showSnack('Clave muy débil (probá otro PIN)');
    } else if (e.code == 'invalid-email') {
      _showSnack('Correo inválido');
    } else {
      _showSnack('Error: ${e.code}');
    }
  } catch (_) {
    _showSnack('Ocurrió un error inesperado');
  }
}


  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Future<void> _saveName(String name) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('displayName', name);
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
                  const SizedBox(height: 10),


                  // LOGO
                  Center(
                    child: Image.asset(
                      'assets/logo.png',
                      height: 110,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // "Crear cuenta"
                  Center(
                    child: Text(
                      'Crear cuenta',
                      style: TextStyle(
                        color: pal.texto,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Nombre
                  Text(
                    'Ingresa con tu nombre',
                    style: TextStyle(
                      color: pal.texto,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: _nombreCtrl,
                    keyboardType: TextInputType.name,
                    decoration: InputDecoration(
                      hintText: 'Nombre',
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

                  const SizedBox(height: 18),

                  // Email
                  Text(
                    'Ingresa con tu correo',
                    style: TextStyle(
                      color: pal.texto,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 10),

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

                  const SizedBox(height: 18),

                  // PIN
                  Text(
                    'Ingresa con tu clave',
                    style: TextStyle(
                      color: pal.texto,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(4, (i) {
                      return _PinBox(
                        controller: _pinCtrls[i],
                        focusNode: _pinFocus[i],
                        backgroundColor: pal.acento,
                        onChanged: (v) => _onPinChanged(
                          i,
                          v,
                          focusNodes: _pinFocus,
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 18),

                  // Repetir PIN
                  Text(
                    'Repetí tu clave',
                    style: TextStyle(
                      color: pal.texto,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(4, (i) {
                      return _PinBox(
                        controller: _pin2Ctrls[i],
                        focusNode: _pin2Focus[i],
                        backgroundColor: pal.acento,
                        onChanged: (v) => _onPinChanged(
                          i,
                          v,
                          focusNodes: _pin2Focus,
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 34),

                  // Botón Confirmar
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _onConfirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pal.primario,
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Confirmar',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
