import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sawa_app/core/configs/constants/app_colors.dart';
import 'package:sawa_app/core/configs/dependency_injection/service_locator.dart';
import 'package:sawa_app/features/partners/presentation/cubits/scanner_cubit.dart';

class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ScannerCubit>(),
      child: const _ScannerView(),
    );
  }
}

class _ScannerView extends StatefulWidget {
  const _ScannerView();

  @override
  State<_ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<_ScannerView> {
  late final MobileScannerController _controller;
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    final code = capture.barcodes.firstOrNull?.displayValue;
    if (code == null || code.isEmpty) return;

    setState(() => _handled = true);
    context.read<ScannerCubit>().processQrCode(code);
  }

  void _reset() {
    setState(() => _handled = false);
    context.read<ScannerCubit>().reset();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scanArea = size.width * 0.68;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'مسح الباركود',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on_rounded, color: Colors.white),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: BlocListener<ScannerCubit, ScannerState>(
        listener: (context, state) {
          if (state is ScannerSuccess) {
            _showResultDialog(
              context,
              success: true,
              message: state.isRedeem
                    ? 'تم استرداد "${state.rewardTitle}" بنجاح!\nتم خصم ${state.cost} نقطة'
                  : 'تمت الإضافة بنجاح!\nحصل المستخدم على 100 نقطة',
            );
          } else if (state is ScannerFailure) {
            _showResultDialog(
              context,
              success: false,
              message: state.message,
            );
          }
        },
        child: Stack(
          children: [
            // Camera feed
            MobileScanner(
              controller: _controller,
              fit: BoxFit.cover,
              scanWindow: Rect.fromCenter(
                center: Offset(size.width / 2, size.height / 2 - 40),
                width: scanArea,
                height: scanArea,
              ),
              onDetect: _onDetect,
            ),
            // Dark overlay with cutout
            _ScanOverlay(scanArea: scanArea),
            // Instruction text
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'وجّه الكاميرا نحو الباركود الشخصي للمستخدم',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ),
            ),
            // Loading overlay while processing
            BlocBuilder<ScannerCubit, ScannerState>(
              builder: (context, state) {
                if (state is ScannerProcessing) {
                  return Container(
                    color: Colors.black54,
                    child: const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showResultDialog(BuildContext context,
      {required bool success, required String message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: (success ? Colors.green : Colors.red)
                    .withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                success
                    ? Icons.check_circle_rounded
                    : Icons.error_rounded,
                color: success ? Colors.green : Colors.red,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary2),
            ),
            const SizedBox(height: 8),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (success) {
                Navigator.pop(context); // go back after success
              } else {
                _reset(); // allow scanning again on failure
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(120, 44),
            ),
            child: Text(success ? 'رائع!' : 'حاول مجدداً'),
          ),
        ],
      ),
    );
  }
}

class _ScanOverlay extends StatelessWidget {
  final double scanArea;
  const _ScanOverlay({required this.scanArea});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final centerY = size.height / 2 - 40;

    return Stack(
      children: [
        // Dark mask with hole
        ColorFiltered(
          colorFilter:
              const ColorFilter.mode(Colors.black54, BlendMode.srcOut),
          child: Stack(
            children: [
              Container(
                  decoration: const BoxDecoration(
                      color: Colors.black54,
                      backgroundBlendMode: BlendMode.dstOut)),
              Positioned(
                left: (size.width - scanArea) / 2,
                top: centerY - scanArea / 2,
                child: Container(
                  width: scanArea,
                  height: scanArea,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
        // Corner brackets
        Positioned(
          left: (size.width - scanArea) / 2,
          top: centerY - scanArea / 2,
          child: SizedBox(
            width: scanArea,
            height: scanArea,
            child: CustomPaint(
              painter: _CornerPainter(
                  color: AppColors.primary, strokeWidth: 4),
            ),
          ),
        ),
      ],
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  const _CornerPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 28.0;
    final path = Path()
      ..moveTo(0, len)
      ..lineTo(0, 0)
      ..lineTo(len, 0)
      ..moveTo(size.width - len, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, len)
      ..moveTo(size.width, size.height - len)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width - len, size.height)
      ..moveTo(len, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, size.height - len);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}




