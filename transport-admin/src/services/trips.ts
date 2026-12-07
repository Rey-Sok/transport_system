import { api } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { ApiMeta, ApiResponse, ApiTrip, ApiTripSeat } from "@/types/api";

export async function getTrips(params?: {
  date?: string;
  route_id?: number;
  vehicle_id?: number;
  driver_id?: number;
  status?: string;
  page?: number;
  per_page?: number;
}): Promise<{ data: ApiTrip[]; meta?: ApiMeta }> {
  const res = await api.get<ApiResponse<ApiTrip[]>>(ENDPOINTS.trips, { params });
  return { data: res.data.data ?? [], meta: res.data.meta };
}

export async function createTrip(payload: {
  route_id: number;
  vehicle_id: number;
  driver_id: number;
  departure_datetime: string;
  ticket_price: number;
  discount_percent?: number;
}): Promise<ApiTrip> {
  const res = await api.post<ApiResponse<ApiTrip>>(ENDPOINTS.trips, payload);
  return res.data.data;
}

export async function updateTrip(
  id: number,
  payload: {
    vehicle_id?: number;
    driver_id?: number;
    departure_datetime?: string;
    ticket_price?: number;
    discount_percent?: number;
  }
): Promise<ApiTrip> {
  const res = await api.put<ApiResponse<ApiTrip>>(`${ENDPOINTS.trips}/${id}`, payload);
  return res.data.data;
}

export async function cancelTrip(id: number, reason: string): Promise<void> {
  await api.patch(`${ENDPOINTS.trips}/${id}/cancel`, { reason });
}

export async function getTripSeats(tripId: number): Promise<ApiTripSeat[]> {
  const res = await api.get<ApiResponse<ApiTripSeat[]>>(`${ENDPOINTS.trips}/${tripId}/seats`);
  return res.data.data ?? [];
}

export async function holdTripSeats(tripId: number, seat_ids: number[]): Promise<{ expires_at: string; seat_ids: number[] }> {
  const res = await api.post<ApiResponse<{ expires_at: string; seat_ids: number[] }>>(
    `${ENDPOINTS.trips}/${tripId}/seats/hold`,
    { seat_ids }
  );
  return res.data.data;
}

export async function releaseTripSeatHolds(tripId: number): Promise<void> {
  await api.delete(`${ENDPOINTS.trips}/${tripId}/seats/hold`);
}
