import { api } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { ApiResponse, ApiStation } from "@/types/api";

export interface StationPayload {
  location_id: number;
  stop_name: string;
  route_id?: number;
  stop_order?: number;
  arrival_offset_minutes?: number;
  address?: string;
  latitude?: number;
  longitude?: number;
  google_place_id?: string;
  clear_route?: boolean;
}

export async function getStations(params?: {
  location_id?: number;
  route_id?: number;
}): Promise<ApiStation[]> {
  const res = await api.get<ApiResponse<ApiStation[]>>(ENDPOINTS.stations, { params });
  return res.data.data ?? [];
}

export async function createStation(payload: StationPayload): Promise<ApiStation> {
  const res = await api.post<ApiResponse<ApiStation>>(ENDPOINTS.stations, payload);
  return res.data.data;
}

export async function updateStation(id: number, payload: Partial<StationPayload>): Promise<ApiStation> {
  const res = await api.put<ApiResponse<ApiStation>>(`${ENDPOINTS.stations}/${id}`, payload);
  return res.data.data;
}

export async function deleteStation(id: number): Promise<void> {
  await api.delete(`${ENDPOINTS.stations}/${id}`);
}
