import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../theme/lumina_theme.dart';

class AudioAdjustmentPanel extends StatefulWidget {
  final VoidCallback onClose;
  const AudioAdjustmentPanel({super.key, required this.onClose});

  @override
  State<AudioAdjustmentPanel> createState() => _AudioAdjustmentPanelState();
}

class _AudioAdjustmentPanelState extends State<AudioAdjustmentPanel> {
  double _volume = 0.8;
  bool _isMuted = false;
  bool _hasBeatSync = false;

  final List<Map<String, String>> _mockTracks = [
    {'name': 'Original Audio', 'duration': '00:27', 'waveColor': '0xFF3B82F6'},
    {'name': 'Cinematic Haze.mp3', 'duration': '03:14', 'waveColor': '0xFF7C3AED'},
  ];

  int _selectedTrack = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: LuminaTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 30, spreadRadius: 5),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Icon(LucideIcons.music, color: LuminaTheme.secondary, size: 20),
                const SizedBox(width: 8),
                const Text('Audio', style: TextStyle(color: LuminaTheme.textLight, fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                GestureDetector(
                  onTap: widget.onClose,
                  child: const Icon(LucideIcons.x, color: LuminaTheme.textMuted, size: 20),
                ),
              ],
            ),
          ),
          // Scrollable controls
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < _mockTracks.length; i++) _buildTrackTile(i),
                  const Divider(color: LuminaTheme.surfaceHighlight),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _isMuted = !_isMuted),
                        child: Icon(_isMuted ? LucideIcons.volumeX : LucideIcons.volume2,
                            color: _isMuted ? LuminaTheme.danger : LuminaTheme.textMuted, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text('Volume', style: TextStyle(color: LuminaTheme.textMuted, fontSize: 13)),
                      const Spacer(),
                      Text('${(_volume * 100).round()}%',
                          style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 13)),
                    ],
                  ),
                  SliderTheme(
                    data: SliderThemeData(
                      thumbColor: LuminaTheme.secondary,
                      activeTrackColor: LuminaTheme.secondary,
                      inactiveTrackColor: LuminaTheme.surfaceHighlight,
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                      overlayColor: LuminaTheme.secondary.withOpacity(0.2),
                    ),
                    child: Slider(
                      value: _isMuted ? 0 : _volume,
                      onChanged: _isMuted ? null : (v) => setState(() => _volume = v),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(LucideIcons.zap, color: LuminaTheme.textMuted, size: 16),
                      const SizedBox(width: 8),
                      const Text('Beat Sync', style: TextStyle(color: LuminaTheme.textMuted, fontSize: 13)),
                      const Spacer(),
                      Switch(
                        value: _hasBeatSync,
                        onChanged: (v) => setState(() => _hasBeatSync = v),
                        activeColor: LuminaTheme.accent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackTile(int index) {
    final track = _mockTracks[index];
    final isSelected = index == _selectedTrack;
    final color = Color(int.parse(track['waveColor']!));
    return GestureDetector(
      onTap: () => setState(() => _selectedTrack = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.12) : LuminaTheme.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? color.withOpacity(0.5) : Colors.transparent),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(LucideIcons.music, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(track['name']!, style: TextStyle(
                    color: isSelected ? Colors.white : LuminaTheme.textLight,
                    fontSize: 13, fontWeight: FontWeight.w500)),
                  Text(track['duration']!, style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 11)),
                ],
              ),
            ),
            // Mock waveform
            SizedBox(
              width: 60, height: 28,
              child: CustomPaint(painter: _WaveformPainter(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final Color color;
  const _WaveformPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withOpacity(0.7)..strokeWidth = 2.5..strokeCap = StrokeCap.round;
    final heights = [0.3, 0.7, 0.5, 1.0, 0.4, 0.8, 0.3, 0.6, 0.9, 0.5, 0.7, 0.2];
    final barWidth = size.width / heights.length;
    for (var i = 0; i < heights.length; i++) {
      final h = heights[i] * size.height;
      final x = i * barWidth + barWidth / 2;
      canvas.drawLine(Offset(x, size.height / 2 - h / 2), Offset(x, size.height / 2 + h / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
