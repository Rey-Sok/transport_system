import { api } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { ApiBooking, ApiBookingDetails, ApiMeta, ApiResponse } from "@/types/api";

export async function getBookings(params?: {
  trip_id?: number;
  date?: string;
  status?: string;
  booking_code?: string;
  page?: number;
  per_page?: number;
}): Promise<{ data: ApiBooking[]; meta?: ApiMeta }> {
  const res = await api.get<ApiResponse<ApiBooking[]>>(ENDPOINTS.bookings, { params });
  return { data: res.data.data ?? [], meta: res.data.meta };
}

export async function getBookingById(id: number): Promise<ApiBookingDetails> {
  const res = await api.get<ApiResponse<ApiBookingDetails>>(`${ENDPOINTS.bookings}/${id}`);
  return res.data.data;
}

export async function createBooking(payload: {
  trip_id: number;
  seat_ids: number[];
  boarding_stop_id?: number;
  dropoff_stop_id?: number;
}): Promise<ApiBooking> {
  const res = await api.post<ApiResponse<ApiBooking>>(ENDPOINTS.bookings, payload);
  return res.data.data;
}

export async function checkInBooking(booking_code: string): Promise<void> {
  await api.post(ENDPOINTS.bookingCheckIn, { booking_code });
}

export async function cancelBooking(id: number, reason: string): Promise<void> {
  await api.post(`${ENDPOINTS.bookings}/${id}/cancel`, { reason });
}
