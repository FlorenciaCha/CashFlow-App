import 'package:flutter/material.dart';
import '../config/paleta_colores.dart' as pal;

enum _Mode { home, back }

class CustomTopBar extends StatelessWidget implements PreferredSizeWidget {
  final _Mode _mode;

  // Comunes
  final String? title;
  final PreferredSizeWidget? bottom;

  // Home
  final VoidCallback? onMenuTap;
  final Widget? trailing; // por si querés un ícono a la derecha (settings, notif, etc.)
  final String? greetingName; // "Florencia"

  // Back
  final VoidCallback? onBack;

  const CustomTopBar._({
    super.key,
    required _Mode mode,
    this.title,
    this.bottom,
    this.onMenuTap,
    this.trailing,
    this.greetingName,
    this.onBack,
  }) : _mode = mode;

  factory CustomTopBar.home({
    Key? key,
    String? title,
    required VoidCallback onMenuTap,
    String? greetingName,
    Widget? trailing,
    PreferredSizeWidget? bottom,
  }) {
    return CustomTopBar._(
      key: key,
      mode: _Mode.home,
      title: title,
      onMenuTap: onMenuTap,
      greetingName: greetingName,
      trailing: trailing,
      bottom: bottom,
    );
  }

  factory CustomTopBar.back({
    Key? key,
    required String title,
    VoidCallback? onBack,
    PreferredSizeWidget? bottom,
  }) {
    return CustomTopBar._(
      key: key,
      mode: _Mode.back,
      title: title,
      onBack: onBack,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(90 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return Material(
      color: pal.primario,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 90,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Leading
                if (_mode == _Mode.home)
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: onMenuTap,
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  ),

                const SizedBox(width: 8),

                // Centro (título o saludo)
                Expanded(
                  child: _mode == _Mode.home
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if ((title ?? '').isNotEmpty)
                              Text(
                                title!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            Text(
                              greetingName == null || greetingName!.isEmpty
                                  ? 'Hola'
                                  : 'Hola, ${greetingName!}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                ),

                // Trailing opcional
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
