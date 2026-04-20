export const theme = {
  colors: {
    background: '#0F0F0F',
    surface: '#1E1E1E',
    surfaceLight: '#2A2A2A',
    surfaceHighlight: '#3A3A3A',
    primary: '#7C3AED', // Purple
    secondary: '#3B82F6', // Blue
    accent: '#10B981', // Emerald/Success
    text: '#FFFFFF',
    textMuted: '#9CA3AF',
    danger: '#EF4444',
  },
  spacing: {
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
  },
  radii: {
    sm: 8,
    md: 12,
    lg: 16,
    xl: 24,
    full: 9999,
  },
  fonts: {
    weightBold: '700' as const,
    weightMedium: '500' as const,
    weightSemiBold: '600' as const,
    weightRegular: '400' as const,
  }
};
