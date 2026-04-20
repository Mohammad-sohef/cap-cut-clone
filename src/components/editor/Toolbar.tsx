import React from 'react';
import { View, Text, StyleSheet, ScrollView, Pressable } from 'react-native';
import { Scissors, Split, Type, Music, Sparkles } from 'lucide-react-native';
import { theme } from '../../theme/theme';

export const Toolbar = ({ onAutoMontage }: { onAutoMontage: () => void }) => {
  const tools = [
    { id: 'trim', label: 'Trim', icon: <Scissors color={theme.colors.text} size={24} /> },
    { id: 'split', label: 'Split', icon: <Split color={theme.colors.text} size={24} /> },
    { id: 'text', label: 'Text', icon: <Type color={theme.colors.text} size={24} /> },
    { id: 'audio', label: 'Audio', icon: <Music color={theme.colors.text} size={24} /> },
    { id: 'montage', label: 'Auto Montage', icon: <Sparkles color={theme.colors.accent} size={24} /> },
  ];

  return (
    <View style={styles.container}>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.scrollContent}>
        {tools.map((tool) => (
          <Pressable 
            key={tool.id} 
            style={({ pressed }) => [styles.toolItem, pressed && styles.pressed]}
            onPress={tool.id === 'montage' ? onAutoMontage : undefined}
          >
            {tool.icon}
            <Text style={[styles.toolLabel, tool.id === 'montage' && { color: theme.colors.accent }]}>
              {tool.label}
            </Text>
          </Pressable>
        ))}
      </ScrollView>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: 'center',
    backgroundColor: theme.colors.background,
  },
  scrollContent: {
    paddingHorizontal: theme.spacing.lg,
    paddingVertical: theme.spacing.md,
    gap: theme.spacing.xl,
  },
  toolItem: {
    alignItems: 'center',
    justifyContent: 'center',
    gap: theme.spacing.xs,
  },
  pressed: {
    opacity: 0.6,
  },
  toolLabel: {
    color: theme.colors.text,
    fontSize: 12,
    fontWeight: theme.fonts.weightMedium,
  },
});
