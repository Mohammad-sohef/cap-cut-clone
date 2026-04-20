import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../state/editor_provider.dart';
import '../theme/lumina_theme.dart';
import '../widgets/timeline_editor.dart';
import '../widgets/auto_montage_modal.dart';
import '../widgets/export_modal.dart';
import '../widgets/animated_button.dart';
import '../widgets/tools/crop_tool_modal.dart';
import '../widgets/tools/color_adjustment_panel.dart';
import '../widgets/tools/audio_adjustment_panel.dart';

class EditorScreen extends StatefulWidget {
  final bool autoMontageMode;
  const EditorScreen({super.key, this.autoMontageMode = false});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  bool _showAutoMontage = false;
  bool _showExport = false;
  String? _activeToolId;

  @override
  void initState() {
    super.initState();
    _showAutoMontage = widget.autoMontageMode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<EditorProvider>().clips.isEmpty && !_showAutoMontage) {
        context.read<EditorProvider>().addMockClips();
      }
    });
  }

  void _handleExport() {
    context.read<EditorProvider>().setPlaying(false);
    setState(() => _showExport = true);
  }

  void _handleToolSelected(String id) {
    if (id == 'montage') {
      setState(() => _showAutoMontage = true);
      return;
    }
    
    if (id == 'crop') {
       showDialog(context: context, builder: (_) => const CropToolModal(), barrierColor: Colors.black87);
       return;
    }
    
    setState(() => _activeToolId = _activeToolId == id ? null : id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuminaTheme.background,
      body: SafeArea(
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final totalH = constraints.maxHeight;
                final previewH = totalH * 0.38;
                const controlsH = 60.0;
                return Column(
                  children: [
                    _buildHeader(context),
                    SizedBox(height: previewH, child: _buildVideoPreview(context)),
                    SizedBox(height: controlsH, child: _buildPlaybackControls(context)),
                    Expanded(child: _buildBottomSection(context)),
                  ],
                );
              },
            ),
            if (_showAutoMontage)
              AutoMontageModal(
                onClose: () {
                  setState(() => _showAutoMontage = false);
                  context.read<EditorProvider>().addMockClips();
                },
              ),
            if (_showExport)
              ExportModal(onClose: () {
                setState(() => _showExport = false);
              }),
            if (_activeToolId == 'color')
              Positioned(
                bottom: 80, left: 0, right: 0,
                child: ColorAdjustmentPanel(onClose: () => setState(() => _activeToolId = null)),
              ),
            if (_activeToolId == 'audio')
              Positioned(
                bottom: 80, left: 0, right: 0,
                child: AudioAdjustmentPanel(onClose: () => setState(() => _activeToolId = null)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: LuminaTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            offset: Offset(0, -5),
            blurRadius: 20,
          )
        ],
      ),
      child: Column(
        children: [
          const Expanded(child: TimelineEditor()),
          _buildToolbar(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(LucideIcons.chevronLeft, color: LuminaTheme.textLight, size: 28),
            onPressed: () {
              context.read<EditorProvider>().clear();
              Navigator.pop(context);
            },
          ),
          const Text(
            'Lumina Pro',
            style: TextStyle(color: LuminaTheme.textLight, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 1),
          ),
          AnimatedButton(
            onTap: _handleExport,
            variant: ButtonVariant.primary,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            customContent: Row(
              children: const [
                Icon(LucideIcons.download, color: Colors.white, size: 16),
                SizedBox(width: 6),
                Text('Export', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPreview(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: LuminaTheme.primary.withOpacity(0.15),
            blurRadius: 30,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Center(
            child: Text(
              'Video Rendering Canvas',
              style: TextStyle(color: Colors.white24, fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          if (context.watch<EditorProvider>().isPlaying)
            const Positioned(
              top: 16, right: 16,
              child: Text('Playing...', style: TextStyle(color: LuminaTheme.accent, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls(BuildContext context) {
    final isPlaying = context.watch<EditorProvider>().isPlaying;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text('00:05 / 00:27', style: TextStyle(color: LuminaTheme.textLight, fontSize: 13, fontFamily: 'monospace')),
          GestureDetector(
            onTap: () => context.read<EditorProvider>().setPlaying(!isPlaying),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isPlaying ? LuminaTheme.primary.withOpacity(0.3) : LuminaTheme.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  if (!isPlaying)
                    BoxShadow(color: LuminaTheme.primary.withOpacity(0.4), blurRadius: 15, spreadRadius: 2),
                ],
              ),
              child: Icon(
                isPlaying ? LucideIcons.pause : LucideIcons.play,
                color: LuminaTheme.textLight,
                size: 24,
              ),
            ),
          ),
          const Icon(LucideIcons.maximize2, color: LuminaTheme.textLight, size: 20),
        ],
      ),
    );
  }

  Widget _buildToolbar(BuildContext context) {
    final tools = [
      {'id': 'edit', 'label': 'Clip', 'icon': LucideIcons.scissors},
      {'id': 'crop', 'label': 'Crop', 'icon': LucideIcons.crop},
      {'id': 'color', 'label': 'Filter', 'icon': LucideIcons.palette},
      {'id': 'audio', 'label': 'Audio', 'icon': LucideIcons.music},
      {'id': 'text', 'label': 'Text', 'icon': LucideIcons.type},
      {'id': 'montage', 'label': 'Auto Montage', 'icon': LucideIcons.sparkles, 'color': LuminaTheme.accent},
    ];

    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: LuminaTheme.background,
        border: Border(top: BorderSide(color: LuminaTheme.surfaceHighlight)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        itemCount: tools.length,
        separatorBuilder: (_, __) => const SizedBox(width: 32),
        itemBuilder: (context, index) {
          final tool = tools[index];
          final String id = tool['id'] as String;
          final bool isMontage = id == 'montage';
          final bool isActive = id == _activeToolId;

          return GestureDetector(
            onTap: () => _handleToolSelected(id),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: isActive ? const EdgeInsets.all(8) : EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: isActive ? LuminaTheme.surfaceHighlight : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    tool['icon'] as IconData,
                    color: isMontage ? tool['color'] as Color : (isActive ? LuminaTheme.primary : LuminaTheme.textLight),
                    size: 24,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tool['label'] as String,
                  style: TextStyle(
                    color: isMontage ? tool['color'] as Color : (isActive ? LuminaTheme.primary : LuminaTheme.textLight),
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
