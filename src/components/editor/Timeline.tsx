import React, { useRef, useEffect } from 'react';
import { View, StyleSheet, ScrollView, Dimensions, Text } from 'react-native';
import Animated, { useSharedValue, useAnimatedScrollHandler, useAnimatedStyle, withTiming, Easing } from 'react-native-reanimated';
import { useEditorStore } from '../../store/useEditorStore';
import { theme } from '../../theme/theme';

const { width } = Dimensions.get('window');
const TIMELINE_PADDING = width / 2; // to center the first and last clips under the playhead
const PIXELS_PER_SECOND = 20;

export const Timeline = ({ isPlaying }: { isPlaying: boolean }) => {
  const { clips, duration, currentTime, setCurrentTime } = useEditorStore();
  const scrollOffset = useSharedValue(0);
  const scrollViewRef = useRef<Animated.ScrollView>(null);

  const scrollHandler = useAnimatedScrollHandler({
    onScroll: (event) => {
      scrollOffset.value = event.contentOffset.x;
      // In a real app we'd update `currentTime` here, but doing it on JS thread causes lag.
      // We will sync UI playhead locally and update global state on drop.
    },
  });

  useEffect(() => {
    // Simple mock playhead loop
    if (isPlaying) {
      let currentLoc = scrollOffset.value;
      const interval = setInterval(() => {
        currentLoc += (PIXELS_PER_SECOND / 10); // 100ms
        scrollViewRef.current?.scrollTo({ x: currentLoc, animated: true });
      }, 100);
      return () => clearInterval(interval);
    }
  }, [isPlaying]);

  return (
    <View style={styles.container}>
      {/* Playhead Center Line */}
      <View style={styles.playhead} />

      <Animated.ScrollView
        ref={scrollViewRef}
        horizontal
        showsHorizontalScrollIndicator={false}
        onScroll={scrollHandler}
        scrollEventThrottle={16}
        contentContainerStyle={{
          paddingHorizontal: TIMELINE_PADDING,
          alignItems: 'center',
        }}
      >
        <View style={styles.track}>
          {clips.map((clip, index) => {
            const clipWidth = (clip.endTrim - clip.startTrim) * PIXELS_PER_SECOND;
            return (
              <View
                key={clip.id}
                style={[
                  styles.clipBlock,
                  { width: clipWidth, backgroundColor: clip.color || theme.colors.surfaceHighlight },
                ]}
              >
                {/* Simulated Thumbnails */}
                <View style={styles.thumbnailContainer}>
                  {Array.from({ length: Math.ceil(clipWidth / 40) }).map((_, i) => (
                    <View key={i} style={styles.thumbnailMock}>
                      <Text style={styles.thumbnailText}>{clip.id} frame</Text>
                    </View>
                  ))}
                </View>
                {/* Trim Handles */}
                <View style={[styles.trimHandle, styles.trimLeft]} />
                <View style={[styles.trimHandle, styles.trimRight]} />
              </View>
            );
          })}
        </View>
      </Animated.ScrollView>
      
      {/* Time Scale Overlay */}
      <View style={styles.timeRuler}>
        <Text style={styles.timeRulerText}>00:00        00:05        00:10        00:15        00:20</Text>
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    height: 180,
    width: '100%',
    backgroundColor: theme.colors.surface,
    position: 'relative',
    justifyContent: 'center',
    paddingTop: theme.spacing.lg,
  },
  track: {
    flexDirection: 'row',
    height: 60,
    alignItems: 'center',
  },
  clipBlock: {
    height: '100%',
    borderRadius: theme.radii.sm,
    marginHorizontal: 1, // small gap between clips
    overflow: 'hidden',
    position: 'relative',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.2)',
  },
  thumbnailContainer: {
    flexDirection: 'row',
    width: '100%',
    height: '100%',
    opacity: 0.8,
  },
  thumbnailMock: {
    width: 40,
    height: '100%',
    borderRightWidth: 1,
    borderRightColor: 'rgba(0,0,0,0.3)',
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: 'rgba(0,0,0,0.1)',
  },
  thumbnailText: {
    fontSize: 6,
    color: '#FFF',
    opacity: 0.5,
  },
  trimHandle: {
    position: 'absolute',
    top: 0,
    bottom: 0,
    width: 12,
    backgroundColor: '#FFF',
    justifyContent: 'center',
    alignItems: 'center',
  },
  trimLeft: {
    left: 0,
    borderTopLeftRadius: theme.radii.sm,
    borderBottomLeftRadius: theme.radii.sm,
  },
  trimRight: {
    right: 0,
    borderTopRightRadius: theme.radii.sm,
    borderBottomRightRadius: theme.radii.sm,
  },
  playhead: {
    position: 'absolute',
    left: width / 2, // Centered
    top: 10,
    bottom: 0,
    width: 2,
    backgroundColor: theme.colors.text,
    zIndex: 10,
    shadowColor: theme.colors.text,
    shadowOpacity: 0.8,
    shadowOffset: { width: 0, height: 0 },
    shadowRadius: 5,
  },
  timeRuler: {
    position: 'absolute',
    top: 5,
    left: 0,
    right: 0,
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: width / 2,
  },
  timeRulerText: {
    color: theme.colors.textMuted,
    fontSize: 10,
    letterSpacing: 2,
  },
});
