import 'package:flutter/material.dart';
import '../config/paleta_colores.dart' as pal;

class BarraInferior extends StatelessWidget {
  const BarraInferior({
    super.key,
    required this.icon,
    required this.onPressed,
    this.onLeft,
    this.onRight,
    this.leftIcon = Icons.reply,     // flecha curva izquierda
    this.rightIcon = Icons.show_chart,
  });

  // Botón central
  final IconData icon;
  final VoidCallback onPressed;

  // Acciones laterales
  final VoidCallback? onLeft;
  final VoidCallback? onRight;
  final IconData leftIcon;
  final IconData rightIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 86,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Franja coral (fondo)
          Container(
            height: 56,
            width: double.infinity,
            color: pal.primario,
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: onLeft,
                  icon: Icon(leftIcon, color: Colors.white, size: 26),
                ),
                IconButton(
                  onPressed: onRight,
                  icon: Icon(rightIcon, color: Colors.white, size: 26),
                ),
              ],
            ),
          ),

          // Botón flotante central (con sombra)
          Positioned(
            bottom: 14,
            child: GestureDetector(
              onTap: onPressed,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: pal.blanco,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: pal.primario,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
