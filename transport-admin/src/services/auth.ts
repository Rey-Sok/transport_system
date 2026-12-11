import { api, clearAuthSession, getRefreshToken, saveAuthSession, saveStoredUser } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { ApiResponse, AuthTokenPair, StaffUser } from "@/types/api";

export interface LoginPayload {
  email: string;
  password: string;
  user_type?: "staff" | "passenger";
}

export interface LoginData {
  tokens: AuthTokenPair;
  user: StaffUser;
}

export async function login(payload: LoginPayload): Promise<LoginData> {
  const res = await api.post<ApiResponse<LoginData>>(ENDPOINTS.login, {
    email: payload.email,
    password: payload.password,
    user_type: payload.user_type ?? "staff",
  });
  const data = res.data.data;
  saveAuthSession(data.tokens, data.user);
  return data;
}

export async function logout(): Promise<void> {
  const refresh_token = getRefreshToken();
  try {
    if (refresh_token) {
      await api.post(ENDPOINTS.logout, { refresh_token });
    }
  } finally {
    clearAuthSession();
  }
}

export async function getMe(): Promise<StaffUser> {
  const res = await api.get<ApiResponse<StaffUser>>(ENDPOINTS.me);
  if (res.data.data) {
    saveStoredUser(res.data.data);
  }
  return res.data.data;
}

export async function updateMe(payload: {
  first_name?: string;
  last_name?: string;
  phone_number?: string;
  gender?: string;
  birthday?: string;
  nationality?: string;
  profile_image?: string;
}): Promise<StaffUser> {
  const res = await api.put<ApiResponse<StaffUser>>(ENDPOINTS.me, payload);
  if (res.data.data) {
    saveStoredUser(res.data.data);
  }
  return res.data.data;
}

export async function changePassword(payload: {
  current_password: string;
  new_password: string;
}): Promise<void> {
  await api.patch(ENDPOINTS.changePassword, payload);
}

export async function forgotPassword(payload: {
  email: string;
  user_type?: "staff" | "passenger";
}): Promise<void> {
  await api.post(ENDPOINTS.forgotPassword, {
    email: payload.email,
    user_type: payload.user_type ?? "staff",
  });
}

export async function verifyResetOtp(payload: {
  email: string;
  otp: string;
  user_type?: "staff" | "passenger";
}): Promise<{ reset_token: string; expires_in: number }> {
  const res = await api.post<ApiResponse<{ reset_token: string; expires_in: number }>>(
    ENDPOINTS.verifyResetOtp,
    {
      email: payload.email,
      otp: payload.otp,
      user_type: payload.user_type ?? "staff",
    }
  );
  return res.data.data;
}

export async function resetPassword(payload: {
  reset_token: string;
  new_password: string;
}): Promise<void> {
  await api.post(ENDPOINTS.resetPassword, payload);
}
