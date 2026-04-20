import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/lumina_theme.dart';

class ExportModal extends StatefulWidget {
  final VoidCallback onClose;
  const ExportModal({super.key, required this.onClose});

  @override
  State<ExportModal> createState() => _ExportModalState();
}

class _ExportModalState extends State<ExportModal> with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  int _stateIndex = 0;
  String _selectedResolution = '1080p';

  final List<Map<String, String>> _stages = [
    {'icon': 'layers', 'text': 'Encoding Video Layers...'},
    {'icon': 'mic', 'text': 'Merging Audio Channels...'},
    {'icon': 'film', 'text': 'Rendering Final Frames...'},
    {'icon': 'check', 'text': 'Export Successful!'},
  ];

  bool _showResolutionPicker = true;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(vsync: this, duration: const Duration(milliseconds: 3500));
    _glowController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 8, end: 25).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _startExport() {
    setState(() => _showResolutionPicker = false);
    _progressController.forward();

    Future.delayed(const Duration(milliseconds: 1100), () { if (mounted) setState(() => _stateIndex = 1); });
    Future.delayed(const Duration(milliseconds: 2200), () { if (mounted) setState(() => _stateIndex = 2); });
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) setState(() => _stateIndex = 3);
      Future.delayed(const Duration(milliseconds: 2000), () { if (mounted) widget.onClose(); });
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isComplete = _stateIndex == 3;
    
    return Container(
      color: Colors.black.withOpacity(0.92),
      alignment: Alignment.center,
      child: Material(
        color: Colors.transparent,
        child: _showResolutionPicker ? _buildResolutionPicker() : _buildProgressView(isComplete),
      ),
    );
  }

  Widget _buildResolutionPicker() {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: LuminaTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.download, color: LuminaTheme.primary, size: 36),
          const SizedBox(height: 16),
          const Text('Export Video', style: TextStyle(color: LuminaTheme.textLight, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Select the resolution for your final output', textAlign: TextAlign.center,
            style: TextStyle(color: LuminaTheme.textMuted, fontSize: 14)),
          const SizedBox(height: 24),
          // Resolution options
          for (final res in ['720p', '1080p'])
            GestureDetector(
              onTap: () => setState(() => _selectedResolution = res),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: _selectedResolution == res ? LuminaTheme.primary.withOpacity(0.15) : LuminaTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _selectedResolution == res ? LuminaTheme.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _selectedResolution == res ? LucideIcons.checkCircle2 : LucideIcons.circle,
                      color: _selectedResolution == res ? LuminaTheme.primary : LuminaTheme.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(res, style: TextStyle(
                          color: _selectedResolution == res ? LuminaTheme.textLight : LuminaTheme.textMuted,
                          fontWeight: FontWeight.bold, fontSize: 16,
                        )),
                        Text(res == '1080p' ? 'Full HD · Recommended' : 'HD · Faster Export',
                          style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _startExport,
              style: ElevatedButton.styleFrom(
                backgroundColor: LuminaTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Export Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressView(bool isComplete) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Glowing progress circle
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (isComplete ? LuminaTheme.accent : LuminaTheme.primary).withOpacity(0.35),
                    blurRadius: _glowAnimation.value,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 160, height: 160,
                    child: AnimatedBuilder(
                      animation: _progressController,
                      builder: (_, __) => CircularProgressIndicator(
                        value: isComplete ? 1.0 : _progressController.value,
                        strokeWidth: 5,
                        color: isComplete ? LuminaTheme.accent : LuminaTheme.primary,
                        backgroundColor: LuminaTheme.surfaceHighlight,
                      ),
                    ),
                  ),
                  Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (isComplete ? LuminaTheme.accent : LuminaTheme.primary).withOpacity(0.1),
                    ),
                    child: Icon(
                      isComplete ? LucideIcons.check : LucideIcons.film,
                      color: isComplete ? LuminaTheme.accent : LuminaTheme.primary,
                      size: 48,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 32),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: Text(
            isComplete ? 'Complete!' : 'Exporting...',
            key: ValueKey(isComplete),
            style: const TextStyle(color: LuminaTheme.textLight, fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: Text(
            _stages[_stateIndex]['text']!,
            key: ValueKey(_stateIndex),
            style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 4),
        if (!isComplete)
          AnimatedBuilder(
            animation: _progressController,
            builder: (_, __) => Text(
              '${(_progressController.value * 100).round()}%',
              style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 14),
            ),
          ),
      ],
    );
  }
}
