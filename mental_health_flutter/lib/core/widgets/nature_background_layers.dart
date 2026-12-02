import 'dart:math';
import 'package:flutter/material.dart';
import 'package:mental_health_flutter/core/theme/nivara_theme.dart';


// Layer 6, 8, 9: Leaves, Fireflies, Pollen
class ParticlePainter extends CustomPainter {
  final double time;
  
  static final Paint _fireflyPaint = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

  static final Paint _leafPaint = Paint()
    ..color = NivaraTheme.healingOrange.withOpacity(0.6)
    ..style = PaintingStyle.fill;
    
  static final Paint _pollenPaint = Paint()
    ..color = Colors.white.withOpacity(0.5)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
    
  static final Path _leafPath = Path()
    ..moveTo(0, -5)
    ..quadraticBezierTo(5, 0, 0, 5)
    ..quadraticBezierTo(-5, 0, 0, -5);

  ParticlePainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(42); 

    // Fireflies (Golden glowing)
    for (int i = 0; i < 20; i++) {
      double startX = rand.nextDouble() * size.width;
      double startY = rand.nextDouble() * size.height;
      double speed = rand.nextDouble() * 0.5 + 0.5;
      
      double moveX = sin(time * speed + i) * 30;
      double moveY = cos(time * speed + i) * 20 - (time * 15 * speed) % size.height;
      
      double finalY = startY + moveY;
      if (finalY < 0) finalY += size.height;
      
      double opacityMult = (sin(time * 3 + i) + 1) / 2;
      _fireflyPaint.color = NivaraTheme.healingOrangeLight.withOpacity(0.3 + 0.5 * opacityMult);
      
      canvas.drawCircle(Offset(startX + moveX, finalY), rand.nextDouble() * 2 + 1.5, _fireflyPaint);
    }

    // Leaves (Darker, slightly larger, rotating)
    for (int i = 0; i < 8; i++) {
      double startX = rand.nextDouble() * size.width;
      double startY = rand.nextDouble() * size.height;
      double speed = rand.nextDouble() * 1.5 + 1.0;
      
      double moveX = (time * 40 * speed) % size.width; 
      double moveY = sin(time * 2 + i) * 50 + (time * 20 * speed) % size.height;
      
      double finalX = startX + moveX;
      if (finalX > size.width) finalX -= size.width;
      double finalY = startY + moveY;
      if (finalY > size.height) finalY -= size.height;
      
      canvas.save();
      canvas.translate(finalX, finalY);
      canvas.rotate(time * speed + i);
      
      canvas.drawPath(_leafPath, _leafPaint);
      canvas.restore();
    }
    
    // Pollen (Tiny blurred circles floating up)
    for (int i = 0; i < 25; i++) {
      double startX = rand.nextDouble() * size.width;
      double startY = rand.nextDouble() * size.height;
      
      double moveY = -(time * 20 * (rand.nextDouble() + 0.5)) % size.height;
      double moveX = sin(time + i) * 10;
      
      double finalY = startY + moveY;
      if (finalY < 0) finalY += size.height;
      
      canvas.drawCircle(Offset(startX + moveX, finalY), rand.nextDouble() * 1.5, _pollenPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => oldDelegate.time != time;
}

// Layer 7: Birds (Flock occasionally)
class BirdsPainter extends CustomPainter {
  final double time;
  
  static final Paint _birdPaint = Paint()
    ..color = NivaraTheme.textDarkCharcoal.withOpacity(0.4)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  BirdsPainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    // A flock happens every 20 seconds. 
    double cycle = time % 20.0;
    if (cycle > 5.0) return; // Only visible for 5 seconds

    double progressX = (cycle / 5.0) * size.width * 1.5 - (size.width * 0.2);
    double baseY = size.height * 0.2;

    final path = Path();
    for(int i=0; i<5; i++) {
      double offsetX = i * 20.0;
      double offsetY = i * 15.0 * (i % 2 == 0 ? 1 : -1);
      
      double birdX = progressX - offsetX;
      double birdY = baseY + offsetY + sin(time * 2 + i) * 10;
      
      if (birdX > 0 && birdX < size.width) {
        // Draw simple 'V' bird shape with flapping wings
        double flap = sin(time * 15 + i) * 5;
        path.moveTo(birdX - 8, birdY - flap);
        path.quadraticBezierTo(birdX - 4, birdY, birdX, birdY + flap.abs() * 0.5);
        path.quadraticBezierTo(birdX + 4, birdY, birdX + 8, birdY - flap);
      }
    }
    
    // Draw all birds with a single path
    canvas.drawPath(path, _birdPaint);
  }

  @override
  bool shouldRepaint(covariant BirdsPainter oldDelegate) => oldDelegate.time != time;
}
