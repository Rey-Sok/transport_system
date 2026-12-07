"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import {
  CalendarClock,
  Plus,
  RefreshCw,
  AlertCircle,
  Loader2,
  X,
  Pencil,
  XCircle,
  Armchair,
  ChevronLeft,
  ChevronRight,
  Clock,
  CheckCircle,
} from "lucide-react";
import { cn } from "@/lib/utils";
import PageHero from "@/components/ui/PageHero";
import { cancelTrip, createTrip, getTrips, getTripSeats, updateTrip } from "@/services/trips";
import { getRoutes } from "@/services/routes";
import { getLocations } from "@/services/locations";
import { getVehicles } from "@/services/vehicles";
import { getDrivers } from "@/services/drivers";
import { getApiErrorMessage } from "@/services/api";
import { buildLocationMap, formatDateTime, formatRouteLabel } from "@/lib/format";
import { useToast } from "@/components/ui/ToastProvider";
import type {
  ApiLocation,
  ApiRoute,
  ApiStaffView,
  ApiTrip,
  ApiTripSeat,
  ApiTripStatus,
  ApiVehicle,
} from "@/types/api";

const PAGE_SIZE = 10;

const STATUS_LABEL: Record<ApiTripStatus, string> = {
  scheduled: "បានកំណត់ពេល",
  boarding: "កំពុងឡើងឡាន",
  ongoing: "កំពុងធ្វើដំណើរ",
  completed: "បានបញ្ចប់",
  cancelled: "បានបោះបង់",
};

const STATUS_CLASS: Record<ApiTripStatus, string> = {
  scheduled: "bg-blue-50 text-blue-700",
  boarding: "bg-amber-50 text-amber-700",
  ongoing: "bg-emerald-50 text-emerald-700",
  completed: "bg-slate-100 text-ink",
  cancelled: "bg-red-50 text-red-600",
};

const TABS: Array<{ value: "all" | ApiTripStatus; label: string }> = [
  { value: "all", label: "ទាំងអស់" },
  { value: "scheduled", label: "បានកំណត់ពេល" },
  { value: "boarding", label: "កំពុងឡើងឡាន" },
  { value: "ongoing", label: "កំពុងធ្វើដំណើរ" },
  { value: "completed", label: "បានបញ្ចប់" },
  { value: "cancelled", label: "បានបោះបង់" },
];

export default function TripsPage() {
  const { toast } = useToast();
  const [trips, setTrips] = useState<ApiTrip[]>([]);
  const [routes, setRoutes] = useState<ApiRoute[]>([]);
  const [locations, setLocations] = useState<ApiLocation[]>([]);
  const [vehicles, setVehicles] = useState<ApiVehicle[]>([]);
  const [drivers, setDrivers] = useState<ApiStaffView[]>([]);

  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [page, setPage] = useState(1);
  const [statusFilter, setStatusFilter] = useState<"all" | ApiTripStatus>("all");
  const [dateFilter, setDateFilter] = useState("");

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  // Create / Edit modal
  const [showModal, setShowModal] = useState(false);
  const [editingTrip, setEditingTrip] = useState<ApiTrip | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState("");

  const [routeId, setRouteId] = useState("");
  const [vehicleId, setVehicleId] = useState("");
  const [driverId, setDriverId] = useState("");
  const [departureDt, setDepartureDt] = useState("");
  const [ticketPrice, setTicketPrice] = useState("15");
  const [discountPercent, setDiscountPercent] = useState("0");

  // Seats modal
  const [seatsTrip, setSeatsTrip] = useState<ApiTrip | null>(null);
  const [seats, setSeats] = useState<ApiTripSeat[]>([]);
  const [seatsLoading, setSeatsLoading] = useState(false);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");
    const [tripsRes, routesRes, locsRes, vehRes, drvRes] = await Promise.allSettled([
      getTrips({
        page,
        per_page: PAGE_SIZE,
        status: statusFilter === "all" ? undefined : statusFilter,
        date: dateFilter || undefined,
      }),
      getRoutes({ page: 1, per_page: 100 }),
      getLocations(),
      getVehicles({ page: 1, per_page: 100 }),
      getDrivers({ page: 1, per_page: 100 }),
    ]);

    const errors: string[] = [];
    if (tripsRes.status === "fulfilled") {
      setTrips(tripsRes.value.data);
      setTotal(tripsRes.value.meta?.total ?? tripsRes.value.data.length);
      setTotalPages(Math.max(1, tripsRes.value.meta?.total_pages ?? 1));
    } else {
      errors.push(`Trips: ${getApiErrorMessage(tripsRes.reason)}`);
    }
    if (routesRes.status === "fulfilled") setRoutes(routesRes.value.data);
    if (locsRes.status === "fulfilled") setLocations(locsRes.value);
    if (vehRes.status === "fulfilled") setVehicles(vehRes.value.data);
    if (drvRes.status === "fulfilled") setDrivers(drvRes.value.data);
    if (errors.length > 0) setError(errors.join(" · "));
    setLoading(false);
  }, [page, statusFilter, dateFilter]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const locMap = useMemo(() => buildLocationMap(locations), [locations]);
  const routeMap = useMemo(() => {
    const m: Record<number, ApiRoute> = {};
    for (const r of routes) m[r.route_id] = r;
    return m;
  }, [routes]);
  const vehicleMap = useMemo(() => {
    const m: Record<number, ApiVehicle> = {};
    for (const v of vehicles) m[v.vehicle_id] = v;
    return m;
  }, [vehicles]);
  const driverMap = useMemo(() => {
    const m: Record<number, ApiStaffView> = {};
    for (const d of drivers) m[d.staff_id] = d;
    return m;
  }, [drivers]);

  function openCreate() {
    setEditingTrip(null);
    setFormError("");
    setRouteId(routes[0] ? String(routes[0].route_id) : "");
    setVehicleId(vehicles[0] ? String(vehicles[0].vehicle_id) : "");
    setDriverId(drivers[0] ? String(drivers[0].staff_id) : "");
    setDepartureDt("");
    setTicketPrice("15");
    setDiscountPercent("0");
    setShowModal(true);
  }

  function openEdit(trip: ApiTrip) {
    setEditingTrip(trip);
    setFormError("");
    setRouteId(String(trip.route_id));
    setVehicleId(String(trip.vehicle_id));
    setDriverId(String(trip.driver_id));
    const dt = new Date(trip.departure_datetime);
    const localIso = Number.isNaN(dt.getTime())
      ? ""
      : new Date(dt.getTime() - dt.getTimezoneOffset() * 60000).toISOString().slice(0, 16);
    setDepartureDt(localIso);
    setTicketPrice(String(trip.ticket_price));
    setDiscountPercent(String(trip.discount_percent ?? 0));
    setShowModal(true);
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setSubmitting(true);
    setFormError("");
    try {
      const isoDt = new Date(departureDt).toISOString();
      if (editingTrip) {
        await updateTrip(editingTrip.trip_id, {
          vehicle_id: Number(vehicleId),
          driver_id: Number(driverId),
          departure_datetime: isoDt,
          ticket_price: Number(ticketPrice),
          discount_percent: Number(discountPercent || 0),
        });
        toast.success("កែប្រែជើងដំណើរដោយជោគជ័យ");
      } else {
        await createTrip({
          route_id: Number(routeId),
          vehicle_id: Number(vehicleId),
          driver_id: Number(driverId),
          departure_datetime: isoDt,
          ticket_price: Number(ticketPrice),
          discount_percent: Number(discountPercent || 0),
        });
        toast.success("បង្កើតជើងដំណើរថ្មីដោយជោគជ័យ");
      }
      setShowModal(false);
      await loadData();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setFormError(msg);
      toast.error(msg);
    } finally {
      setSubmitting(false);
    }
  }

  async function handleCancelTrip(trip: ApiTrip) {
    const reason = window.prompt("សូមបញ្ចូលមូលហេតុនៃការបោះបង់ជើងដំណើរ:", "Schedule cancelled");
    if (!reason) return;
    try {
      await cancelTrip(trip.trip_id, reason);
      toast.success(`បានបោះបង់ជើងដំណើរ #TRP-${trip.trip_id}`);
      await loadData();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    }
  }

  async function openSeats(trip: ApiTrip) {
    setSeatsTrip(trip);
    setSeats([]);
    setSeatsLoading(true);
    try {
      const data = await getTripSeats(trip.trip_id);
      setSeats(data);
    } catch (err) {
      setError(getApiErrorMessage(err));
    } finally {
      setSeatsLoading(false);
    }
  }

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="TRIPS & SCHEDULES"
        badgeIcon={CalendarClock}
        title="កាលវិភាគជើងដំណើរ"
        description="រៀបចំកាលវិភាគចេញដំណើរ កំណត់តម្លៃសំបុត្រ ចាត់តាំងអ្នកបើកបរ និងពិនិត្យកៅអីទំនេរ។"
        actions={
          <>
            <button
              type="button"
              onClick={openCreate}
              className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
            >
              <Plus className="h-4 w-4" /> បង្កើតជើងដំណើរ
            </button>
            <button
              type="button"
              onClick={loadData}
              disabled={loading}
              className="inline-flex items-center gap-2 rounded-xl border border-white/20 bg-white/10 px-4 py-3 text-sm font-semibold text-white transition hover:bg-white/20 disabled:opacity-50"
            >
              <RefreshCw className={`h-4 w-4 ${loading ? "animate-spin" : ""}`} /> ផ្ទុកឡើងវិញ
            </button>
          </>
        }
        metrics={[
          { label: "ជើងដំណើរសរុប", value: total, sublabel: "ក្នុងប្រព័ន្ធ", icon: CalendarClock, tone: "blue" },
          {
            label: "កំពុងដំណើរការ",
            value: trips.filter((t) => t.status === "ongoing" || t.status === "boarding").length,
            sublabel: "ទំព័រនេះ",
            icon: CheckCircle,
            tone: "emerald",
          },
        ]}
      />

      {error && (
        <div className="flex items-center gap-2 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle className="h-4 w-4 shrink-0" />
          <span>{error}</span>
        </div>
      )}

      {/* Stats */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {[
          { label: "ជើងដំណើរសរុប", value: total, note: "ក្នុងប្រព័ន្ធ", icon: CalendarClock, cls: "bg-blue-50 text-blue-600" },
          { label: "បានកំណត់ពេល", value: trips.filter((t) => t.status === "scheduled").length, note: "ទំព័រនេះ", icon: Clock, cls: "bg-amber-50 text-amber-600" },
          { label: "កំពុងដំណើរការ", value: trips.filter((t) => t.status === "ongoing" || t.status === "boarding").length, note: "ទំព័រនេះ", icon: CheckCircle, cls: "bg-emerald-50 text-emerald-600" },
          { label: "បានបញ្ចប់", value: trips.filter((t) => t.status === "completed").length, note: "ទំព័រនេះ", icon: CheckCircle, cls: "bg-slate-100 text-ink" },
        ].map((c) => (
          <div key={c.label} className="rounded-xl border border-line bg-white p-4 shadow-sm">
            <div className="flex items-start justify-between gap-2">
              <p className="text-xs text-muted">{c.label}</p>
              <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${c.cls}`}>
                <c.icon className="h-4 w-4" />
              </span>
            </div>
            <p className="mt-3 text-2xl font-bold">{c.value}</p>
            <p className="mt-1 text-xs text-muted">{c.note}</p>
          </div>
        ))}
      </div>

      <section className="rounded-xl border border-line bg-white shadow-sm">
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-line p-4">
          <div className="flex flex-wrap gap-1">
            {TABS.map((t) => (
              <button
                key={t.value}
                type="button"
                onClick={() => {
                  setStatusFilter(t.value);
                  setPage(1);
                }}
                className={cn(
                  "rounded-lg px-3 py-2 text-sm transition-colors",
                  statusFilter === t.value ? "bg-ink font-semibold text-white" : "bg-surface text-muted hover:bg-line"
                )}
              >
                {t.label}
              </button>
            ))}
          </div>
          <div className="flex items-center gap-2">
            <input
              type="date"
              value={dateFilter}
              onChange={(e) => {
                setDateFilter(e.target.value);
                setPage(1);
              }}
              className="rounded-lg border border-line px-3 py-1.5 text-sm"
            />
            {dateFilter && (
              <button
                type="button"
                onClick={() => {
                  setDateFilter("");
                  setPage(1);
                }}
                className="text-xs text-accent hover:underline"
              >
                សម្អាត
              </button>
            )}
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[850px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">លេខជើង</th>
                <th className="px-4 py-3 font-semibold">ទិសដៅ</th>
                <th className="px-4 py-3 font-semibold">យានជំនិះ / អ្នកបើកបរ</th>
                <th className="px-4 py-3 font-semibold">ពេលចេញដំណើរ</th>
                <th className="px-4 py-3 font-semibold">តម្លៃសំបុត្រ</th>
                <th className="px-4 py-3 font-semibold">ស្ថានភាព</th>
                <th className="px-4 py-3 font-semibold">សកម្មភាព</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan={7} className="px-4 py-12 text-center text-muted">
                    <span className="inline-flex items-center gap-2">
                      <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងទាញយកទិន្នន័យ...
                    </span>
                  </td>
                </tr>
              ) : trips.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-4 py-10 text-center text-muted">
                    មិនទាន់មានជើងដំណើរទេ
                  </td>
                </tr>
              ) : (
                trips.map((t) => {
                  const route = routeMap[t.route_id];
                  const vehicle = vehicleMap[t.vehicle_id];
                  const driver = driverMap[t.driver_id];
                  const { date, time } = formatDateTime(t.departure_datetime);
                  return (
                    <tr key={t.trip_id} className="border-b border-line last:border-0 hover:bg-surface/50">
                      <td className="px-4 py-3 font-mono text-xs font-semibold">#TRP-{t.trip_id}</td>
                      <td className="px-4 py-3 font-semibold">
                        {route ? formatRouteLabel(route, locMap) : `Route #${t.route_id}`}
                      </td>
                      <td className="px-4 py-3">
                        <p className="font-medium">{vehicle ? `${vehicle.license_plate} (${vehicle.vehicle_class.toUpperCase()})` : `Vehicle #${t.vehicle_id}`}</p>
                        <p className="text-xs text-muted">{driver ? `${driver.first_name} ${driver.last_name}` : `Driver #${t.driver_id}`}</p>
                      </td>
                      <td className="px-4 py-3">
                        <p>{date}</p>
                        <p className="text-xs text-muted">{time}</p>
                      </td>
                      <td className="px-4 py-3">
                        <p className="font-bold text-accent">${t.final_price}</p>
                        {(t.discount_percent ?? 0) > 0 && (
                          <p className="text-xs text-emerald-600">បញ្ចុះ {t.discount_percent}%</p>
                        )}
                      </td>
                      <td className="px-4 py-3">
                        <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold", STATUS_CLASS[t.status] || "bg-slate-100 text-muted")}>
                          <span className="h-1.5 w-1.5 rounded-full bg-current" />
                          {STATUS_LABEL[t.status] || t.status}
                        </span>
                      </td>
                      <td className="px-4 py-3">
                        <div className="flex items-center gap-1">
                          <button
                            type="button"
                            onClick={() => openSeats(t)}
                            title="មើលកៅអី"
                            className="inline-flex items-center gap-1 rounded-md border border-line px-2 py-1 text-xs hover:bg-surface"
                          >
                            <Armchair className="h-3.5 w-3.5" /> កៅអី
                          </button>
                          {t.status !== "cancelled" && t.status !== "completed" && (
                            <>
                              <button
                                type="button"
                                onClick={() => openEdit(t)}
                                title="កែប្រែ"
                                className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink"
                              >
                                <Pencil className="h-4 w-4" />
                              </button>
                              <button
                                type="button"
                                onClick={() => handleCancelTrip(t)}
                                title="បោះបង់"
                                className="rounded-md p-1.5 text-muted hover:bg-red-50 hover:text-red-600"
                              >
                                <XCircle className="h-4 w-4" />
                              </button>
                            </>
                          )}
                        </div>
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>

        <div className="flex items-center justify-between p-4 text-xs text-muted">
          <span>
            ទំព័រ {page} នៃ {totalPages} · សរុប {total} ជើង
          </span>
          <div className="flex items-center gap-1">
            <button
              type="button"
              disabled={page <= 1}
              onClick={() => setPage((p) => Math.max(1, p - 1))}
              className="rounded-md border border-line p-1.5 disabled:opacity-40"
            >
              <ChevronLeft className="h-4 w-4" />
            </button>
            <button
              type="button"
              disabled={page >= totalPages}
              onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
              className="rounded-md border border-line p-1.5 disabled:opacity-40"
            >
              <ChevronRight className="h-4 w-4" />
            </button>
          </div>
        </div>
      </section>

      {/* Create / Edit Modal */}
      {showModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">{editingTrip ? "កែប្រែជើងដំណើរ" : "បង្កើតជើងដំណើរថ្មី"}</h2>
              <button type="button" onClick={() => setShowModal(false)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>
            {formError && (
              <div className="mb-3 flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-xs text-red-700">
                <AlertCircle className="h-4 w-4 shrink-0" />
                <span>{formError}</span>
              </div>
            )}
            <form onSubmit={handleSubmit} className="space-y-3">
              {!editingTrip && (
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">ផ្លូវធ្វើដំណើរ</label>
                  <select required value={routeId} onChange={(e) => setRouteId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                    {routes.map((r) => (
                      <option key={r.route_id} value={r.route_id}>
                        {formatRouteLabel(r, locMap)}
                      </option>
                    ))}
                  </select>
                </div>
              )}
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">យានជំនិះ</label>
                <select required value={vehicleId} onChange={(e) => setVehicleId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                  {vehicles.map((v) => (
                    <option key={v.vehicle_id} value={v.vehicle_id}>
                      {v.license_plate} ({v.vehicle_class.toUpperCase()} · {v.seat_capacity} កៅអី)
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">អ្នកបើកបរ</label>
                <select required value={driverId} onChange={(e) => setDriverId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                  {drivers.map((d) => (
                    <option key={d.staff_id} value={d.staff_id}>
                      {d.first_name} {d.last_name} ({d.phone_number})
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">កាលបរិច្ឆេទ និងពេលចេញដំណើរ</label>
                <input
                  type="datetime-local"
                  required
                  value={departureDt}
                  onChange={(e) => setDepartureDt(e.target.value)}
                  className="w-full rounded-lg border border-line px-3 py-2 text-sm"
                />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">តម្លៃសំបុត្រ ($)</label>
                  <input type="number" step="0.01" min={0} required value={ticketPrice} onChange={(e) => setTicketPrice(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">បញ្ចុះតម្លៃ (%)</label>
                  <input type="number" min={0} max={100} value={discountPercent} onChange={(e) => setDiscountPercent(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
              </div>
              <div className="flex justify-end gap-2 pt-2">
                <button type="button" onClick={() => setShowModal(false)} className="rounded-lg border border-line px-4 py-2 text-sm font-medium">បោះបង់</button>
                <button type="submit" disabled={submitting} className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white disabled:opacity-60">
                  {submitting && <Loader2 className="h-4 w-4 animate-spin" />}
                  រក្សាទុក
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Seats Viewer Modal */}
      {seatsTrip && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <div>
                <h2 className="text-lg font-bold text-ink">ស្ថានភាពកៅអី · #TRP-{seatsTrip.trip_id}</h2>
                <p className="text-xs text-muted">បង្ហាញកៅអីទំនេរ កក់រួច ឬកំពុងរក្សាទុក</p>
              </div>
              <button type="button" onClick={() => setSeatsTrip(null)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>
            {seatsLoading ? (
              <div className="flex items-center justify-center py-12 text-sm text-muted gap-2">
                <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងទាញយកប្លង់កៅអី...
              </div>
            ) : seats.length === 0 ? (
              <p className="py-10 text-center text-sm text-muted">មិនទាន់មានកៅអីសម្រាប់ជើងដំណើរនេះទេ</p>
            ) : (
              <>
                <div className="mb-4 flex gap-4 text-xs">
                  <span className="flex items-center gap-1.5"><span className="h-3 w-3 rounded bg-emerald-100 border border-emerald-400" /> ទំនេរ (Available)</span>
                  <span className="flex items-center gap-1.5"><span className="h-3 w-3 rounded bg-amber-100 border border-amber-400" /> រក្សាទុក (Held)</span>
                  <span className="flex items-center gap-1.5"><span className="h-3 w-3 rounded bg-slate-200 border border-slate-400" /> បានកក់ (Booked)</span>
                </div>
                <div className="grid grid-cols-4 gap-2 max-h-80 overflow-y-auto p-1">
                  {seats.map((s) => (
                    <div
                      key={s.trip_seat_id}
                      className={cn(
                        "rounded-lg border px-3 py-2 text-center text-xs font-semibold",
                        s.status === "available"
                          ? "border-emerald-300 bg-emerald-50 text-emerald-800"
                          : s.status === "held"
                            ? "border-amber-300 bg-amber-50 text-amber-800"
                            : "border-slate-300 bg-slate-100 text-muted"
                      )}
                    >
                      {s.seat_number}
                    </div>
                  ))}
                </div>
              </>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
