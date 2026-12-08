import { api } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { ApiMeta, ApiResponse, ApiRoute, ApiStation } from "@/types/api";

export async function getRoutes(params?: {
  page?: number;
  per_page?: number;
  origin_id?: number;
  destination_id?: number;
  origin?: string;
  destination?: string;
}): Promise<{ data: ApiRoute[]; meta?: ApiMeta }> {
  const res = await api.get<ApiResponse<ApiRoute[]>>(ENDPOINTS.routes, { params });
  return { data: res.data.data ?? [], meta: res.data.meta };
}

export async function createRoute(payload: {
  origin_id: number;
  destination_id: number;
  distance_km: number;
  estimated_duration_minutes: number;
}): Promise<ApiRoute> {
  const res = await api.post<ApiResponse<ApiRoute>>(ENDPOINTS.routes, payload);
  return res.data.data;
}

export async function updateRoute(
  id: number,
  payload: {
    origin_id: number;
    destination_id: number;
    distance_km: number;
    estimated_duration_minutes: number;
  }
): Promise<ApiRoute> {
  const res = await api.put<ApiResponse<ApiRoute>>(`${ENDPOINTS.routes}/${id}`, payload);
  return res.data.data;
}

export async function updateRouteStatus(id: number, status: string): Promise<void> {
  await api.patch(`${ENDPOINTS.routes}/${id}/status`, { status });
}

export async function getRouteStations(routeId: number): Promise<ApiStation[]> {
  const res = await api.get<ApiResponse<ApiStation[]>>(`${ENDPOINTS.routes}/${routeId}/stations`);
  return res.data.data ?? [];
}
