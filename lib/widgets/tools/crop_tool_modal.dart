import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../theme/lumina_theme.dart';

class CropToolModal extends StatefulWidget {
  const CropToolModal({super.key});

  @override
  State<CropToolModal> createState() => _CropToolModalState();
}

class _CropToolModalState extends State<CropToolModal> {
  String _selectedRatio = '9:16';
  final List<String> _ratios = ['Free', '1:1', '9:16', '16:9', '4:3', '3:4'];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(LucideIcons.x, color: LuminaTheme.textLight, size: 26),
                      ),
                      const Expanded(
                        child: Text('Crop & Resize', textAlign: TextAlign.center,
                          style: TextStyle(color: LuminaTheme.textLight, fontSize: 17, fontWeight: FontWeight.w600)),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: LuminaTheme.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Apply', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
                // Crop Frame
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Fake video frame
                      Container(
                        margin: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF222222),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text('Video Frame', style: TextStyle(color: Colors.white24, fontSize: 20, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      // Crop overlay
                      _buildCropOverlay(size),
                    ],
                  ),
                ),
                // Aspect Ratio presets
                Container(
                  height: 90,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  color: LuminaTheme.background,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: _ratios.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final r = _ratios[i];
                      final isSelected = r == _selectedRatio;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedRatio = r),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? LuminaTheme.primary : LuminaTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? LuminaTheme.primary : Colors.transparent,
                              width: 1.5,
                            ),
                            boxShadow: isSelected
                                ? [BoxShadow(color: LuminaTheme.primary.withOpacity(0.4), blurRadius: 12, spreadRadius: 1)]
                                : null,
                          ),
                          child: Text(r,
                            style: TextStyle(
                              color: isSelected ? Colors.white : LuminaTheme.textMuted,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            )),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCropOverlay(Size size) {
    return Container(
      margin: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          // Corner handles
          for (final alignment in [
            Alignment.topLeft,
            Alignment.topRight,
            Alignment.bottomLeft,
            Alignment.bottomRight,
          ])
            Positioned(
              left: alignment.x < 0 ? -6 : null,
              right: alignment.x > 0 ? -6 : null,
              top: alignment.y < 0 ? -6 : null,
              bottom: alignment.y > 0 ? -6 : null,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 5)],
                ),
              ),
            ),
          // Rule of thirds overlays
          CustomPaint(
            size: Size.infinite,
            painter: _RuleOfThirdsPainter(),
          ),
        ],
      ),
    );
  }
}

class _RuleOfThirdsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 0.7;
    // Vertical lines
    canvas.drawLine(Offset(size.width / 3, 0), Offset(size.width / 3, size.height), paint);
    canvas.drawLine(Offset(size.width * 2 / 3, 0), Offset(size.width * 2 / 3, size.height), paint);
    // Horizontal lines
    canvas.drawLine(Offset(0, size.height / 3), Offset(size.width, size.height / 3), paint);
    canvas.drawLine(Offset(0, size.height * 2 / 3), Offset(size.width, size.height * 2 / 3), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
