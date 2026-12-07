import type { ApiLocation, ApiRoute } from "@/types/api";

export function buildLocationMap(locations: ApiLocation[]): Record<number, ApiLocation> {
  const map: Record<number, ApiLocation> = {};
  for (const loc of locations) {
    map[loc.location_id] = loc;
  }
  return map;
}

export function formatLocationName(loc?: ApiLocation): string {
  if (!loc) return "—";
  return loc.name_km || loc.name || `#${loc.location_id}`;
}

export function formatRouteLabel(route: ApiRoute | undefined, locMap: Record<number, ApiLocation>): string {
  if (!route) return "—";
  const from = formatLocationName(locMap[route.origin_id]);
  const to = formatLocationName(locMap[route.destination_id]);
  return `${from} → ${to}`;
}

export function formatDateTime(iso?: string): { date: string; time: string } {
  if (!iso) return { date: "—", time: "" };
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return { date: iso, time: "" };
  return {
    date: d.toLocaleDateString("km-KH", { year: "numeric", month: "short", day: "numeric" }),
    time: d.toLocaleTimeString("km-KH", { hour: "2-digit", minute: "2-digit" }),
  };
}

export function getInitials(firstName?: string, lastName?: string, fallback = "U"): string {
  const a = (firstName || "").trim()[0] ?? "";
  const b = (lastName || "").trim()[0] ?? "";
  return (a + b).toUpperCase() || fallback;
}
