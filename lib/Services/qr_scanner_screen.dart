import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({Key? key}) : super(key: key);

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  MobileScannerController controller = MobileScannerController();
  bool isScanned = false;
  bool isFlashOn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Flash toggle
          IconButton(
            icon: Icon(
              isFlashOn ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
            ),
            onPressed: () {
              controller.toggleTorch();
              setState(() {
                isFlashOn = !isFlashOn;
              });
            },
          ),
          // Camera switch
          IconButton(
            icon: const Icon(Icons.flip_camera_ios, color: Colors.white),
            onPressed: () {
              controller.switchCamera();
            },
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Scanner view
          MobileScanner(
            controller: controller,
            onDetect: (BarcodeCapture capture) {
              if (!isScanned) {
                isScanned = true;
                final List<Barcode> barcodes = capture.barcodes;

                for (final barcode in barcodes) {
                  if (barcode.rawValue != null) {
                    print('QR Code detected: ${barcode.rawValue}');

                    // Return the scanned result and close the screen
                    Navigator.pop(context, barcode.rawValue);
                    break;
                  }
                }
              }
            },
          ),

          // Custom overlay with scanning area
          _buildScannerOverlay(),

          // Bottom controls
          Positioned(
            bottom: 100,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Point your camera at a QR code to scan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, '-1'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Container(
      decoration: ShapeDecoration(
        shape: QRScannerOverlayShape(
          borderColor: Colors.blue,
          borderRadius: 10,
          borderLength: 30,
          borderWidth: 4,
          cutOutSize: 250,
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

// Custom overlay shape for the scanner
class QRScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final Color overlayColor;
  final double borderRadius;
  final double borderLength;
  final double cutOutSize;

  const QRScannerOverlayShape({
    this.borderColor = Colors.red,
    this.borderWidth = 3.0,
    this.overlayColor = const Color.fromRGBO(0, 0, 0, 80),
    this.borderRadius = 0,
    this.borderLength = 40,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(10);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    Path _getLeftTopPath(Rect rect) {
      return Path()
        ..moveTo(rect.left, rect.bottom)
        ..lineTo(rect.left, rect.top + borderRadius)
        ..quadraticBezierTo(rect.left, rect.top, rect.left + borderRadius, rect.top)
        ..lineTo(rect.right, rect.top);
    }

    return _getLeftTopPath(rect)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final width = rect.width;
    final borderWidthSize = width / 2;
    final height = rect.height;
    final borderOffset = borderWidth / 2;
    final _borderLength = borderLength > cutOutSize / 2 + borderWidth * 2
        ? borderWidthSize / 2
        : borderLength;
    final _cutOutSize = cutOutSize < width ? cutOutSize : width - borderOffset;

    final backgroundPaint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;

    final boxPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final cutOutRect = Rect.fromLTWH(
      rect.left + width / 2 - _cutOutSize / 2 + borderOffset,
      rect.top + height / 2 - _cutOutSize / 2 + borderOffset,
      _cutOutSize - borderOffset * 2,
      _cutOutSize - borderOffset * 2,
    );

    canvas
      ..saveLayer(
        rect,
        backgroundPaint,
      )
      ..drawRect(rect, backgroundPaint)
      ..drawRRect(
        RRect.fromRectAndCorners(
          cutOutRect,
          topLeft: Radius.circular(borderRadius),
          topRight: Radius.circular(borderRadius),
          bottomLeft: Radius.circular(borderRadius),
          bottomRight: Radius.circular(borderRadius),
        ),
        boxPaint..blendMode = BlendMode.clear,
      )
      ..restore();

    // Draw border corners
    final _cutOutSize2 = _cutOutSize + borderOffset * 2;
    final _cutOutRect = Rect.fromLTWH(
      rect.left + width / 2 - _cutOutSize2 / 2,
      rect.top + height / 2 - _cutOutSize2 / 2,
      _cutOutSize2,
      _cutOutSize2,
    );

    canvas
    // Top left corner
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          _cutOutRect.left - borderOffset,
          _cutOutRect.top - borderOffset,
          _cutOutRect.left - borderOffset + _borderLength,
          _cutOutRect.top - borderOffset + borderWidth,
          topLeft: Radius.circular(borderRadius),
        ),
        boxPaint,
      )
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          _cutOutRect.left - borderOffset,
          _cutOutRect.top - borderOffset,
          _cutOutRect.left - borderOffset + borderWidth,
          _cutOutRect.top - borderOffset + _borderLength,
          topLeft: Radius.circular(borderRadius),
        ),
        boxPaint,
      )
    // Top right corner
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          _cutOutRect.right + borderOffset - _borderLength,
          _cutOutRect.top - borderOffset,
          _cutOutRect.right + borderOffset,
          _cutOutRect.top - borderOffset + borderWidth,
          topRight: Radius.circular(borderRadius),
        ),
        boxPaint,
      )
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          _cutOutRect.right + borderOffset - borderWidth,
          _cutOutRect.top - borderOffset,
          _cutOutRect.right + borderOffset,
          _cutOutRect.top - borderOffset + _borderLength,
          topRight: Radius.circular(borderRadius),
        ),
        boxPaint,
      )
    // Bottom left corner
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          _cutOutRect.left - borderOffset,
          _cutOutRect.bottom + borderOffset - borderWidth,
          _cutOutRect.left - borderOffset + _borderLength,
          _cutOutRect.bottom + borderOffset,
          bottomLeft: Radius.circular(borderRadius),
        ),
        boxPaint,
      )
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          _cutOutRect.left - borderOffset,
          _cutOutRect.bottom + borderOffset - _borderLength,
          _cutOutRect.left - borderOffset + borderWidth,
          _cutOutRect.bottom + borderOffset,
          bottomLeft: Radius.circular(borderRadius),
        ),
        boxPaint,
      )
    // Bottom right corner
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          _cutOutRect.right + borderOffset - _borderLength,
          _cutOutRect.bottom + borderOffset - borderWidth,
          _cutOutRect.right + borderOffset,
          _cutOutRect.bottom + borderOffset,
          bottomRight: Radius.circular(borderRadius),
        ),
        boxPaint,
      )
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          _cutOutRect.right + borderOffset - borderWidth,
          _cutOutRect.bottom + borderOffset - _borderLength,
          _cutOutRect.right + borderOffset,
          _cutOutRect.bottom + borderOffset,
          bottomRight: Radius.circular(borderRadius),
        ),
        boxPaint,
      );
  }

  @override
  ShapeBorder scale(double t) {
    return QRScannerOverlayShape(
      borderColor: borderColor,
      borderWidth: borderWidth,
      overlayColor: overlayColor,
    );
  }
}