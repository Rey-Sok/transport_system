import { api } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { ApiPaymentQRResult, ApiPaymentResult, ApiResponse } from "@/types/api";

export async function generatePaymentQR(booking_id: number): Promise<ApiPaymentQRResult> {
  const res = await api.post<ApiResponse<ApiPaymentQRResult>>(ENDPOINTS.paymentsGenQr, { booking_id });
  return res.data.data;
}

export async function getPaymentStatus(tranId: string): Promise<ApiPaymentResult> {
  const res = await api.get<ApiResponse<ApiPaymentResult>>(`${ENDPOINTS.payments}/${encodeURIComponent(tranId)}`);
  return res.data.data;
}

export async function verifyPayment(tranId: string): Promise<ApiPaymentResult> {
  const res = await api.post<ApiResponse<ApiPaymentResult>>(
    `${ENDPOINTS.payments}/${encodeURIComponent(tranId)}/verify`
  );
  return res.data.data;
}
