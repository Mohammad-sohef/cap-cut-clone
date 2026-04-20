import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/lumina_theme.dart';
import '../widgets/animated_button.dart';
import '../state/editor_provider.dart';
import 'editor_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuminaTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildActionPanel(context),
                    const SizedBox(height: 32),
                    Text(
                      'Recent Projects',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 16),
                    _buildRecentProjectsMap(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Lumina',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 24),
          ),
          const Icon(LucideIcons.settings, color: LuminaTheme.textMuted),
        ],
      ),
    );
  }

  Widget _buildActionPanel(BuildContext context) {
    return Column(
      children: [
        AnimatedButton(
          onTap: () {
            context.read<EditorProvider>().clear();
            Navigator.push(context, MaterialPageRoute(builder: (c) => const EditorScreen(autoMontageMode: false)));
          },
          title: 'New Project',
          icon: const Icon(LucideIcons.plus, color: LuminaTheme.textLight, size: 20),
          variant: ButtonVariant.primary,
        ),
        const SizedBox(height: 16),
        AnimatedButton(
          onTap: () {
            context.read<EditorProvider>().clear();
            Navigator.push(context, MaterialPageRoute(builder: (c) => const EditorScreen(autoMontageMode: true)));
          },
          title: 'Auto Montage Mode',
          icon: const Icon(LucideIcons.sparkles, color: LuminaTheme.background, size: 20),
          variant: ButtonVariant.secondary,
        ),
      ],
    );
  }

  Widget _buildRecentProjectsMap(BuildContext context) {
    final List<Map<String, dynamic>> projects = [
      {'title': 'Summer Vacation', 'date': 'Oct 24, 2023', 'duration': '00:45', 'color': LuminaTheme.danger},
      {'title': 'Product Demo', 'date': 'Oct 20, 2023', 'duration': '02:10', 'color': LuminaTheme.secondary},
      {'title': 'Instagram Reel', 'date': 'Oct 15, 2023', 'duration': '00:15', 'color': LuminaTheme.accent},
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: projects.map((project) => _buildProjectCard(context, project)).toList(),
    );
  }

  Widget _buildProjectCard(BuildContext context, Map<String, dynamic> project) {
    final double width = (MediaQuery.of(context).size.width - 48 - 16) / 2;
    return GestureDetector(
      onTap: () {
        context.read<EditorProvider>().clear();
        Navigator.push(context, MaterialPageRoute(builder: (c) => const EditorScreen(autoMontageMode: false)));
      },
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: LuminaTheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: project['color'],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const Center(child: Icon(LucideIcons.video, color: Colors.white54, size: 32)),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        project['duration'],
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project['title'], style: const TextStyle(color: LuminaTheme.textLight, fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(project['date'], style: const TextStyle(color: LuminaTheme.textMuted, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
