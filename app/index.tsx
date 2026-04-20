import { useEffect } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { router } from 'expo-router';
import Animated, {
  useSharedValue,
  useAnimatedStyle,
  withSpring,
  withTiming,
  withSequence,
  runOnJS,
  withDelay,
} from 'react-native-reanimated';
import { theme } from '../src/theme/theme';
import { Film } from 'lucide-react-native';

export default function SplashScreen() {
  const scale = useSharedValue(0.5);
  const opacity = useSharedValue(0);

  useEffect(() => {
    scale.value = withSequence(
      withSpring(1.2, { damping: 12 }),
      withSpring(1, { damping: 10 })
    );
    opacity.value = withTiming(1, { duration: 800 });

    const timeout = setTimeout(() => {
      // Fade out
      opacity.value = withTiming(0, { duration: 400 }, () => {
        runOnJS(router.replace)('/home');
      });
    }, 2000);

    return () => clearTimeout(timeout);
  }, []);

  const animatedStyle = useAnimatedStyle(() => ({
    transform: [{ scale: scale.value }],
    opacity: opacity.value,
  }));

  return (
    <View style={styles.container}>
      <Animated.View style={[styles.logoContainer, animatedStyle]}>
        <View style={styles.iconCircle}>
          <Film color="#FFF" size={48} strokeWidth={1.5} />
        </View>
        <Text style={styles.title}>Lumina</Text>
        <Text style={styles.subtitle}>Editor</Text>
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: theme.colors.background,
    alignItems: 'center',
    justifyContent: 'center',
  },
  logoContainer: {
    alignItems: 'center',
  },
  iconCircle: {
    width: 100,
    height: 100,
    borderRadius: 50,
    backgroundColor: theme.colors.primary,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: theme.spacing.lg,
    shadowColor: theme.colors.primary,
    shadowOffset: { width: 0, height: 0 },
    shadowOpacity: 0.6,
    shadowRadius: 20,
    elevation: 10,
  },
  title: {
    color: theme.colors.text,
    fontSize: 42,
    fontWeight: theme.fonts.weightBold,
    letterSpacing: 2,
  },
  subtitle: {
    color: theme.colors.secondary,
    fontSize: 18,
    fontWeight: theme.fonts.weightMedium,
    letterSpacing: 4,
    marginTop: theme.spacing.xs,
  },
});
