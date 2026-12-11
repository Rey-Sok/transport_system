import { api } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { AccountStatus, ApiDriverDetails, ApiMeta, ApiResponse, ApiStaffView } from "@/types/api";

export async function getDrivers(params?: {
  status?: string;
  page?: number;
  per_page?: number;
}): Promise<{ data: ApiStaffView[]; meta?: ApiMeta }> {
  const res = await api.get<ApiResponse<ApiStaffView[]>>(ENDPOINTS.drivers, { params });
  return { data: res.data.data ?? [], meta: res.data.meta };
}

export async function getDriverById(id: number, params?: { page?: number; per_page?: number }): Promise<ApiDriverDetails> {
  const res = await api.get<ApiResponse<ApiDriverDetails>>(`${ENDPOINTS.drivers}/${id}`, { params });
  return res.data.data;
}

export async function getStaff(params?: {
  role?: string;
  status?: string;
  page?: number;
  per_page?: number;
}): Promise<{ data: ApiStaffView[]; meta?: ApiMeta }> {
  const res = await api.get<ApiResponse<ApiStaffView[]>>(ENDPOINTS.staff, { params });
  return { data: res.data.data ?? [], meta: res.data.meta };
}

export async function createStaff(payload: {
  email: string;
  first_name: string;
  last_name: string;
  phone_number?: string;
  password: string;
  role: "DRIVER" | "STAFF";
  birthday?: string;
  license_number?: string;
  license_expiry?: string;
}): Promise<ApiStaffView> {
  const res = await api.post<ApiResponse<ApiStaffView>>(ENDPOINTS.staff, payload);
  return res.data.data;
}

export async function updateStaff(
  id: number,
  payload: {
    email?: string;
    first_name?: string;
    last_name?: string;
    phone_number?: string;
    role?: "DRIVER" | "STAFF" | "ADMIN";
    birthday?: string;
    license_number?: string;
    license_expiry?: string;
  }
): Promise<ApiStaffView> {
  const res = await api.put<ApiResponse<ApiStaffView>>(`${ENDPOINTS.staff}/${id}`, payload);
  return res.data.data;
}

export async function updateStaffStatus(id: number, status: AccountStatus): Promise<void> {
  await api.patch(`${ENDPOINTS.staff}/${id}/status`, { status });
}

export async function resetStaffPassword(id: number, new_password: string): Promise<void> {
  await api.post(`${ENDPOINTS.staff}/${id}/reset-password`, { new_password });
}
