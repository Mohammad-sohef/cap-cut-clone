import React, { useEffect, useState } from 'react';
import { View, Text, StyleSheet, Modal, ActivityIndicator } from 'react-native';
import Animated, {
  useSharedValue,
  useAnimatedStyle,
  withSpring,
  withTiming,
  withSequence,
  withRepeat,
  Easing,
  runOnJS,
} from 'react-native-reanimated';
import { Sparkles, CheckCircle2 } from 'lucide-react-native';
import { theme } from '../../theme/theme';

export const AutoMontageModal = ({ onClose }: { onClose: () => void }) => {
  const [phase, setPhase] = useState<'analyzing' | 'slicing' | 'complete'>('analyzing');
  const spinnerRotation = useSharedValue(0);
  const scale = useSharedValue(0.8);
  const opacity = useSharedValue(0);

  useEffect(() => {
    // Entrance animation
    scale.value = withSpring(1);
    opacity.value = withTiming(1, { duration: 300 });

    spinnerRotation.value = withRepeat(
      withTiming(360, { duration: 1500, easing: Easing.linear }),
      -1
    );

    const t1 = setTimeout(() => setPhase('slicing'), 2000);
    const t2 = setTimeout(() => {
      setPhase('complete');
      setTimeout(() => {
        // Exit animation
        opacity.value = withTiming(0, { duration: 300 }, () => {
          runOnJS(onClose)();
        });
      }, 1500);
    }, 4500);

    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
    };
  }, []);

  const animatedStyle = useAnimatedStyle(() => ({
    transform: [{ scale: scale.value }],
    opacity: opacity.value,
  }));

  const spinnerStyle = useAnimatedStyle(() => ({
    transform: [{ rotate: `${spinnerRotation.value}deg` }],
  }));

  return (
    <Modal transparent visible animationType="fade">
      <View style={styles.overlay}>
        <Animated.View style={[styles.card, animatedStyle]}>
          <View style={styles.iconContainer}>
            {phase !== 'complete' ? (
              <Animated.View style={spinnerStyle}>
                <Sparkles color={theme.colors.accent} size={48} />
              </Animated.View>
            ) : (
              <CheckCircle2 color={theme.colors.primary} size={48} />
            )}
          </View>
          
          <Text style={styles.title}>
            {phase === 'analyzing' && 'Analyzing Audio Beats...'}
            {phase === 'slicing' && 'Slicing & Syncing...'}
            {phase === 'complete' && 'Montage Ready!'}
          </Text>
          <Text style={styles.subtitle}>
            {phase === 'analyzing' && 'AI is detecting keyframes and rhythm.'}
            {phase === 'slicing' && 'Applying smooth transitions.'}
            {phase === 'complete' && 'Generating timeline.'}
          </Text>
          
          {phase !== 'complete' && (
            <ActivityIndicator size="large" color={theme.colors.accent} style={{ marginTop: 20 }} />
          )}
        </Animated.View>
      </View>
    </Modal>
  );
};

const styles = StyleSheet.create({
  overlay: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.85)',
    justifyContent: 'center',
    alignItems: 'center',
    padding: theme.spacing.xl,
  },
  card: {
    backgroundColor: theme.colors.surface,
    borderRadius: theme.radii.xl,
    padding: theme.spacing.xl,
    alignItems: 'center',
    width: '100%',
    shadowColor: theme.colors.accent,
    shadowOffset: { width: 0, height: 10 },
    shadowOpacity: 0.2,
    shadowRadius: 30,
    elevation: 20,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.05)',
  },
  iconContainer: {
    width: 100,
    height: 100,
    borderRadius: 50,
    backgroundColor: 'rgba(16, 185, 129, 0.1)',
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: theme.spacing.lg,
  },
  title: {
    color: theme.colors.text,
    fontSize: 20,
    fontWeight: theme.fonts.weightBold,
    textAlign: 'center',
    marginBottom: theme.spacing.sm,
  },
  subtitle: {
    color: theme.colors.textMuted,
    fontSize: 14,
    textAlign: 'center',
  },
});
