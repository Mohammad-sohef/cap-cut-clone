import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../theme/lumina_theme.dart';

class ColorAdjustmentPanel extends StatefulWidget {
  final VoidCallback onClose;
  const ColorAdjustmentPanel({super.key, required this.onClose});

  @override
  State<ColorAdjustmentPanel> createState() => _ColorAdjustmentPanelState();
}

class _ColorAdjustmentPanelState extends State<ColorAdjustmentPanel> {
  double _brightness = 0;
  double _contrast = 0;
  double _saturation = 0;
  double _warmth = 0;
  int _selectedFilter = -1;

  final List<Map<String, dynamic>> _filters = [
    {'name': 'None', 'color': Colors.grey},
    {'name': 'Warm', 'color': const Color(0xFFFF8C00)},
    {'name': 'Cool', 'color': const Color(0xFF4FC3F7)},
    {'name': 'Cinematic', 'color': const Color(0xFF7B1FA2)},
    {'name': 'Vivid', 'color': const Color(0xFFE91E63)},
    {'name': 'Matte', 'color': const Color(0xFF546E7A)},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: LuminaTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle + Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Icon(LucideIcons.palette, color: LuminaTheme.primary, size: 20),
                const SizedBox(width: 8),
                const Text('Color & Filters', style: TextStyle(color: LuminaTheme.textLight, fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                GestureDetector(
                  onTap: widget.onClose,
                  child: const Icon(LucideIcons.x, color: LuminaTheme.textMuted, size: 20),
                ),
              ],
            ),
          ),
          // Filter Presets
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = index),
                  child: Container(
                    width: 70,
                    margin: const EdgeInsets.only(right: 10),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [filter['color'] as Color, Colors.black],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? LuminaTheme.primary : Colors.transparent,
                              width: 2.5,
                            ),
                            boxShadow: isSelected
                                ? [BoxShadow(color: LuminaTheme.primary.withOpacity(0.5), blurRadius: 12)]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(filter['name'] as String,
                          style: TextStyle(
                            color: isSelected ? LuminaTheme.primary : LuminaTheme.textMuted,
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          )),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Sliders
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSlider('Brightness', _brightness, LucideIcons.sun, (v) => setState(() => _brightness = v)),
                  _buildSlider('Contrast', _contrast, LucideIcons.contrast, (v) => setState(() => _contrast = v)),
                  _buildSlider('Saturation', _saturation, LucideIcons.droplets, (v) => setState(() => _saturation = v)),
                  _buildSlider('Warmth', _warmth, LucideIcons.thermometer, (v) => setState(() => _warmth = v)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider(String label, double value, IconData icon, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: LuminaTheme.textMuted, size: 16),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: Text(label, style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 13)),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                thumbColor: LuminaTheme.primary,
                activeTrackColor: LuminaTheme.primary,
                inactiveTrackColor: LuminaTheme.surfaceHighlight,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayColor: LuminaTheme.primary.withOpacity(0.2),
                trackHeight: 3,
              ),
              child: Slider(value: value, min: -1, max: 1, onChanged: onChanged),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              value.toStringAsFixed(1),
              style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 12),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
