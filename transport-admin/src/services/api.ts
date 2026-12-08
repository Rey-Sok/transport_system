import axios, { AxiosError, InternalAxiosRequestConfig } from "axios";
import type { ApiResponse, AuthTokenPair, StaffUser } from "@/types/api";

const DEFAULT_BASE_URL = "https://transport-api-rnn3.onrender.com/api/v1";
// In the browser, route requests through Next.js same-origin proxy (/api/v1)
// so CORS does not block PATCH or custom headers from localhost.
export const API_BASE_URL =
  typeof window !== "undefined" ? "/api/v1" : process.env.NEXT_PUBLIC_API_BASE_URL || DEFAULT_BASE_URL;

const ACCESS_TOKEN_KEY = "camride_access_token";
const REFRESH_TOKEN_KEY = "camride_refresh_token";
const USER_KEY = "camride_user";

export function getAccessToken(): string | null {
  if (typeof window === "undefined") return null;
  return localStorage.getItem(ACCESS_TOKEN_KEY);
}

export function getRefreshToken(): string | null {
  if (typeof window === "undefined") return null;
  return localStorage.getItem(REFRESH_TOKEN_KEY);
}

export function getStoredUser(): StaffUser | null {
  if (typeof window === "undefined") return null;
  try {
    const raw = localStorage.getItem(USER_KEY);
    return raw ? (JSON.parse(raw) as StaffUser) : null;
  } catch {
    return null;
  }
}

export function saveAuthSession(tokens: AuthTokenPair, user?: StaffUser | null): void {
  if (typeof window === "undefined") return;
  localStorage.setItem(ACCESS_TOKEN_KEY, tokens.access_token);
  if (tokens.refresh_token) {
    localStorage.setItem(REFRESH_TOKEN_KEY, tokens.refresh_token);
  }
  if (user) {
    localStorage.setItem(USER_KEY, JSON.stringify(user));
  }
}

export function saveStoredUser(user: StaffUser): void {
  if (typeof window === "undefined") return;
  localStorage.setItem(USER_KEY, JSON.stringify(user));
}

export function clearAuthSession(): void {
  if (typeof window === "undefined") return;
  localStorage.removeItem(ACCESS_TOKEN_KEY);
  localStorage.removeItem(REFRESH_TOKEN_KEY);
  localStorage.removeItem(USER_KEY);
}

/** Shared Axios instance. Every service call goes through this. */
export const api = axios.create({
  baseURL: API_BASE_URL,
  timeout: 30000, // Render free-tier cold starts can take up to 20-30s
  headers: { "Content-Type": "application/json" },
});

api.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  const token = getAccessToken();
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

let refreshPromise: Promise<string | null> | null = null;

async function refreshAccessToken(): Promise<string | null> {
  const refreshToken = getRefreshToken();
  if (!refreshToken) return null;
  try {
    const res = await axios.post<ApiResponse<AuthTokenPair>>(
      `${API_BASE_URL}/refresh`,
      { refresh_token: refreshToken },
      { headers: { "Content-Type": "application/json" }, timeout: 20000 }
    );
    const tokens = res.data?.data;
    if (tokens?.access_token) {
      saveAuthSession(tokens);
      return tokens.access_token;
    }
    return null;
  } catch {
    return null;
  }
}

api.interceptors.response.use(
  (response) => response,
  async (error: AxiosError) => {
    const original = error.config as (InternalAxiosRequestConfig & { _retry?: boolean }) | undefined;
    const url = original?.url || "";
    const isAuthRoute = url.includes("/login") || url.includes("/refresh");

    if (error.response?.status === 401 && original && !original._retry && !isAuthRoute) {
      original._retry = true;
      if (!refreshPromise) {
        refreshPromise = refreshAccessToken().finally(() => {
          refreshPromise = null;
        });
      }
      const newToken = await refreshPromise;
      if (newToken) {
        original.headers.Authorization = `Bearer ${newToken}`;
        return api(original);
      }
      clearAuthSession();
      if (typeof window !== "undefined" && !window.location.pathname.startsWith("/login")) {
        window.location.href = "/login";
      }
    }

    return Promise.reject(error);
  }
);

export function getApiErrorMessage(err: unknown, fallback = "មានបញ្ហាក្នុងការភ្ជាប់ទៅកាន់ម៉ាស៊ីនមេ"): string {
  if (axios.isAxiosError(err)) {
    const data = err.response?.data as
      | { error?: { message?: string }; details?: string; message?: string }
      | undefined;
    const msg = data?.error?.message || data?.message;
    if (msg && data?.details) return `${msg}: ${data.details}`;
    return msg || data?.details || err.message || fallback;
  }
  if (err instanceof Error) return err.message;
  return fallback;
}
