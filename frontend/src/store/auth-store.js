import { create } from 'zustand';

export const useAuthStore = create((set) => ({
  user: null,
  profile: null,
  isLoading: true,
  setUser: (user) => set({ user }),
  setProfile: (profile) => set({ profile }),
  setLoading: (isLoading) => set({ isLoading }),
  setAuth: (user, profile) => set({ user, profile, isLoading: false }),
  reset: () => set({ user: null, profile: null }),
}));
