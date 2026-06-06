import 'package:flutter/material.dart';

class MapPin {
  final String title;
  final String description;
  final double x; // Posición porcentual horizontal (0.0 a 1.0)
  final double y; // Posición porcentual vertical (0.0 a 1.0)

  const MapPin({
    required this.title,
    required this.description,
    required this.x,
    required this.y,
  });

  factory MapPin.fromJson(Map<String, dynamic> json) {
    return MapPin(
      title: json['title']?.toString() ?? 'Point of Interest',
      description: json['description']?.toString() ?? '',
      x: double.tryParse(json['x']?.toString() ?? '0.5') ?? 0.5,
      y: double.tryParse(json['y']?.toString() ?? '0.5') ?? 0.5,
    );
  }
}

class InteractiveMapPlaceholderWidget extends StatelessWidget {
  final String title;
  final List<MapPin> pins;
  final Function(MapPin pin)? onPinTap;

  const InteractiveMapPlaceholderWidget({
    super.key,
    required this.title,
    required this.pins,
    this.onPinTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        Card(
          elevation: 3,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox(
            height: 200,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // Mapa estilizado (imagen abstracta de fondo simulando cuadrícula urbana)
                    Positioned.fill(
                      child: Container(
                        color: const Color(0xFFE8ECEF),
                        child: CustomPaint(painter: MapGridPainter()),
                      ),
                    ),
                    // Pines dinámicos
                    ...pins.map((pin) {
                      // Clamp coordinates between 0 and 1 to prevent overflow
                      final clampedX = pin.x.clamp(0.0, 1.0);
                      final clampedY = pin.y.clamp(0.0, 1.0);

                      return Positioned(
                        left: clampedX * (constraints.maxWidth - 48),
                        top: clampedY * (constraints.maxHeight - 48),
                        child: GestureDetector(
                      onTap: () {
                        if (onPinTap != null) onPinTap!(pin);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${pin.title}: ${pin.description}'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Tooltip(
                        message: pin.title,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                pin.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.location_on,
                              color: Colors.redAccent,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                // Brújula o control de UI de mapa
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: FloatingActionButton.small(
                    heroTag: 'map_recenter',
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blueAccent,
                    onPressed: () {},
                    child: const Icon(Icons.my_location),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
      ],
    );
  }
}

// Pintor personalizado para dar aspecto de mapa abstracto
class MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2;

    // Dibujar algunas calles ficticias cruzando
    canvas.drawLine(
      Offset(0, size.height * 0.3),
      Offset(size.width, size.height * 0.4),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.7),
      Offset(size.width, size.height * 0.6),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.2, 0),
      Offset(size.width * 0.4, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.7, 0),
      Offset(size.width * 0.6, size.height),
      paint,
    );

    // Dibujar un parque (círculo verde translúcido)
    final parkPaint = Paint()
      ..color = Colors.green.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      45,
      parkPaint,
    );

    // Un río (línea azul ancha curvada)
    final riverPaint = Paint()
      ..color = Colors.lightBlue.withValues(alpha: 0.2)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, size.height * 0.1)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.8,
        size.width,
        size.height * 0.2,
      );
    canvas.drawPath(path, riverPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
