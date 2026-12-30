import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/llm_service.dart';
import '../services/model_manager.dart';
import '../services/chat_storage_service.dart';
import '../services/local_api_server_service.dart';
import '../services/wakelock_service.dart';
import '../services/log_service.dart';
import '../services/background_optimizer_service.dart';
import '../services/navi_audio_service.dart';
import '../routes/app_routes.dart';

/// Copland OS Enterprise Boot Splash (ported from Senka07/copland-os plymouth).
/// Exact 5-phase timeline:
///   0.00–0.40s : Vertical cyan/white light slit (fenda)
///   0.40–0.95s : Expanding radial light burst (estouro)
///   0.95–2.60s : Copland Eye logo + "Copland OS Enterprise" wordmark
///   2.60–2.80s : White flash transition
///   2.80–4.80s+: Glowing concentric Iris + 4 rotating 3D wireframes +
///                diagonal watermark + "Authorize User" / "Welecom!"
class SplashScreen extends StatefulWidget {
  /// Optional fixed timeline position (in seconds) for static preview/golden capture.
  final double? previewElapsed;

  const SplashScreen({super.key, this.previewElapsed});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Exact Copland OS palette from Senka07/copland-os/plymouth/gerar-assets.py
  static const _bgColor = Color(0xFF00000B);
  static const _azul = Color(0xFF23275D);
  static const _irisC = Color(0xFF446093);
  static const _fio = Color(0xFF628BBB);
  static const _marca = Color(0xFF7FD8E8);
  static const _branco = Color(0xFFEDF7FF);
  static const _statusCyan = Color(0xFFA3F5FA);

  // Choreographed timeline (seconds) synced beat-for-beat with "Present Day, Present Time! Hahaha!":
  //   0.00–0.80s : Static hiss -> vertical light slit (fenda)
  //   0.80–1.60s : Radial light burst (estouro)
  //   1.60–4.00s : "Present day..." -> Copland Eye logo + wordmark
  //   4.00–4.35s : White flash right before "Present time..."
  //   4.35–5.90s : "Present time..." -> Glowing Iris + 3D wireframes + login grid
  //   5.90–8.80s : "Hahahaha!" -> "Authorize User / Welecom!" + smooth fade into NAVI
  static const double _tFenda = 0.80;
  static const double _tEstou = 1.60;
  static const double _tLogo = 4.00;
  static const double _tFlash = 4.35;
  static const double _tAuth = 5.90;
  static const double _minBootDuration = 8.80;

  AnimationController? _ticker;
  final Stopwatch _stopwatch = Stopwatch();
  double _elapsed = 0.0;

  String _status = 'Initializing Copland kernel...';
  bool _servicesReady = false;
  bool _navigated = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    if (widget.previewElapsed != null) {
      _elapsed = widget.previewElapsed!;
      _status = 'Connected to The Wired.';
      _servicesReady = true;
      return;
    }
    _stopwatch.start();
    // Play "Present Day, Present Time! Hahaha!" right as the boot animation starts
    NaviAudioService.playIntro(onlyOnce: true);
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(_onTick);
    _ticker?.repeat();
    _initApp();
  }

  void _onTick() {
    if (!mounted) return;
    setState(() {
      _elapsed = _stopwatch.elapsedMilliseconds / 1000.0;
    });
    if (_servicesReady && _elapsed >= _minBootDuration && !_navigated) {
      _enterHome();
    }
  }

  Future<void> _initApp() async {
    try {
      final log = Get.find<LogService>()..init();

      _setStatus('Mounting local storage...');
      log.info('Initializing storage...', source: 'Splash');
      await Get.find<ChatStorageService>().init();

      _setStatus('Scanning neural model catalog...');
      log.info('Loading model catalog...', source: 'Splash');
      await Get.find<ModelManager>().init();

      _setStatus('Initializing llama.cpp inference engine...');
      log.info('Preparing AI engine...', source: 'Splash');
      await Get.find<LlmService>().init();

      _setStatus('Binding Wired local API...');
      log.info('Preparing local API...', source: 'Splash');
      await Get.find<LocalApiServerService>().init();

      _setStatus('Activating background daemons...');
      log.info('Setting up background services...', source: 'Splash');
      await Get.find<WakelockService>().init();

      _setStatus('Connected to The Wired.');
      log.info('All services initialized successfully', source: 'Splash');

      if (mounted) {
        await BackgroundOptimizerService.checkAndPrompt(context);
      }

      _servicesReady = true;
      if (_elapsed >= _minBootDuration && !_navigated) {
        _enterHome();
      }
    } catch (e) {
      _initError = 'Error: $e';
      _setStatus('Error: $e');
      try {
        Get.find<LogService>().error('Init failed: $e', source: 'Splash');
      } catch (_) {}
    }
  }

  void _setStatus(String s) {
    if (!mounted) return;
    setState(() => _status = s);
  }

  void _enterHome({bool skipped = false}) {
    if (_navigated || !mounted) return;
    _navigated = true;
    _ticker?.stop();
    _stopwatch.stop();
    if (skipped) {
      NaviAudioService.stop();
    }
    Get.offAllNamed(AppRoutes.home);
  }

  double _smoothstep(double a, double b, double x) {
    if (x <= a) return 0.0;
    if (x >= b) return 1.0;
    final f = (x - a) / (b - a);
    return f * f * (3.0 - 2.0 * f);
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _elapsed;
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    // Opacity calculations ported directly from copland.script
    double fendaOp = 0.0;
    double estouOp = 0.0;
    double estouScale = 0.35;
    double logoOp = 0.0;
    double wordOp = 0.0;
    double flashOp = 0.0;
    double loginOp = 0.0;
    double rotulosOp = 0.0;
    double authOp = 0.0;

    if (t < _tFenda) {
      fendaOp = _smoothstep(0.02, _tFenda, t);
    } else if (t < _tEstou) {
      final k = _smoothstep(_tFenda, _tEstou, t);
      fendaOp = 1.0 - k;
      estouOp = 1.0;
      estouScale = 0.35 + k * 1.25; // smooth 0.35 -> 1.60
    } else if (t < _tLogo) {
      final k = _smoothstep(_tEstou, _tEstou + 0.65, t);
      estouOp = 1.0 - k * 0.70;
      estouScale = 1.60;
      logoOp = k;
      wordOp = _smoothstep(_tEstou + 0.25, _tEstou + 0.90, t);
    } else if (t < _tFlash) {
      final k = ((t - _tLogo) / (_tFlash - _tLogo)).clamp(0.0, 1.0);
      final p = (1.0 - 2.0 * k).abs();
      flashOp = 1.0 - p;
      estouOp = 0.30 * (1.0 - k);
      estouScale = 1.60;
      logoOp = 1.0 - k;
      wordOp = 1.0 - k;
    } else {
      loginOp = 1.0;
      rotulosOp = _smoothstep(_tFlash, _tFlash + 0.50, t);
      authOp = _smoothstep(_tAuth, _tAuth + 0.50, t);
    }

    final wireframePhase = (t - _tFlash).clamp(0.0, 9999.0) * 1.85;

    return Scaffold(
      backgroundColor: _bgColor,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_servicesReady && _initError == null) {
            _enterHome(skipped: true);
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Phase 5: Iris + 3D Rotating Wireframes + Watermark + Grid ──
            if (loginOp > 0)
              CustomPaint(
                painter: _CoplandLoginPainter(
                  phase: wireframePhase,
                  rotulosOpacity: rotulosOp,
                  authOpacity: authOp,
                  bgColor: _bgColor,
                  azul: _azul,
                  irisC: _irisC,
                  fio: _fio,
                  marca: _marca,
                  branco: _branco,
                ),
              ),

            // ── Phase 2–3: Radial Light Burst (estouro) ──
            if (estouOp > 0)
              Center(
                child: Opacity(
                  opacity: estouOp.clamp(0.0, 1.0),
                  child: Container(
                    width: h * estouScale,
                    height: h * estouScale,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Color(0xF28CC7FF),
                          Color(0xB32E57D9),
                          Color(0x0000000D),
                        ],
                        stops: [0.0, 0.35, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

            // ── Phase 1: Vertical Light Slit (fenda) ──
            if (fendaOp > 0)
              Center(
                child: Opacity(
                  opacity: fendaOp.clamp(0.0, 1.0),
                  child: Container(
                    width: h * 0.045,
                    height: h * 0.22,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0x0073B8FF),
                          Color(0xFFD9F2FF),
                          Color(0x0073B8FF),
                        ],
                        stops: [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

            // ── Phase 3: Copland Eye Logo + Wordmark ──
            if (logoOp > 0)
              Align(
                alignment: Alignment.center,
                child: Opacity(
                  opacity: logoOp.clamp(0.0, 1.0),
                  child: Image.asset(
                    'assets/copland_logo.png',
                    height: h * 0.38,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            if (wordOp > 0)
              Positioned(
                left: 0,
                right: 0,
                top: h * 0.72,
                child: Opacity(
                  opacity: wordOp.clamp(0.0, 1.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Copland OS Enterprise',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: (w * 0.038).clamp(24.0, 46.0),
                          color: _branco,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Product By Tachibana Lab.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontStyle: FontStyle.italic,
                          fontSize: (w * 0.018).clamp(13.0, 20.0),
                          color: _marca.withValues(alpha: 0.85),
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // ── Phase 4: White Flash ──
            if (flashOp > 0)
              IgnorePointer(
                child: Container(
                  color: _branco.withValues(alpha: flashOp.clamp(0.0, 1.0)),
                ),
              ),

            // ── Smooth cinematic fade-out into NAVI (8.35s -> 8.80s) ──
            if (t > 8.35)
              IgnorePointer(
                child: Container(
                  color: _bgColor.withValues(
                    alpha: _smoothstep(8.35, _minBootDuration, t).clamp(0.0, 1.0),
                  ),
                ),
              ),

            // ── Bottom Live Kernel / Init Status (matching plymouth status()) ──
            Positioned(
              left: 24,
              right: 24,
              bottom: h * 0.06,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _status,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Consolas',
                      fontSize: 13,
                      color: _initError != null
                          ? Colors.redAccent
                          : _statusCyan.withValues(alpha: 0.90),
                      letterSpacing: 0.6,
                    ),
                  ),
                  if (_servicesReady && _initError == null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Click anywhere to enter The Wired',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Consolas',
                        fontSize: 11,
                        color: _marca.withValues(alpha: 0.45),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoplandLoginPainter extends CustomPainter {
  final double phase;
  final double rotulosOpacity;
  final double authOpacity;
  final Color bgColor;
  final Color azul;
  final Color irisC;
  final Color fio;
  final Color marca;
  final Color branco;

  const _CoplandLoginPainter({
    required this.phase,
    required this.rotulosOpacity,
    required this.authOpacity,
    required this.bgColor,
    required this.azul,
    required this.irisC,
    required this.fio,
    required this.marca,
    required this.branco,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.513;
    final cy = h * 0.50;
    final minDim = math.min(w, h);
    final r = minDim * 0.29;

    // 1. Background fill
    canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);

    // 2. Concentric Iris + Ambient Glow + Eye Curves (from gerar-assets.py)
    final outerGlowRect = Rect.fromCircle(center: Offset(cx, cy), radius: r * 1.7);
    final outerGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          irisC.withValues(alpha: 0.42),
          azul.withValues(alpha: 0.30),
          bgColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(outerGlowRect);
    canvas.drawCircle(Offset(cx, cy), r * 1.7, outerGlow);

    for (int i = 0; i < 9; i++) {
      final f = 1.0 - i / 9.0;
      final claro = (i % 2 == 0);
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, r * 0.085)
        ..color = (claro ? irisC : azul).withValues(
          alpha: (claro ? 0.55 : 0.85) * (0.45 + 0.55 * f),
        );
      canvas.drawCircle(Offset(cx, cy), r * f, ringPaint);
    }

    final coreRect = Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.22);
    final coreGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xF28CBFFF),
          irisC.withValues(alpha: 0.0),
        ],
      ).createShader(coreRect);
    canvas.drawCircle(Offset(cx, cy), r * 0.22, coreGlow);

    final eyeCurvePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = fio.withValues(alpha: 0.34);
    for (final s in [1.0, -1.0]) {
      final path = Path()
        ..moveTo(cx - r * 1.75, cy)
        ..cubicTo(
          cx - r * 0.8,
          cy - s * r * 1.15,
          cx + r * 0.8,
          cy - s * r * 1.15,
          cx + r * 1.75,
          cy,
        );
      canvas.drawPath(path, eyeCurvePaint);
    }

    // 3. Four 3D Rotating Wireframe Ellipses (fios from gerar-assets.py)
    const rings = [
      (0.72, 0.22, 1.0, 0.0),
      (0.62, 0.68, -0.7, 2.1),
      (0.85, 1.15, 0.45, 4.2),
      (0.50, 0.95, -0.32, 1.2),
    ];

    for (final ring in rings) {
      final raio = ring.$1;
      final incl = ring.$2;
      final vel = ring.$3;
      final f0 = ring.$4;
      final ang = phase * vel + f0;

      final cosIncl = math.cos(incl);
      final sinIncl = math.sin(incl);
      final cosAng = math.cos(ang);
      final sinAng = math.sin(ang);

      final pts = <Offset>[];
      final zs = <double>[];
      const steps = 96;
      for (int i = 0; i <= steps; i++) {
        final b = i * 2.0 * math.pi / steps;
        double x = math.cos(b);
        double y = math.sin(b);
        double z = 0.0;

        final y1 = y * cosIncl - z * sinIncl;
        final z1 = y * sinIncl + z * cosIncl;
        y = y1;
        z = z1;

        final x2 = x * cosAng - z * sinAng;
        final z2 = x * sinAng + z * cosAng;
        x = x2;
        z = z2;

        pts.add(Offset(cx + x * minDim * raio, cy - y * minDim * raio));
        zs.add(z);
      }

      for (final pass in [(3.2, 0.22), (1.0, 1.0)]) {
        final lw = pass.$1;
        final al = pass.$2;
        final segPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = lw;
        for (int i = 0; i < pts.length - 1; i++) {
          final d = (zs[i] + zs[i + 1]) * 0.5;
          final alpha = (al * (0.22 + 0.78 * (d * 0.5 + 0.5))).clamp(0.0, 1.0);
          segPaint.color = fio.withValues(alpha: alpha);
          canvas.drawLine(pts[i], pts[i + 1], segPaint);
        }
      }
    }

    // 4. Diagonal "Copland OS Enterprise / Product by Tachibana Lab." watermark
    canvas.save();
    canvas.translate(w * 0.035, h * 0.72);
    canvas.rotate(-math.pi / 4);
    final titleTp = _layoutText(
      'Copland OS Enterprise',
      fontSize: h * 0.047,
      color: marca.withValues(alpha: 0.80),
    );
    titleTp.paint(canvas, Offset(0, -titleTp.height * 0.8));

    final underlinePaint = Paint()
      ..color = marca.withValues(alpha: 0.80)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(0, h * 0.010),
      Offset(titleTp.width, h * 0.010),
      underlinePaint,
    );

    final subTp = _layoutText(
      'Product by Tachibana Lab.',
      fontSize: h * 0.027,
      color: marca.withValues(alpha: 0.66),
      italic: true,
    );
    subTp.paint(canvas, Offset(titleTp.width * 0.42, h * 0.022));
    canvas.restore();

    // 5. Login Grid & Labels ("Set Login User Name", "kernel User", "Voice Wave")
    if (rotulosOpacity > 0) {
      final gridPaint = Paint()
        ..color = fio.withValues(alpha: 0.30 * rotulosOpacity)
        ..strokeWidth = 1.0;
      for (final fx in [0.30, 0.62]) {
        canvas.drawLine(Offset(w * fx, h * 0.18), Offset(w * fx, h * 0.80), gridPaint);
      }
      canvas.drawLine(Offset(w * 0.14, h * 0.26), Offset(w * 0.92, h * 0.26), gridPaint);

      final lblColor = branco.withValues(alpha: 0.95 * rotulosOpacity);
      _paintText(canvas, 'Set Login User Name', Offset(w * 0.225, h * 0.220), h * 0.030, lblColor);
      _paintText(canvas, 'kernel User', Offset(w * 0.660, h * 0.220), h * 0.030, lblColor);
      _paintText(canvas, 'Voice Wave', Offset(w * 0.395, h * 0.335), h * 0.028, lblColor);
    }

    // 6. "Authorize User" + "Welecom!" (iconic Lain spelling)
    if (authOpacity > 0) {
      final authColor = branco.withValues(alpha: authOpacity);
      final authTp = _layoutText('Authorize User', fontSize: h * 0.072, color: authColor);
      authTp.paint(canvas, Offset(w * 0.50 - authTp.width / 2, h * 0.255));

      _paintText(
        canvas,
        'Welecom!',
        Offset(w * 0.635, h * 0.330),
        h * 0.030,
        branco.withValues(alpha: 0.90 * authOpacity),
      );
    }
  }

  TextPainter _layoutText(
    String text, {
    required double fontSize,
    required Color color,
    bool italic = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Georgia',
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          fontSize: fontSize.clamp(10.0, 72.0),
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return tp;
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset offset,
    double fontSize,
    Color color,
  ) {
    final tp = _layoutText(text, fontSize: fontSize, color: color);
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CoplandLoginPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.rotulosOpacity != rotulosOpacity ||
      oldDelegate.authOpacity != authOpacity;
}
