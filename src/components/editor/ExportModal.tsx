import React, { useEffect, useState } from 'react';
import { View, Text, StyleSheet, Modal, Dimensions } from 'react-native';
import Animated, {
  useSharedValue,
  useAnimatedStyle,
  withTiming,
  withSpring,
  Easing,
  runOnJS,
} from 'react-native-reanimated';
import { theme } from '../../theme/theme';
import { Settings2, Film, Check } from 'lucide-react-native';

const { width } = Dimensions.get('window');

export const ExportModal = ({ onClose }: { onClose: () => void }) => {
  const [progressText, setProgressText] = useState('Encoding Video Layers...');
  const [complete, setComplete] = useState(false);
  const progressWidth = useSharedValue(0);
  const opacity = useSharedValue(0);

  useEffect(() => {
    // Reveal
    opacity.value = withTiming(1, { duration: 400 });

    // Mock progress flow
    progressWidth.value = withTiming(width * 0.8, {
      duration: 3000,
      easing: Easing.out(Easing.quad),
    });

    const t1 = setTimeout(() => setProgressText('Merging Audio Channels...'), 1000);
    const t2 = setTimeout(() => setProgressText('Finalizing Export...'), 2000);
    const t3 = setTimeout(() => {
      setProgressText('Export Successful!');
      setComplete(true);
      setTimeout(() => {
        opacity.value = withTiming(0, { duration: 300 }, () => {
          runOnJS(onClose)();
        });
      }, 1500);
    }, 3200);

    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
      clearTimeout(t3);
    };
  }, []);

  const animatedProgressStyle = useAnimatedStyle(() => ({
    width: progressWidth.value,
  }));

  const animatedContainerStyle = useAnimatedStyle(() => ({
    opacity: opacity.value,
  }));

  return (
    <Modal transparent visible animationType="none">
      <Animated.View style={[styles.overlay, animatedContainerStyle]}>
        
        {/* Cinematic Particles bg could go here, for prototype just use deep bg */}
        <View style={styles.glowContainer}>
           <Settings2 color={theme.colors.textMuted} size={150} style={styles.bgIcon} />
        </View>

        <View style={styles.content}>
          <View style={[styles.iconBox, complete && styles.iconBoxComplete]}>
            {complete ? <Check color={theme.colors.background} size={40} /> : <Film color={theme.colors.primary} size={40} />}
          </View>
          
          <Text style={styles.title}>{complete ? 'Complete' : 'Exporting...'}</Text>
          <Text style={styles.subtitle}>{progressText}</Text>

          {/* Glowing Progress Bar */}
          <View style={styles.progressBarBg}>
            <Animated.View style={[styles.progressBarFill, animatedProgressStyle]} />
          </View>
        </View>
      </Animated.View>
    </Modal>
  );
};

const styles = StyleSheet.create({
  overlay: {
    flex: 1,
    backgroundColor: '#050505',
    justifyContent: 'center',
    alignItems: 'center',
  },
  glowContainer: {
    position: 'absolute',
    opacity: 0.1,
  },
  bgIcon: {
    transform: [{ rotate: '45deg' }],
  },
  content: {
    alignItems: 'center',
    width: '100%',
    padding: theme.spacing.xl,
  },
  iconBox: {
    width: 80,
    height: 80,
    borderRadius: 40,
    backgroundColor: 'rgba(124, 58, 237, 0.1)',
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: theme.spacing.lg,
    borderWidth: 2,
    borderColor: 'rgba(124, 58, 237, 0.4)',
    shadowColor: theme.colors.primary,
    shadowOffset: { width: 0, height: 0 },
    shadowOpacity: 0.8,
    shadowRadius: 20,
    elevation: 10,
  },
  iconBoxComplete: {
    backgroundColor: theme.colors.accent,
    borderColor: theme.colors.accent,
    shadowColor: theme.colors.accent,
  },
  title: {
    color: theme.colors.text,
    fontSize: 28,
    fontWeight: theme.fonts.weightBold,
    marginBottom: theme.spacing.xs,
  },
  subtitle: {
    color: theme.colors.textMuted,
    fontSize: 16,
    marginBottom: theme.spacing.xl,
  },
  progressBarBg: {
    width: width * 0.8,
    height: 8,
    backgroundColor: theme.colors.surfaceLight,
    borderRadius: 4,
    overflow: 'hidden',
  },
  progressBarFill: {
    height: '100%',
    backgroundColor: theme.colors.primary,
    borderRadius: 4,
  },
});
