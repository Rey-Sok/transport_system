import { api } from "./api";
import { ENDPOINTS } from "./endpoints";
import type { ApiPaymentMethod, ApiPermission, ApiResponse, ApiRole } from "@/types/api";

function normalizeArray<T>(value: unknown, keys: string[] = []): T[] {
  if (Array.isArray(value)) return value as T[];

  if (value && typeof value === "object") {
    const record = value as Record<string, unknown>;
    for (const key of ["data", "items", "results", ...keys]) {
      if (Array.isArray(record[key])) return record[key] as T[];
    }
  }

  return [];
}

export async function getRoles(): Promise<ApiRole[]> {
  const res = await api.get<ApiResponse<ApiRole[]>>(ENDPOINTS.roles);
  return normalizeArray<ApiRole>(res.data.data);
}

export async function getPermissions(): Promise<ApiPermission[]> {
  const res = await api.get<ApiResponse<ApiPermission[]>>(ENDPOINTS.permissions);
  return normalizeArray<ApiPermission>(res.data.data, ["permissions"]);
}

export async function getRolePermissions(roleId: number): Promise<ApiPermission[]> {
  const res = await api.get<ApiResponse<ApiPermission[]>>(`${ENDPOINTS.roles}/${roleId}/permissions`);
  return normalizeArray<ApiPermission>(res.data.data, ["permissions"]);
}

export async function updateRolePermissions(roleId: number, permission_ids: number[]): Promise<void> {
  await api.put(`${ENDPOINTS.roles}/${roleId}/permissions`, { permission_ids });
}

export async function getPaymentMethods(): Promise<ApiPaymentMethod[]> {
  const res = await api.get<ApiResponse<ApiPaymentMethod[]>>(ENDPOINTS.paymentMethods);
  return normalizeArray<ApiPaymentMethod>(res.data.data, ["payment_methods"]);
}
