import api from './api';
import type { LoginCredentials, AuthTokens, User } from '../types';

export const authService = {
  login: async (credentials: LoginCredentials): Promise<AuthTokens> => {
    // Use the dedicated admin login endpoint which validates admin role
    const res = await api.post('/api/admin/auth/login/', credentials);
    const { access, refresh } = res.data.tokens;
    localStorage.setItem('access_token', access);
    localStorage.setItem('refresh_token', refresh);
    // Store user info for quick access
    localStorage.setItem('admin_user', JSON.stringify(res.data.user));
    return { access, refresh };
  },

  logout: () => {
    localStorage.removeItem('access_token');
    localStorage.removeItem('refresh_token');
    localStorage.removeItem('admin_user');
    window.location.href = '/login';
  },

  getProfile: async (): Promise<User> => {
    // Try to get from local storage first for speed
    const cached = localStorage.getItem('admin_user');
    if (cached) {
      return JSON.parse(cached);
    }
    const res = await api.get('/api/auth/profile/');
    return res.data;
  },

  isAuthenticated: (): boolean => {
    return !!localStorage.getItem('access_token');
  },
};

export default authService;
