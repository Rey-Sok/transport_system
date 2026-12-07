import { api } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { ApiLocation, ApiResponse } from "@/types/api";

export async function getLocations(): Promise<ApiLocation[]> {
  const res = await api.get<ApiResponse<ApiLocation[]>>(ENDPOINTS.locations);
  return res.data.data ?? [];
}

export async function createLocation(payload: {
  name: string;
  name_km?: string;
  address?: string;
  latitude?: number;
  longitude?: number;
}): Promise<ApiLocation> {
  const res = await api.post<ApiResponse<ApiLocation>>(ENDPOINTS.locations, payload);
  return res.data.data;
}

export async function updateLocation(
  id: number,
  payload: {
    name: string;
    name_km?: string;
    address?: string;
    latitude?: number;
    longitude?: number;
  }
): Promise<ApiLocation> {
  const res = await api.put<ApiResponse<ApiLocation>>(`${ENDPOINTS.locations}/${id}`, payload);
  return res.data.data;
}

export async function deleteLocation(id: number): Promise<void> {
  await api.delete(`${ENDPOINTS.locations}/${id}`);
}
