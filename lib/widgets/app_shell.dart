import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../routes.dart';

export '../screens/login_page.dart' show AppShell;

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const Color senaGreen = Color(0xFF39A900);
  static const Color darkGreen = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      // Menú desplegable a la derecha
      endDrawer: _buildEndDrawer(context),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            SvgPicture.asset(
              'assets/images/logo-sena-verde-complementario-svg-2022.svg',
              width: 28,
              height: 28,
            ),
            const SizedBox(width: 8),
            const Text(
              'Avisena Cool',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          // Botón "Iniciar sesión"
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.login);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: senaGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Iniciar sesión',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          // Icono Menú Hamburguesa
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.black87),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Banner Principal con Imagen y Texto
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 420,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(
                        'assets/images/hero_chickens.jpg',
                      ), // Ajusta la ruta de tu imagen
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.black.withOpacity(0.65),
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '¡Bienvenido!\nControla tu producción de huevos de forma eficiente. Gestiona tus lotes y monitorea la salud de tus aves.\n¡Tu éxito avícola a un toque de distancia!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                            shadows: [
                              Shadow(color: Colors.black45, blurRadius: 6),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Tarjeta informativa "Todo lo que necesitas para tu galpón"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Todo lo que necesitas para tu galpón',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nuestras herramientas digitales están diseñadas para mejorar la eficiencia operativa y el control total de tu producción desde la palma de tu mano.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Iconos de acción rápidos
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildActionButton(Icons.share_outlined, () {}),
                        const SizedBox(width: 16),
                        _buildActionButton(Icons.mail_outline, () {}),
                        const SizedBox(width: 16),
                        _buildActionButton(Icons.language, () {}),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Footer
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _footerLink('Términos de Servicio'),
                      _footerDot(),
                      _footerLink('Privacidad'),
                      _footerDot(),
                      _footerLink('Soporte Técnico'),
                      _footerDot(),
                      _footerLink('Blog Avícola'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '© 2026 Avisena Cool • Granja Digital SENA.',
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Innovación sostenible para la industria avícola.',
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget auxiliar para botones de redes/contacto circulares
  Widget _buildActionButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: Color(0xFFF0F4F8),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF4A5568)),
      ),
    );
  }

  // Menú Drawer Lateral Izquierdo/Derecho
  Widget _buildEndDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera del Drawer
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Avisena Cool',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'GRANJA DIGITAL',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: senaGreen,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Opciones del Menú
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  // Opción activa "Inicio"
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.home_outlined,
                        color: senaGreen,
                      ),
                      title: const Text(
                        'Inicio',
                        style: TextStyle(
                          color: senaGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      dense: true,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ListTile(
                    leading: Icon(
                      Icons.headset_mic_outlined,
                      color: const Color.fromARGB(255, 201, 94, 94),
                    ),
                    title: Text(
                      'Contacto',
                      style: TextStyle(color: Colors.grey[800], fontSize: 14),
                    ),
                    dense: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.article_outlined,
                      color: Colors.grey[700],
                    ),
                    title: Text(
                      'Blog de Artículos',
                      style: TextStyle(color: Colors.grey[800], fontSize: 14),
                    ),
                    dense: true,
                    onTap: () => Navigator.pop(context),
                  ),
                  ListTile(
                    leading: Icon(Icons.info_outline, color: Colors.grey[700]),
                    title: Text(
                      'Acerca de Nosotros',
                      style: TextStyle(color: Colors.grey[800], fontSize: 14),
                    ),
                    dense: true,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footerLink(String text) {
    return Text(text, style: TextStyle(color: Colors.grey[600], fontSize: 11));
  }

  Widget _footerDot() {
    return Text('•', style: TextStyle(color: Colors.grey[400], fontSize: 11));
  }
}
