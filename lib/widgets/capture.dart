import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/format.dart';
import 'brand.dart';

/// Finger signature box. Call [SignatureController.toPngFile] to save it for upload.
class SignatureController extends ChangeNotifier {
  final List<List<Offset>> strokes = [];
  Size _size = Size.zero;

  bool get isEmpty => strokes.every((s) => s.length < 2);

  void clear() {
    strokes.clear();
    notifyListeners();
  }

  void _start(Offset p) {
    strokes.add([p]);
    notifyListeners();
  }

  void _add(Offset p) {
    if (strokes.isEmpty) return;
    strokes.last.add(p);
    notifyListeners();
  }

  /// Black ink on white, written to the app's temp folder. Null when nothing is drawn.
  Future<String?> toPngFile() async {
    if (isEmpty || _size == Size.zero) return null;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Offset.zero & _size);
    canvas.drawRect(Offset.zero & _size, Paint()..color = Colors.white);
    _paintStrokes(canvas, strokes, Colors.black);
    final image = await recorder.endRecording().toImage(_size.width.ceil(), _size.height.ceil());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return null;
    final file = File('${Directory.systemTemp.path}/signature_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    return file.path;
  }
}

void _paintStrokes(Canvas canvas, List<List<Offset>> strokes, Color color) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = 2.6
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  for (final s in strokes) {
    if (s.length < 2) continue;
    final path = Path()..moveTo(s.first.dx, s.first.dy);
    for (final p in s.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, paint);
  }
}

class SignaturePad extends StatelessWidget {
  const SignaturePad({super.key, required this.controller, this.height = 130});

  final SignatureController controller;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Container(
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFC9D2E0), width: 1.2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            children: [
              Positioned.fill(
                child: LayoutBuilder(builder: (context, box) {
                  controller._size = Size(box.maxWidth, box.maxHeight);
                  // Raw pointer events capture every stroke direction (for the ink). The
                  // EagerGestureRecognizer wins the gesture arena the instant a finger lands on
                  // the pad, so an ancestor scroll view (the Add-Customer form ListView) can NEVER
                  // steal the drag and scroll the page while the customer is signing.
                  return RawGestureDetector(
                    behavior: HitTestBehavior.opaque,
                    gestures: <Type, GestureRecognizerFactory>{
                      EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                        () => EagerGestureRecognizer(),
                        (instance) {},
                      ),
                    },
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (e) => controller._start(e.localPosition),
                      onPointerMove: (e) => controller._add(e.localPosition),
                      child: CustomPaint(size: Size.infinite, painter: _SignaturePainter(controller.strokes)),
                    ),
                  );
                }),
              ),
              if (controller.isEmpty)
                const IgnorePointer(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.draw_outlined, size: 34, color: Color(0xFF8A97AB)),
                        SizedBox(height: 6),
                        Text('Tap to add signature', style: TextStyle(fontSize: 13.5, color: Color(0xFF8A97AB))),
                      ],
                    ),
                  ),
                ),
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: const Color(0xFF071735),
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: controller.clear,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.delete_outline_rounded, size: 16, color: Brand.gold),
                        SizedBox(width: 5),
                        Text('Clear', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Brand.gold)),
                      ]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.strokes);
  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) => _paintStrokes(canvas, strokes, const Color(0xFF07182E));

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}

/// Full-screen camera that returns the first valid 15-digit IMEI it reads
/// (barcode on the box, or the *#06# screen of the phone).
Future<String?> scanImei(BuildContext context, {String title = 'Scan IMEI'}) {
  return Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => _ImeiScanner(title: title)));
}

class _ImeiScanner extends StatefulWidget {
  const _ImeiScanner({required this.title});
  final String title;

  @override
  State<_ImeiScanner> createState() => _ImeiScannerState();
}

class _ImeiScannerState extends State<_ImeiScanner> {
  final controller = MobileScannerController(formats: const [BarcodeFormat.code128, BarcodeFormat.code39, BarcodeFormat.ean13, BarcodeFormat.qrCode, BarcodeFormat.dataMatrix]);
  bool done = false;
  String? lastBad;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (done) return;
    for (final b in capture.barcodes) {
      final raw = b.rawValue ?? '';
      // A QR on the *#06# screen can hold several IMEIs; take the first valid 15-digit run.
      for (final m in RegExp(r'\d{15}').allMatches(raw)) {
        final v = m.group(0)!;
        if (isValidImei(v)) {
          done = true;
          Navigator.of(context).pop(v);
          return;
        }
      }
      if (raw.isNotEmpty && raw != lastBad) setState(() => lastBad = raw);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Brand.bg, foregroundColor: Colors.white, title: Text(widget.title)),
      body: Stack(
        children: [
          MobileScanner(controller: controller, onDetect: _onDetect),
          Center(
            child: Container(
              width: 300,
              height: 140,
              decoration: BoxDecoration(border: Border.all(color: Brand.gold, width: 2.5), borderRadius: BorderRadius.circular(14)),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 40,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xCC071735), borderRadius: BorderRadius.circular(12)),
              child: Text(
                lastBad == null
                    ? 'Point at the IMEI barcode on the box, or dial *#06# on the phone and scan it.'
                    : 'That code isn’t an IMEI ($lastBad). Try the barcode marked IMEI.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
