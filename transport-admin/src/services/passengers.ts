import { api } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { ApiMeta, ApiPassenger, ApiResponse } from "@/types/api";

export async function getPassengers(params?: {
  page?: number;
  per_page?: number;
}): Promise<{ data: ApiPassenger[]; meta?: ApiMeta }> {
  const res = await api.get<ApiResponse<ApiPassenger[]>>(ENDPOINTS.passengers, { params });
  return { data: res.data.data ?? [], meta: res.data.meta };
}

export async function getPassengerById(id: number): Promise<ApiPassenger> {
  const res = await api.get<ApiResponse<ApiPassenger>>(`${ENDPOINTS.passenger}/${id}`);
  return res.data.data;
}

export async function createPassenger(payload: {
  first_name: string;
  last_name: string;
  email: string;
  phone_number: string;
  password: string;
  gender: "MALE" | "FEMALE" | "OTHER";
  birthday?: string;
  nationality?: string;
}): Promise<ApiPassenger> {
  const res = await api.post<ApiResponse<ApiPassenger>>(ENDPOINTS.passenger, payload);
  return res.data.data;
}

export async function updatePassenger(
  id: number,
  payload: {
    first_name?: string;
    last_name?: string;
    email?: string;
    phone_number?: string;
    gender?: string;
    birthday?: string;
    nationality?: string;
    password?: string;
  }
): Promise<ApiPassenger> {
  const res = await api.put<ApiResponse<ApiPassenger>>(`${ENDPOINTS.passenger}/${id}`, payload);
  return res.data.data;
}

export async function deletePassenger(id: number): Promise<void> {
  await api.delete(`${ENDPOINTS.passenger}/${id}`);
}
