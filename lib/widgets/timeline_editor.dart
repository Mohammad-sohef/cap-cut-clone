import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/editor_provider.dart';
import '../theme/lumina_theme.dart';

class TimelineEditor extends StatefulWidget {
  const TimelineEditor({super.key});

  @override
  State<TimelineEditor> createState() => _TimelineEditorState();
}

class _TimelineEditorState extends State<TimelineEditor> {
  final ScrollController _scrollController = ScrollController();
  static const double _pixelsPerSecond = 44.0;
  int? _selectedClipIndex;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clips = context.watch<EditorProvider>().clips;
    final screenWidth = MediaQuery.of(context).size.width;
    final halfScreen = screenWidth / 2;

    return Column(
      children: [
        // Time ruler
        _buildTimeRuler(halfScreen),
        // Track labels + Scrollable tracks
        Expanded(
          child: Row(
            children: [
              // Track labels column
              _buildTrackLabels(),
              // Scrollable clip tracks
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (_) => false,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: SizedBox(
                      width: _totalWidth(clips) + screenWidth,
                      child: Stack(
                        children: [
                          Column(
                            children: [
                              // Video track
                              _buildTrack(
                                clips: clips,
                                trackColor: LuminaTheme.primary,
                                startPadding: halfScreen,
                              ),
                              const Divider(height: 1, color: LuminaTheme.surfaceHighlight),
                              // Audio track (mock)
                              _buildAudioTrack(startPadding: halfScreen),
                              const Divider(height: 1, color: LuminaTheme.surfaceHighlight),
                              // Text/overlay track (mock)
                              _buildTextTrack(startPadding: halfScreen),
                            ],
                          ),
                          // Playhead
                          Positioned(
                            left: halfScreen - 1,
                            top: 0,
                            bottom: 0,
                            child: _buildPlayhead(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeRuler(double startPadding) {
    return Container(
      height: 24,
      color: LuminaTheme.background,
      padding: EdgeInsets.only(left: startPadding + 50 + 8), // account for track label width
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 30,
        itemBuilder: (_, i) {
          return SizedBox(
            width: _pixelsPerSecond,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 1, height: 8, color: LuminaTheme.surfaceHighlight),
                Text(
                  i % 5 == 0 ? '${i}s' : '',
                  style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 9),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrackLabels() {
    return Container(
      width: 50,
      color: LuminaTheme.background,
      child: Column(
        children: [
          _trackLabelItem('VID', LuminaTheme.primary),
          _trackLabelItem('AUD', LuminaTheme.secondary),
          _trackLabelItem('TXT', LuminaTheme.accent),
        ],
      ),
    );
  }

  Widget _trackLabelItem(String label, Color color) {
    return Expanded(
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildTrack({required List<ClipData> clips, required Color trackColor, required double startPadding}) {
    return Expanded(
      child: Container(
        color: LuminaTheme.surface,
        padding: EdgeInsets.symmetric(vertical: 6),
        child: Stack(
          children: [
            // Background grid
            CustomPaint(size: Size.infinite, painter: _GridPainter()),
            Row(
              children: [
                SizedBox(width: startPadding),
                ...List.generate(clips.length, (index) {
                  final clip = clips[index];
                  final clipW = clip.duration * _pixelsPerSecond;
                  final isSelected = _selectedClipIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedClipIndex = isSelected ? null : index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: clipW - 3,
                      margin: const EdgeInsets.only(right: 3),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [clip.baseColor, clip.baseColor.withOpacity(0.7)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.white30,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [BoxShadow(color: clip.baseColor.withOpacity(0.6), blurRadius: 12, spreadRadius: 1)]
                            : null,
                      ),
                      child: Stack(
                        children: [
                          // Mock thumbnails
                          Row(
                            children: List.generate(
                              (clipW / 44).ceil(),
                              (_) => Container(
                                width: 42,
                                margin: const EdgeInsets.only(right: 1),
                                color: Colors.black26,
                                child: const Icon(Icons.image, color: Colors.white24, size: 14),
                              ),
                            ),
                          ),
                          // Clip title
                          Positioned(
                            left: 12, top: 4,
                            child: Text(clip.title,
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis),
                          ),
                          // Trim handles
                          Positioned(
                            left: 0, top: 0, bottom: 0,
                            child: Container(
                              width: 12,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
                              ),
                              child: const Icon(Icons.drag_indicator, size: 10, color: Colors.black54),
                            ),
                          ),
                          Positioned(
                            right: 0, top: 0, bottom: 0,
                            child: Container(
                              width: 12,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.horizontal(right: Radius.circular(6)),
                              ),
                              child: const Icon(Icons.drag_indicator, size: 10, color: Colors.black54),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioTrack({required double startPadding}) {
    return Expanded(
      child: Container(
        color: LuminaTheme.surface.withOpacity(0.8),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(width: startPadding),
            Container(
              width: 18 * _pixelsPerSecond, // 18 seconds mock audio
              decoration: BoxDecoration(
                color: LuminaTheme.secondary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: LuminaTheme.secondary.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  const Icon(Icons.music_note, color: LuminaTheme.secondary, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: CustomPaint(
                      size: const Size(double.infinity, 30),
                      painter: _WaveformPainter(color: LuminaTheme.secondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextTrack({required double startPadding}) {
    return Expanded(
      child: Container(
        color: LuminaTheme.surface.withOpacity(0.7),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(width: startPadding + 4 * _pixelsPerSecond), // offset for visual variety
            Container(
              width: 6 * _pixelsPerSecond,
              decoration: BoxDecoration(
                color: LuminaTheme.accent.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: LuminaTheme.accent.withOpacity(0.4)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: const Center(
                child: Text('Title Text', style: TextStyle(color: LuminaTheme.accent, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayhead() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 2,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.white.withOpacity(0.5), blurRadius: 6)],
          ),
        ),
        Positioned(
          top: -4,
          left: -7,
          child: Container(
            width: 16,
            height: 16,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.white38, blurRadius: 8)],
            ),
          ),
        ),
      ],
    );
  }

  double _totalWidth(List<ClipData> clips) {
    return clips.fold(0, (acc, c) => acc + c.duration * _pixelsPerSecond);
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1;
    const double spacing = 44;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _WaveformPainter extends CustomPainter {
  final Color color;
  const _WaveformPainter({required this.color});
  static const heights = [0.3, 0.7, 0.5, 1.0, 0.4, 0.8, 0.3, 0.6, 0.9, 0.5, 0.7, 0.2, 0.6, 0.9, 0.4, 0.7, 0.5, 1.0, 0.3, 0.8];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withOpacity(0.7)..strokeWidth = 2..strokeCap = StrokeCap.round;
    final barW = size.width / heights.length;
    for (var i = 0; i < heights.length; i++) {
      final h = heights[i] * size.height;
      final x = i * barW + barW / 2;
      canvas.drawLine(Offset(x, size.height / 2 - h / 2), Offset(x, size.height / 2 + h / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
