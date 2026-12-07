"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { BarChart2, DollarSign, Users, RefreshCw, AlertCircle, Loader2, Route as RouteIcon } from "lucide-react";
import PageHero from "@/components/ui/PageHero";
import { getBookings } from "@/services/bookings";
import { getLocations } from "@/services/locations";
import { getPassengers } from "@/services/passengers";
import { getRoutes } from "@/services/routes";
import { getTrips } from "@/services/trips";
import { getApiErrorMessage } from "@/services/api";
import { buildLocationMap, formatRouteLabel } from "@/lib/format";
import type { ApiBooking, ApiLocation, ApiRoute, ApiTrip } from "@/types/api";

export default function ReportsPage() {
  const [bookings, setBookings] = useState<ApiBooking[]>([]);
  const [routes, setRoutes] = useState<ApiRoute[]>([]);
  const [locations, setLocations] = useState<ApiLocation[]>([]);
  const [trips, setTrips] = useState<ApiTrip[]>([]);
  const [passengerTotal, setPassengerTotal] = useState(0);
  const [bookingTotal, setBookingTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");
    const [bRes, rRes, locsRes, tRes, pRes] = await Promise.allSettled([
      getBookings({ page: 1, per_page: 100 }),
      getRoutes({ page: 1, per_page: 100 }),
      getLocations(),
      getTrips({ page: 1, per_page: 100 }),
      getPassengers({ page: 1, per_page: 1 }),
    ]);

    const errors: string[] = [];

    if (bRes.status === "fulfilled") {
      setBookings(bRes.value.data);
      setBookingTotal(bRes.value.meta?.total ?? bRes.value.data.length);
    } else {
      errors.push(`Bookings: ${getApiErrorMessage(bRes.reason)}`);
    }
    if (rRes.status === "fulfilled") {
      setRoutes(rRes.value.data);
    } else {
      errors.push(`Routes: ${getApiErrorMessage(rRes.reason)}`);
    }
    if (locsRes.status === "fulfilled") {
      setLocations(locsRes.value);
    }
    if (tRes.status === "fulfilled") {
      setTrips(tRes.value.data);
    } else {
      errors.push(`Trips: ${getApiErrorMessage(tRes.reason)}`);
    }
    if (pRes.status === "fulfilled") {
      setPassengerTotal(pRes.value.meta?.total ?? pRes.value.data.length);
    } else {
      errors.push(`Passengers: ${getApiErrorMessage(pRes.reason)}`);
    }

    if (errors.length > 0) setError(errors.join(" · "));
    setLoading(false);
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const locMap = useMemo(() => buildLocationMap(locations), [locations]);

  const totalRevenue = useMemo(
    () =>
      bookings
        .filter((b) => b.booking_status !== "cancelled" && b.booking_status !== "expired")
        .reduce((s, b) => s + (b.total_amount || 0), 0),
    [bookings]
  );

  const routeBreakdown = useMemo(() => {
    const tripToRoute: Record<number, number> = {};
    for (const t of trips) tripToRoute[t.trip_id] = t.route_id;

    const counts: Record<number, { revenue: number; count: number }> = {};
    for (const b of bookings) {
      const rId = tripToRoute[b.trip_id];
      if (!rId) continue;
      if (!counts[rId]) counts[rId] = { revenue: 0, count: 0 };
      counts[rId].count += 1;
      if (b.booking_status !== "cancelled" && b.booking_status !== "expired") {
        counts[rId].revenue += b.total_amount || 0;
      }
    }

    return routes.map((r) => ({
      route: formatRouteLabel(r, locMap),
      revenue: counts[r.route_id]?.revenue ?? 0,
      bookings: counts[r.route_id]?.count ?? 0,
      status: r.status,
    }));
  }, [routes, trips, bookings, locMap]);

  const maxRevenue = Math.max(1, ...routeBreakdown.map((r) => r.revenue));

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="ANALYTICS & REPORTS"
        badgeIcon={BarChart2}
        title="របាយការណ៍ និងការវិភាគចំណូល"
        description="តាមដានចំណូលសរុប ចំនួនការកក់ និងប្រសិទ្ធភាពតាមផ្លូវធ្វើដំណើរនីមួយៗ។"
        actions={
          <button
            type="button"
            onClick={loadData}
            disabled={loading}
            className="inline-flex items-center gap-2 rounded-xl border border-white/20 bg-white/10 px-4 py-3 text-sm font-semibold text-white transition hover:bg-white/20 disabled:opacity-50"
          >
            <RefreshCw className={`h-4 w-4 ${loading ? "animate-spin" : ""}`} /> ផ្ទុកឡើងវិញ
          </button>
        }
        metrics={[
          { label: "ចំណូលសរុប", value: `$${totalRevenue.toLocaleString()}`, sublabel: "ពីការកក់សកម្ម", icon: DollarSign, tone: "emerald" },
          { label: "ការកក់សរុប", value: bookingTotal.toLocaleString(), sublabel: `${routes.length} ផ្លូវ`, icon: BarChart2, tone: "blue" },
        ]}
      />

      {error && (
        <div className="flex items-center gap-2 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle className="h-4 w-4 shrink-0" />
          <span>{error}</span>
        </div>
      )}

      {/* Summary cards */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {[
          { label: "ចំណូលសរុប", value: `$${totalRevenue.toLocaleString()}`, note: "ពីការកក់សកម្ម", positive: true, icon: DollarSign, cls: "bg-emerald-50 text-emerald-600" },
          { label: "ការកក់សរុប", value: bookingTotal.toLocaleString(), note: "កំណត់ត្រាសរុប", positive: true, icon: BarChart2, cls: "bg-blue-50 text-blue-600" },
          { label: "អ្នកដំណើរសរុប", value: passengerTotal.toLocaleString(), note: "គណនីចុះឈ្មោះ", positive: true, icon: Users, cls: "bg-orange-50 text-accent" },
          { label: "ផ្លូវដឹកជញ្ជូន", value: routes.length.toLocaleString(), note: `${trips.length} ជើងដំណើរ`, positive: true, icon: RouteIcon, cls: "bg-purple-50 text-purple-600" },
        ].map((c) => (
          <div key={c.label} className="rounded-xl border border-line bg-white p-4 shadow-sm">
            <div className="flex items-start justify-between gap-2">
              <p className="text-xs text-muted">{c.label}</p>
              <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${c.cls}`}>
                <c.icon className="h-4 w-4" />
              </span>
            </div>
            <p className="mt-3 text-2xl font-bold">{c.value}</p>
            <p className={`mt-1 text-xs font-medium ${c.positive ? "text-emerald-600" : "text-muted"}`}>{c.note}</p>
          </div>
        ))}
      </div>

      {loading ? (
        <div className="flex items-center justify-center rounded-xl border border-line bg-white py-20 text-sm text-muted gap-2">
          <Loader2 className="h-5 w-5 animate-spin text-accent" /> កំពុងទាញយករបាយការណ៍...
        </div>
      ) : (
        <section className="rounded-xl border border-line bg-white shadow-sm">
          <div className="border-b border-line p-4">
            <h2 className="font-bold">ចំណូលតាមផ្លូវធ្វើដំណើរ</h2>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead className="border-b border-line bg-surface text-xs text-muted">
                <tr>
                  <th className="px-4 py-3 font-semibold">ផ្លូវ</th>
                  <th className="px-4 py-3 font-semibold">ចំនួនកក់</th>
                  <th className="px-4 py-3 font-semibold">ចំណូល</th>
                  <th className="px-4 py-3 font-semibold">សមាមាត្រ</th>
                </tr>
              </thead>
              <tbody>
                {routeBreakdown.length === 0 ? (
                  <tr>
                    <td colSpan={4} className="px-4 py-10 text-center text-muted">
                      មិនទាន់មានទិន្នន័យទេ
                    </td>
                  </tr>
                ) : (
                  routeBreakdown.map((r) => (
                    <tr key={r.route} className="border-b border-line last:border-0 hover:bg-surface/50">
                      <td className="px-4 py-3 font-semibold">{r.route}</td>
                      <td className="px-4 py-3">{r.bookings.toLocaleString()}</td>
                      <td className="px-4 py-3 font-bold text-accent">${r.revenue.toLocaleString()}</td>
                      <td className="px-4 py-3">
                        <div className="h-2 w-32 overflow-hidden rounded-full bg-line">
                          <div className="h-full rounded-full bg-ink" style={{ width: `${(r.revenue / maxRevenue) * 100}%` }} />
                        </div>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </section>
      )}
    </div>
  );
}
