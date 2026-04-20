import React from 'react';
import { StyleSheet, Text, View, ScrollView, Dimensions, Pressable } from 'react-native';
import { useRouter } from 'expo-router';
import { theme } from '../src/theme/theme';
import { AnimatedButton } from '../src/components/ui/AnimatedButton';
import { Plus, Settings, Video, MoreVertical, Sparkles } from 'lucide-react-native';

const { width } = Dimensions.get('window');

const MOCK_PROJECTS = [
  { id: '1', title: 'Summer Vacation', date: 'Oct 24, 2023', duration: '00:45', thumbnailColor: '#EF4444' },
  { id: '2', title: 'Product Demo', date: 'Oct 20, 2023', duration: '02:10', thumbnailColor: '#3B82F6' },
  { id: '3', title: 'Instagram Reel', date: 'Oct 15, 2023', duration: '00:15', thumbnailColor: '#10B981' },
];

export default function HomeScreen() {
  const router = useRouter();

  const handleNewProject = () => {
    router.push('/editor');
  };

  const handleAutoMontage = () => {
    // Feature demo mode, launch into editor with auto-montage flag (mocking here)
    router.push({ pathname: '/editor', params: { autoMontage: 'true' } });
  };

  return (
    <View style={styles.container}>
      {/* Header */}
      <View style={styles.header}>
        <Text style={styles.headerTitle}>Lumina</Text>
        <Pressable hitSlop={20}>
          <Settings color={theme.colors.textMuted} size={24} />
        </Pressable>
      </View>

      <ScrollView contentContainerStyle={styles.scrollContent} showsVerticalScrollIndicator={false}>
        {/* Action Panel */}
        <View style={styles.actionPanel}>
          <AnimatedButton
            title="New Project"
            icon={<Plus color={theme.colors.text} size={20} />}
            onPress={handleNewProject}
            style={styles.newProjectBtn}
          />
          <AnimatedButton
            title="Auto Montage Mode"
            icon={<Sparkles color={theme.colors.background} size={20} fill={theme.colors.text} />}
            onPress={handleAutoMontage}
            variant="secondary"
            style={styles.autoMontageBtn}
            textStyle={{ color: theme.colors.background }}
          />
        </View>

        {/* Recent Projects */}
        <View style={styles.recentSection}>
          <Text style={styles.sectionTitle}>Recent Projects</Text>
          <View style={styles.projectsGrid}>
            {MOCK_PROJECTS.map((project) => (
              <ProjectCard key={project.id} project={project} onPress={() => router.push('/editor')} />
            ))}
          </View>
        </View>
      </ScrollView>
    </View>
  );
}

const ProjectCard = ({ project, onPress }: { project: any, onPress: () => void }) => (
  <Pressable style={styles.projectCard} onPress={onPress}>
    <View style={[styles.thumbnail, { backgroundColor: project.thumbnailColor }]}>
      <Video color="#FFF" size={32} opacity={0.5} />
      <View style={styles.durationBadge}>
        <Text style={styles.durationText}>{project.duration}</Text>
      </View>
    </View>
    <View style={styles.projectInfo}>
      <View style={{ flex: 1 }}>
        <Text style={styles.projectTitle} numberOfLines={1}>{project.title}</Text>
        <Text style={styles.projectDate}>{project.date}</Text>
      </View>
      <Pressable hitSlop={10}>
        <MoreVertical color={theme.colors.textMuted} size={18} />
      </Pressable>
    </View>
  </Pressable>
);

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: theme.colors.background,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: theme.spacing.lg,
    paddingTop: theme.spacing.xl * 2, // safe area mock
    paddingBottom: theme.spacing.md,
  },
  headerTitle: {
    color: theme.colors.text,
    fontSize: 24,
    fontWeight: theme.fonts.weightBold,
    letterSpacing: 1,
  },
  scrollContent: {
    padding: theme.spacing.lg,
  },
  actionPanel: {
    gap: theme.spacing.md,
    marginBottom: theme.spacing.xl,
  },
  newProjectBtn: {
    paddingVertical: theme.spacing.lg,
    backgroundColor: theme.colors.primary,
  },
  autoMontageBtn: {
    paddingVertical: theme.spacing.lg,
    backgroundColor: theme.colors.text, // high contrast white
  },
  recentSection: {
    marginTop: theme.spacing.md,
  },
  sectionTitle: {
    color: theme.colors.text,
    fontSize: 18,
    fontWeight: theme.fonts.weightSemiBold,
    marginBottom: theme.spacing.md,
  },
  projectsGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    justifyContent: 'space-between',
    rowGap: theme.spacing.md,
  },
  projectCard: {
    width: (width - theme.spacing.lg * 2 - theme.spacing.md) / 2,
    backgroundColor: theme.colors.surface,
    borderRadius: theme.radii.md,
    overflow: 'hidden',
  },
  thumbnail: {
    height: 120,
    justifyContent: 'center',
    alignItems: 'center',
    position: 'relative',
  },
  durationBadge: {
    position: 'absolute',
    bottom: 8,
    right: 8,
    backgroundColor: 'rgba(0,0,0,0.6)',
    paddingHorizontal: 6,
    paddingVertical: 2,
    borderRadius: 4,
  },
  durationText: {
    color: theme.colors.text,
    fontSize: 10,
    fontWeight: theme.fonts.weightMedium,
  },
  projectInfo: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    padding: theme.spacing.sm,
  },
  projectTitle: {
    color: theme.colors.text,
    fontSize: 14,
    fontWeight: theme.fonts.weightSemiBold,
    marginBottom: 2,
  },
  projectDate: {
    color: theme.colors.textMuted,
    fontSize: 12,
  },
});
