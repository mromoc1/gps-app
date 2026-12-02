import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'brand.dart';
import 'models.dart';

/// Íconos de los marcadores de Google Maps, dibujados una vez al iniciar.
class MarkerIcons {
  static final Map<String, BitmapDescriptor> _cache = {};

  static const double _logical = 40; // tamaño en pantalla (dp)

  // Marcador del vehículo: el pin del logo de RUTA GPS.
  static const double _pinW = 50; // dp (con margen para halo y distintivos)
  static const double _pinH = 52; // dp
  static ui.Image? _pin;

  /// Direcciones en que se dibuja la flecha de movimiento (cada 45°).
  static const int _dirs = 8;

  static Future<void> preload() async {
    final dpr = ui.PlatformDispatcher.instance.views.isNotEmpty
        ? ui.PlatformDispatcher.instance.views.first.devicePixelRatio
        : 3.0;
    final data = await rootBundle.load('assets/marcador.png');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    _pin = (await codec.getNextFrame()).image;
    for (final state in _states) {
      _cache['$state-stop'] = await _vehiclePin(state, null, dpr);
      for (var d = 0; d < _dirs; d++) {
        _cache['$state-$d'] = await _vehiclePin(state, d * 360 / _dirs, dpr);
      }
    }
    _cache['start'] = await _circle(Colors.green.shade600, Icons.play_arrow, dpr, size: 30);
    _cache['end'] = await _circle(Colors.red.shade600, Icons.flag, dpr, size: 30);
    _cache['vertex'] = await _circle(kBrandAccent, Icons.circle, dpr, size: 22);
  }

  static const List<String> _states = ['offline', 'ignition', 'online', 'compromised'];

  /// Pin del vehículo. Estados: en línea (logo a color), motor encendido
  /// (punto verde), desconectado (logo en gris), comprometido (halo rojo y
  /// signo de exclamación). Si avanza, una flechita indica el rumbo.
  /// [compromised]: vehículo marcado como robado o en riesgo; va en rojo
  /// aunque esté desconectado.
  static BitmapDescriptor vehicle(Position p, bool online, {bool compromised = false}) {
    final key = compromised
        ? 'compromised'
        : !online
            ? 'offline'
            : (p.ignition == true ? 'ignition' : 'online');
    final dir = p.speedKmh > 3 ? '${((p.course % 360) / (360 / _dirs)).round() % _dirs}' : 'stop';
    return _cache['$key-$dir'] ?? BitmapDescriptor.defaultMarker;
  }

  /// El pin no gira: el rumbo lo indica la flechita.
  static double rotation(Position p) => 0;

  /// Punto del ícono que va sobre la posición: la punta del pin.
  static const Offset vehicleAnchor = Offset(0.5, 0.97);

  static Future<BitmapDescriptor> _vehiclePin(String state, double? course, double dpr) async {
    final w = _pinW * dpr, h = _pinH * dpr;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final pin = _pin!;
    // El pin ocupa casi todo el alto; queda margen arriba a la derecha para
    // los distintivos.
    final ph = h * 0.88, pw = ph * pin.width / pin.height;
    final dst = Rect.fromLTWH((w - pw) / 2, h - ph, pw, ph);
    final head = Offset(dst.center.dx, dst.top + pw * 0.5); // centro del círculo
    if (state == 'compromised') {
      canvas.drawCircle(head, pw * 0.6,
          Paint()..color = kCompromisedColor.withValues(alpha: 0.35));
    }
    final paint = Paint()..filterQuality = FilterQuality.high;
    if (state == 'offline') {
      paint.colorFilter = const ColorFilter.matrix([
        0.2126, 0.7152, 0.0722, 0, 30,
        0.2126, 0.7152, 0.0722, 0, 30,
        0.2126, 0.7152, 0.0722, 0, 30,
        0, 0, 0, 0.9, 0,
      ]);
    }
    canvas.drawImageRect(pin, Rect.fromLTWH(0, 0, pin.width.toDouble(), pin.height.toDouble()), dst, paint);

    final r = 7.5 * dpr; // radio de los distintivos
    final ring = Paint()..color = Colors.white;
    // Arriba a la derecha: motor encendido (verde) o comprometido (rojo con !).
    final topRight = Offset(dst.right - r * 0.6, dst.top + r * 0.9);
    if (state == 'ignition' || state == 'compromised') {
      canvas.drawCircle(topRight, r, ring);
      canvas.drawCircle(topRight, r - 1.6 * dpr,
          Paint()..color = state == 'ignition' ? Colors.green.shade600 : kCompromisedColor);
      if (state == 'compromised') _glyph(canvas, '!', topRight, r * 1.4, Colors.white, bold: true);
    }
    // Abajo a la derecha: flechita de rumbo cuando avanza.
    if (course != null) {
      final c = Offset(dst.right - r * 0.4, dst.top + pw * 0.95);
      canvas.drawCircle(c, r, ring);
      canvas.drawCircle(c, r - 1.6 * dpr, Paint()..color = kMenuBlue);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(course * math.pi / 180);
      final a = r * 0.55;
      canvas.drawPath(
          Path()
            ..moveTo(0, -a)
            ..lineTo(a * 0.8, a * 0.75)
            ..lineTo(0, a * 0.35)
            ..lineTo(-a * 0.8, a * 0.75)
            ..close(),
          Paint()..color = Colors.white);
      canvas.restore();
    }

    final img = await recorder.endRecording().toImage(w.round(), h.round());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List(), width: _pinW, height: _pinH);
  }

  static void _glyph(Canvas canvas, String text, Offset center, double size, Color color,
      {bool bold = false}) {
    final tp = TextPainter(textDirection: TextDirection.ltr)
      ..text = TextSpan(
        text: text,
        style: TextStyle(
            fontSize: size, color: color, fontWeight: bold ? FontWeight.w900 : null, height: 1),
      )
      ..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  static BitmapDescriptor get start =>
      _cache['start'] ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
  static BitmapDescriptor get end =>
      _cache['end'] ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
  static BitmapDescriptor get vertex =>
      _cache['vertex'] ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);

  static Future<BitmapDescriptor> _circle(Color color, IconData icon, double dpr,
      {double size = _logical}) async {
    final px = size * dpr;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = Offset(px / 2, px / 2);
    final radius = px / 2 - 2 * dpr;

    canvas.drawCircle(center.translate(0, dpr), radius,
        Paint()..color = Colors.black.withValues(alpha: 0.25));
    canvas.drawCircle(center, radius, Paint()..color = Colors.white);
    canvas.drawCircle(center, radius - 3 * dpr, Paint()..color = color);

    final tp = TextPainter(textDirection: TextDirection.ltr)
      ..text = TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: px * 0.5,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
        ),
      )
      ..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));

    final img = await recorder.endRecording().toImage(px.round(), px.round());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.bytes(data!.buffer.asUint8List(), width: size, height: size);
  }
}
