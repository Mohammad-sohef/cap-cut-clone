import { create } from 'zustand';

export type Clip = {
  id: string;
  uri: string;
  duration: number; // in seconds
  startTrim: number;
  endTrim: number;
  type: 'video' | 'audio' | 'text';
  color?: string; // For mock UI block colors
  text?: string;
  thumbnailUrls?: string[]; // Array of mocked thumbnails
};

type EditorState = {
  clips: Clip[];
  currentTime: number;
  duration: number;
  isPlaying: boolean;
  selectedClipId: string | null;
  addClip: (clip: Clip) => void;
  updateClip: (id: string, updates: Partial<Clip>) => void;
  removeClip: (id: string) => void;
  setCurrentTime: (time: number) => void;
  setIsPlaying: (isPlaying: boolean) => void;
  setSelectedClipId: (id: string | null) => void;
  clearClips: () => void;
};

export const useEditorStore = create<EditorState>((set) => ({
  clips: [],
  currentTime: 0,
  duration: 0,
  isPlaying: false,
  selectedClipId: null,
  addClip: (clip) =>
    set((state) => {
      const newDuration = state.clips.reduce(
        (acc, c) => acc + (c.endTrim - c.startTrim),
        0
      ) + (clip.endTrim - clip.startTrim);
      return { clips: [...state.clips, clip], duration: newDuration };
    }),
  updateClip: (id, updates) =>
    set((state) => {
      const updatedClips = state.clips.map((clip) =>
        clip.id === id ? { ...clip, ...updates } : clip
      );
      const newDuration = updatedClips.reduce(
        (acc, c) => acc + (c.endTrim - c.startTrim),
        0
      );
      return { clips: updatedClips, duration: newDuration };
    }),
  removeClip: (id) =>
    set((state) => {
      const updatedClips = state.clips.filter((clip) => clip.id !== id);
      const newDuration = updatedClips.reduce(
        (acc, c) => acc + (c.endTrim - c.startTrim),
        0
      );
      return { clips: updatedClips, duration: newDuration };
    }),
  setCurrentTime: (time) => set({ currentTime: time }),
  setIsPlaying: (isPlaying) => set({ isPlaying }),
  setSelectedClipId: (id) => set({ selectedClipId: id }),
  clearClips: () => set({ clips: [], duration: 0, currentTime: 0, isPlaying: false, selectedClipId: null }),
}));
