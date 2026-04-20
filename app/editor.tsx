import React, { useState, useEffect } from 'react';
import { StyleSheet, View, Text, Pressable, SafeAreaView, StatusBar, Dimensions } from 'react-native';
import { useLocalSearchParams, useRouter } from 'expo-router';
import { theme } from '../src/theme/theme';
import { ChevronLeft, Download, Play, Pause, Scissors, Type, Music, Settings, LayoutTemplate } from 'lucide-react-native';
import Animated, { useSharedValue, useAnimatedStyle, withTiming, Easing, withRepeat } from 'react-native-reanimated';

// These components will be implemented shortly
import { Timeline } from '../src/components/editor/Timeline';
import { Toolbar } from '../src/components/editor/Toolbar';
import { AutoMontageModal } from '../src/components/editor/AutoMontageModal';
import { ExportModal } from '../src/components/editor/ExportModal';
import { useEditorStore } from '../src/store/useEditorStore';

const { width } = Dimensions.get('window');

export default function EditorScreen() {
  const router = useRouter();
  const { autoMontage } = useLocalSearchParams();
  const [showAutoMontage, setShowAutoMontage] = useState(autoMontage === 'true');
  const [showExport, setShowExport] = useState(false);
  const [isPlaying, setIsPlaying] = useState(false);
  const { clips, clearClips, addClip } = useEditorStore();

  useEffect(() => {
    // Initial setup if empty
    if (clips.length === 0 && !showAutoMontage) {
      addClip({
        id: 'mock1',
        uri: 'sample.mp4',
        duration: 30,
        startTrim: 0,
        endTrim: 15,
        type: 'video',
        color: '#7C3AED',
      });
      addClip({
        id: 'mock2',
        uri: 'sample2.mp4',
        duration: 20,
        startTrim: 0,
        endTrim: 10,
        type: 'video',
        color: '#3B82F6',
      });
    }
  }, [showAutoMontage]);

  const handleExport = () => {
    setIsPlaying(false);
    setShowExport(true);
  };

  return (
    <SafeAreaView style={styles.container}>
      <StatusBar barStyle="light-content" backgroundColor={theme.colors.background} />

      {/* Header */}
      <View style={styles.header}>
        <Pressable hitSlop={20} onPress={() => { clearClips(); router.back(); }}>
          <ChevronLeft color={theme.colors.text} size={28} />
        </Pressable>
        <Text style={styles.headerTitle}>Editing</Text>
        <Pressable style={styles.exportButton} onPress={handleExport}>
          <Download color="#FFF" size={18} />
          <Text style={styles.exportText}>Export</Text>
        </Pressable>
      </View>

      {/* Video Preview Section */}
      <View style={styles.previewContainer}>
        {/* Placeholder for Video. In a real app this uses expo-video */}
        <View style={styles.videoPlaceholder}>
           <Text style={styles.previewWatermark}>Video Preview</Text>
           {isPlaying && <Text style={styles.playbackIndicator}>Playing...</Text>}
        </View>

        <View style={styles.playbackControls}>
          <Text style={styles.timeText}>00:05 / 00:25</Text>
          <Pressable hitSlop={15} onPress={() => setIsPlaying(!isPlaying)} style={styles.playButton}>
            {isPlaying ? (
              <Pause color={theme.colors.text} size={24} fill={theme.colors.text} />
            ) : (
              <Play color={theme.colors.text} size={24} fill={theme.colors.text} style={{ marginLeft: 3 }} />
            )}
          </Pressable>
          <Pressable hitSlop={15}>
            <LayoutTemplate color={theme.colors.text} size={20} />
          </Pressable>
        </View>
      </View>

      {/* Timeline Section */}
      <View style={styles.timelineSection}>
        <Timeline isPlaying={isPlaying} />
      </View>

      {/* Bottom Toolbar Section */}
      <View style={styles.toolbarSection}>
        <Toolbar onAutoMontage={() => setShowAutoMontage(true)} />
      </View>

      {/* Modals */}
      {showAutoMontage && <AutoMontageModal onClose={() => setShowAutoMontage(false)} />}
      {showExport && <ExportModal onClose={() => setShowExport(false)} />}
      
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: theme.colors.background,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: theme.spacing.md,
    height: 56,
  },
  headerTitle: {
    color: theme.colors.text,
    fontSize: 16,
    fontWeight: theme.fonts.weightSemiBold,
  },
  exportButton: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: theme.colors.primary,
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 8,
    gap: 4,
  },
  exportText: {
    color: theme.colors.text,
    fontSize: 14,
    fontWeight: theme.fonts.weightMedium,
  },
  previewContainer: {
    width: width,
    height: width * (16 / 9) * 0.45, // roughly 16:9 ratio adapted for screen block
    backgroundColor: '#000',
    justifyContent: 'center',
    alignItems: 'center',
  },
  videoPlaceholder: {
    flex: 1,
    width: '100%',
    backgroundColor: '#111',
    justifyContent: 'center',
    alignItems: 'center',
  },
  previewWatermark: {
    color: 'rgba(255,255,255,0.2)',
    fontSize: 24,
    fontWeight: theme.fonts.weightBold,
  },
  playbackIndicator: {
    color: theme.colors.accent,
    position: 'absolute',
    top: 20,
    right: 20,
    fontWeight: theme.fonts.weightBold,
  },
  playbackControls: {
    position: 'absolute',
    bottom: 0,
    left: 0,
    right: 0,
    padding: theme.spacing.md,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    backgroundColor: 'rgba(0,0,0,0.5)',
  },
  timeText: {
    color: theme.colors.text,
    fontSize: 12,
    fontVariant: ['tabular-nums'],
  },
  playButton: {
    width: 44,
    height: 44,
    borderRadius: 22,
    backgroundColor: 'rgba(255,255,255,0.2)',
    justifyContent: 'center',
    alignItems: 'center',
  },
  timelineSection: {
    flex: 1,
    backgroundColor: theme.colors.surface,
    borderTopLeftRadius: theme.radii.lg,
    borderTopRightRadius: theme.radii.lg,
    overflow: 'hidden',
  },
  toolbarSection: {
    height: 80,
    backgroundColor: theme.colors.background,
    borderTopWidth: 1,
    borderTopColor: theme.colors.surfaceHighlight,
  },
});
