import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/lumina_theme.dart';

class AutoMontageModal extends StatefulWidget {
  final VoidCallback onClose;
  const AutoMontageModal({super.key, required this.onClose});

  @override
  State<AutoMontageModal> createState() => _AutoMontageModalState();
}

class _AutoMontageModalState extends State<AutoMontageModal> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  int _phaseIndex = 0;
  double _progress = 0.0;

  final List<Map<String, String>> _phases = [
    {'title': 'Analyzing Video Content...', 'subtitle': 'AI is scanning every frame for key moments.', 'icon': 'scan'},
    {'title': 'Detecting Audio Beats...', 'subtitle': 'Finding rhythm and tempo markers.', 'icon': 'music'},
    {'title': 'Applying Transitions...', 'subtitle': 'Building a cinema-grade edit.', 'icon': 'sparkles'},
    {'title': 'Montage Ready! 🎬', 'subtitle': 'Your auto-edited timeline is generated.', 'icon': 'check'},
  ];

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _runSequence();
  }

  void _runSequence() async {
    for (int i = 0; i < 3; i++) {
      for (int p = 0; p <= 100; p += 5) {
        await Future.delayed(const Duration(milliseconds: 60));
        if (mounted) setState(() => _progress = (i * 100 + p) / 300);
      }
      if (i < 2) {
        await Future.delayed(const Duration(milliseconds: 200));
        if (mounted) setState(() => _phaseIndex = i + 1);
      }
    }
    _rotationController.stop();
    if (mounted) setState(() { _phaseIndex = 3; _progress = 1.0; });
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) widget.onClose();
  }

  IconData _iconForPhase(String key) {
    switch(key) {
      case 'scan': return LucideIcons.search;
      case 'music': return LucideIcons.music;
      case 'sparkles': return LucideIcons.sparkles;
      default: return LucideIcons.checkCircle2;
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phase = _phases[_phaseIndex];
    final bool isComplete = _phaseIndex == 3;
    
    return Container(
      color: Colors.black87,
      alignment: Alignment.center,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [LuminaTheme.surface, LuminaTheme.background],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white10),
            boxShadow: [
              BoxShadow(
                color: (isComplete ? LuminaTheme.accent : LuminaTheme.accent).withOpacity(0.25),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated Icon
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: isComplete ? 1.0 : _pulseAnimation.value,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            LuminaTheme.accent.withOpacity(0.3),
                            LuminaTheme.accent.withOpacity(0.05),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: LuminaTheme.accent.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: isComplete
                          ? const Icon(LucideIcons.checkCircle2, color: LuminaTheme.accent, size: 52)
                          : RotationTransition(
                              turns: _rotationController,
                              child: Icon(_iconForPhase(phase['icon']!), color: LuminaTheme.accent, size: 52),
                            ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              // Phase title with animated transition
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  phase['title']!,
                  key: ValueKey(_phaseIndex),
                  style: const TextStyle(color: LuminaTheme.textLight, fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  phase['subtitle']!,
                  key: ValueKey(_phaseIndex + 100),
                  style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 28),
              // Step indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i < _phaseIndex ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i < _phaseIndex ? LuminaTheme.accent : LuminaTheme.surfaceHighlight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                )),
              ),
              const SizedBox(height: 20),
              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: _progress),
                  duration: const Duration(milliseconds: 300),
                  builder: (ctx, value, _) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      backgroundColor: LuminaTheme.surfaceHighlight,
                      color: LuminaTheme.accent,
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${(_progress * 100).round()}%',
                style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
