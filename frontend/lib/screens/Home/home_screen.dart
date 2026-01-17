import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../config/paleta_colores.dart' as pal;
import '../../widgets/barra_inferior.dart';
import '../../widgets/app_shadows.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _name = '';
  int _page = 0;
  final PageController _pageCtrl = PageController(viewportFraction: 0.92);

  // Mock data (después lo conectamos a Firebase/tu backend)
  final double ingresos = 500000;
  final double egresos = 960000;

  // Categorías demo: (nombre, monto, color)
  final List<_CategorySlice> incomeCats = [
    _CategorySlice('Sueldo', 300000, const Color(0xFFFF6B6B)),
    _CategorySlice('Extras', 200000, const Color(0xFFFFB3B3)),
  ];

  final List<_CategorySlice> expenseCats = [
    _CategorySlice('Comida', 320000, const Color(0xFFFF6B6B)),
    _CategorySlice('Transporte', 140000, const Color(0xFFFFB3B3)),
    _CategorySlice('Otros', 500000, const Color(0xFFFFE3B3)),
  ];

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _name = prefs.getString('displayName') ?? '');
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final greeting = _name.isEmpty ? 'Hola!' : 'Hola, $_name!';

    return Scaffold(
      backgroundColor: pal.fondo,
      body: SafeArea(
        child: Column(
          children: [
            // TOP BAR (simple, sin AppBar clásico)
            _TopBar(
              title: greeting,
              onMenu: () {
                // TODO: abrir drawer o menú
              },
              onBell: () {
                // TODO: notificaciones
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Column(
                  children: [
                    const SizedBox(height: 4),

                    // Logo home
                    Center(
                      child: Image.asset(
                        'assets/logo_app.png', 
                        height: 70,
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Carrusel
                    _DashboardCarousel(
                      controller: _pageCtrl,
                      onPageChanged: (i) => setState(() => _page = i),
                      pages: [
                        _DashboardBarsCard(
                          ingresos: ingresos,
                          egresos: egresos,
                        ),
                        _DashboardRingsCard(
                          ingresosTotal: ingresos,
                          egresosTotal: egresos,
                          incomeCats: incomeCats,
                          expenseCats: expenseCats,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Indicador puntitos
                    _DotsIndicator(
                      count: 2,
                      index: _page,
                    ),

                    const SizedBox(height: 18),

                    // Grid de accesos
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 1.45,
                      children: [
                        _ActionTile(
                          icon: Icons.currency_exchange,
                          label: 'Nuevo movimiento',
                          onTap: () {},
                        ),
                        _ActionTile(
                          icon: Icons.manage_search,
                          label: 'Consultar historial',
                          onTap: () {},
                        ),
                        _ActionTile(
                          icon: Icons.credit_card,
                          label: 'Agregar tarjeta',
                          onTap: () {},
                        ),
                        _ActionTile(
                          icon: Icons.bar_chart,
                          label: 'Resúmenes de tarjetas',
                          onTap: () {},
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),

            // BARRA INFERIOR (la tuya)
            BarraInferior(
              icon: Icons.playlist_add,
              onPressed: () {
                // botón central
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.onMenu,
    required this.onBell,
  });

  final String title;
  final VoidCallback onMenu;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      width: double.infinity,
      color: pal.primario,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: onMenu,
            icon: const Icon(Icons.menu, color: Colors.white),
          ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            onPressed: onBell,
            icon: const Icon(Icons.notifications_none, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _DashboardCarousel extends StatelessWidget {
  const _DashboardCarousel({
    required this.controller,
    required this.pages,
    required this.onPageChanged,
  });

  final PageController controller;
  final List<Widget> pages;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: PageView.builder(
        controller: controller,
        itemCount: pages.length,
        onPageChanged: onPageChanged,
        itemBuilder: (_, i) => pages[i],
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 10 : 7,
          height: active ? 10 : 7,
          decoration: BoxDecoration(
            color: active ? pal.primario : Colors.grey.shade300,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

// ---- Card base con sombra (igual a PIN)
class _SoftCard extends StatelessWidget {
  const _SoftCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.blanco,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.soft,
      ),
      child: child,
    );
  }
}

class _DashboardBarsCard extends StatelessWidget {
  const _DashboardBarsCard({
    required this.ingresos,
    required this.egresos,
  });

  final double ingresos;
  final double egresos;

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tus novedades del mes',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                barGroups: [
                  BarChartGroupData(x: 0, barRods: [
                    BarChartRodData(
                      toY: ingresos,
                      width: 22,
                      color: pal.primario,
                      borderRadius: BorderRadius.circular(6),
                    )
                  ]),
                  BarChartGroupData(x: 1, barRods: [
                    BarChartRodData(
                      toY: egresos,
                      width: 22,
                      color: pal.primario.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(6),
                    )
                  ]),
                ],
                maxY: (ingresos > egresos ? ingresos : egresos) * 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ValueBlock(label: 'Ingresos', value: ingresos),
              _ValueBlock(label: 'Egresos', value: egresos),
            ],
          ),
        ],
      ),
    );
  }
}

class _ValueBlock extends StatelessWidget {
  const _ValueBlock({required this.label, required this.value});

  final String label;
  final double value;

  String _money(double v) => '\$${v.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(_money(value), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _CategorySlice {
  final String name;
  final double value;
  final Color color;
  const _CategorySlice(this.name, this.value, this.color);
}

class _DashboardRingsCard extends StatelessWidget {
  const _DashboardRingsCard({
    required this.ingresosTotal,
    required this.egresosTotal,
    required this.incomeCats,
    required this.expenseCats,
  });

  final double ingresosTotal;
  final double egresosTotal;
  final List<_CategorySlice> incomeCats;
  final List<_CategorySlice> expenseCats;

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tus novedades del mes',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Ring(
                  title: 'Ingresos',
                  total: ingresosTotal,
                  slices: incomeCats,
                ),
                _Ring(
                  title: 'Egresos',
                  total: egresosTotal,
                  slices: expenseCats,
                ),
                // Leyenda simple (como en tu mock)
                _Legend(
                  slices: [
                    ...incomeCats,
                    ...expenseCats,
                  ].take(3).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({
    required this.title,
    required this.total,
    required this.slices,
  });

  final String title;
  final double total;
  final List<_CategorySlice> slices;

  String _money(double v) => '\$${v.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        SizedBox(
          width: 70,
          height: 70,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 24, // ✅ aro (donut)
              sectionsSpace: 2,
              sections: slices.map((s) {
                final pct = total == 0 ? 0 : (s.value / total);
                return PieChartSectionData(
                  value: pct * 100,
                  color: s.color,
                  radius: 14,
                  showTitle: false,
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(_money(total), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.slices});

  final List<_CategorySlice> slices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: slices.map((s) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: s.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                s.name,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: pal.acento,
          borderRadius: BorderRadius.circular(14),
          boxShadow: AppShadows.soft, // ✅ misma sombra PIN
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: pal.primario, size: 34),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: pal.texto,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
