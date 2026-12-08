"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import {
  Search,
  Plus,
  MapPin,
  Clock,
  TrendingUp,
  AlertCircle,
  Loader2,
  X,
  RefreshCw,
  Pencil,
  Trash2,
  ListOrdered,
} from "lucide-react";
import { cn } from "@/lib/utils";
import PageHero from "@/components/ui/PageHero";
import { createRoute, getRoutes, getRouteStations, updateRoute, updateRouteStatus } from "@/services/routes";
import { createStation, deleteStation, updateStation } from "@/services/stations";
import { getLocations } from "@/services/locations";
import { getApiErrorMessage } from "@/services/api";
import { buildLocationMap, formatLocationName, formatRouteLabel } from "@/lib/format";
import { useToast } from "@/components/ui/ToastProvider";
import type { ApiLocation, ApiRoute, ApiStation } from "@/types/api";

const STATUS_LABEL: Record<string, string> = {
  active: "សកម្ម",
  inactive: "អសកម្ម",
  seasonal: "រដូវកាល",
};

const STATUS_CLASS: Record<string, string> = {
  active: "bg-emerald-50 text-emerald-700",
  inactive: "bg-red-50 text-red-600",
  seasonal: "bg-amber-50 text-amber-700",
};

export default function RoutesPage() {
  const { toast } = useToast();
  const [routes, setRoutes] = useState<ApiRoute[]>([]);
  const [locations, setLocations] = useState<ApiLocation[]>([]);
  const [query, setQuery] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const [showModal, setShowModal] = useState(false);
  const [editingRoute, setEditingRoute] = useState<ApiRoute | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState("");

  const [originId, setOriginId] = useState("");
  const [destinationId, setDestinationId] = useState("");
  const [distanceKm, setDistanceKm] = useState("");
  const [durationMins, setDurationMins] = useState("");

  // Route Stations modal (using /routes/{id}/stations + /stations)
  const [stationsRoute, setStationsRoute] = useState<ApiRoute | null>(null);
  const [stations, setStations] = useState<ApiStation[]>([]);
  const [stationsLoading, setStationsLoading] = useState(false);
  const [stopLocationId, setStopLocationId] = useState("");
  const [stopName, setStopName] = useState("");
  const [stopOrder, setStopOrder] = useState("1");
  const [stopAddress, setStopAddress] = useState("");
  const [stopOffset, setStopOffset] = useState("0");

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const [routesRes, locs] = await Promise.all([getRoutes({ page: 1, per_page: 100 }), getLocations()]);
      setRoutes(routesRes.data);
      setLocations(locs);
    } catch (err) {
      setError(getApiErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const locMap = useMemo(() => buildLocationMap(locations), [locations]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return routes;
    return routes.filter((r) => {
      const label = formatRouteLabel(r, locMap).toLowerCase();
      return label.includes(q) || String(r.route_id).includes(q);
    });
  }, [routes, locMap, query]);

  function openCreate() {
    setEditingRoute(null);
    setFormError("");
    setOriginId("");
    setDestinationId("");
    setDistanceKm("");
    setDurationMins("");
    setShowModal(true);
  }

  function openEdit(r: ApiRoute) {
    setEditingRoute(r);
    setFormError("");
    setOriginId(String(r.origin_id));
    setDestinationId(String(r.destination_id));
    setDistanceKm(String(r.distance_km));
    setDurationMins(String(r.estimated_duration_minutes));
    setShowModal(true);
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setSubmitting(true);
    setFormError("");
    try {
      const payload = {
        origin_id: Number(originId),
        destination_id: Number(destinationId),
        distance_km: Number(distanceKm),
        estimated_duration_minutes: Number(durationMins),
      };
      if (editingRoute) {
        await updateRoute(editingRoute.route_id, payload);
        toast.success("កែប្រែផ្លូវដោយជោគជ័យ");
      } else {
        await createRoute(payload);
        toast.success("បន្ថែមផ្លូវថ្មីដោយជោគជ័យ");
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

  async function handleToggleStatus(r: ApiRoute) {
    const nextStatus = r.status === "active" ? "inactive" : "active";
    try {
      await updateRouteStatus(r.route_id, nextStatus);
      toast.success(nextStatus === "active" ? "បានបើកដំណើរការផ្លូវ" : "បានផ្អាកដំណើរការផ្លូវ");
      await loadData();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    }
  }

  async function openStations(r: ApiRoute) {
    setStationsRoute(r);
    setStationsLoading(true);
    setFormError("");
    setStopLocationId(String(r.origin_id));
    try {
      const data = await getRouteStations(r.route_id);
      setStations(data);
      setStopOrder(String(data.length + 1));
    } catch (err) {
      setFormError(getApiErrorMessage(err));
    } finally {
      setStationsLoading(false);
    }
  }

  async function handleAddStation(e: React.FormEvent) {
    e.preventDefault();
    if (!stationsRoute) return;
    setSubmitting(true);
    setFormError("");
    try {
      await createStation({
        location_id: Number(stopLocationId || stationsRoute.origin_id),
        route_id: stationsRoute.route_id,
        stop_name: stopName.trim(),
        stop_order: Number(stopOrder),
        address: stopAddress.trim() || undefined,
        arrival_offset_minutes: Number(stopOffset || 0),
      });
      setStopName("");
      setStopAddress("");
      toast.success("បានបន្ថែមស្ថានីយ៍ទៅលើផ្លូវ");
      const data = await getRouteStations(stationsRoute.route_id);
      setStations(data);
      setStopOrder(String(data.length + 1));
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setFormError(msg);
      toast.error(msg);
    } finally {
      setSubmitting(false);
    }
  }

  async function handleDetachStation(s: ApiStation) {
    if (!stationsRoute) return;
    try {
      await updateStation(s.station_id, {
        location_id: s.location_id,
        stop_name: s.stop_name,
        clear_route: true,
      });
      toast.success("បានដកស្ថានីយ៍ចេញពីផ្លូវ");
      setStations(await getRouteStations(stationsRoute.route_id));
    } catch {
      try {
        await deleteStation(s.station_id);
        toast.success("បានលុបស្ថានីយ៍");
        setStations(await getRouteStations(stationsRoute.route_id));
      } catch (err) {
        const msg = getApiErrorMessage(err);
        setFormError(msg);
        toast.error(msg);
      }
    }
  }

  const activeCount = routes.filter((r) => r.status === "active").length;
  const avgDuration =
    routes.length > 0
      ? Math.round(routes.reduce((s, r) => s + r.estimated_duration_minutes, 0) / routes.length)
      : 0;

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="ROUTES & STATIONS"
        badgeIcon={MapPin}
        title="ការគ្រប់គ្រងផ្លូវធ្វើដំណើរ"
        description="គ្រប់គ្រងផ្លូវដឹកជញ្ជូន ចម្ងាយ រយៈពេលប៉ាន់ស្មាន និងស្ថានីយ៍ឈប់តាមផ្លូវ។"
        actions={
          <>
            <button
              type="button"
              onClick={openCreate}
              className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
            >
              <Plus className="h-4 w-4" /> បន្ថែមផ្លូវថ្មី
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
          { label: "ផ្លូវសរុប", value: routes.length, sublabel: "ក្នុងប្រព័ន្ធ", icon: MapPin, tone: "blue" },
          { label: "ផ្លូវសកម្ម", value: activeCount, sublabel: "កំពុងដំណើរការ", icon: TrendingUp, tone: "emerald" },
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
          { label: "ផ្លូវសរុប", value: routes.length, note: "ផ្លូវទាំងអស់", icon: MapPin, cls: "bg-blue-50 text-blue-600" },
          { label: "ផ្លូវសកម្ម", value: activeCount, note: "កំពុងដំណើរការ", icon: TrendingUp, cls: "bg-emerald-50 text-emerald-600" },
          { label: "ទីតាំងសរុប", value: locations.length, note: "ស្ថានីយ៍/ខេត្ត", icon: MapPin, cls: "bg-orange-50 text-accent" },
          { label: "រយៈពេលមធ្យម", value: `${avgDuration} នាទី`, note: "ពេលធ្វើដំណើរមធ្យម", icon: Clock, cls: "bg-purple-50 text-purple-600" },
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

      {/* Table */}
      <section className="rounded-xl border border-line bg-white shadow-sm">
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-line p-4">
          <div className="relative min-w-56 flex-1 max-w-sm">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="ស្វែងរកផ្លូវ..."
              className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
            />
          </div>
          <p className="text-xs text-muted">
            សរុប <span className="font-semibold text-ink">{filtered.length}</span> ផ្លូវ
          </p>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[780px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">លេខកូដ</th>
                <th className="px-4 py-3 font-semibold">ទិសដៅ</th>
                <th className="px-4 py-3 font-semibold">ចម្ងាយ</th>
                <th className="px-4 py-3 font-semibold">រយៈពេលប៉ាន់ស្មាន</th>
                <th className="px-4 py-3 font-semibold">ស្ថានភាព</th>
                <th className="px-4 py-3 font-semibold">សកម្មភាព</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan={6} className="px-4 py-12 text-center text-muted">
                    <span className="inline-flex items-center gap-2">
                      <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងទាញយកទិន្នន័យ...
                    </span>
                  </td>
                </tr>
              ) : filtered.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-4 py-10 text-center text-muted">
                    មិនទាន់មានទិន្នន័យផ្លូវទេ
                  </td>
                </tr>
              ) : (
                filtered.map((r) => (
                  <tr key={r.route_id} className="border-b border-line last:border-0 hover:bg-surface/50 transition-colors">
                    <td className="px-4 py-3 font-mono text-xs font-semibold text-muted">RT-{r.route_id}</td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-1.5">
                        <MapPin className="h-3.5 w-3.5 text-accent shrink-0" />
                        <span className="font-semibold">{formatRouteLabel(r, locMap)}</span>
                      </div>
                    </td>
                    <td className="px-4 py-3 font-medium">{r.distance_km} គីឡូម៉ែត្រ</td>
                    <td className="px-4 py-3 text-muted">
                      {Math.floor(r.estimated_duration_minutes / 60)} ម៉ោង {r.estimated_duration_minutes % 60} នាទី
                    </td>
                    <td className="px-4 py-3">
                      <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold", STATUS_CLASS[r.status] || "bg-slate-100 text-muted")}>
                        <span className="h-1.5 w-1.5 rounded-full bg-current" />
                        {STATUS_LABEL[r.status] || r.status}
                      </span>
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-1.5">
                        <button
                          type="button"
                          onClick={() => openStations(r)}
                          className="inline-flex items-center gap-1 rounded-md border border-line px-2.5 py-1 text-xs font-medium hover:bg-surface"
                        >
                          <ListOrdered className="h-3.5 w-3.5" /> ស្ថានីយ៍
                        </button>
                        <button
                          type="button"
                          onClick={() => openEdit(r)}
                          className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink"
                          title="កែប្រែ"
                        >
                          <Pencil className="h-4 w-4" />
                        </button>
                        <button
                          type="button"
                          onClick={() => handleToggleStatus(r)}
                          className="rounded-md border border-line px-2.5 py-1 text-xs font-medium hover:bg-surface transition-colors"
                        >
                          {r.status === "active" ? "ផ្អាក" : "បើក"}
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </section>

      {/* Create / Edit Route Modal */}
      {showModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">{editingRoute ? "កែប្រែផ្លូវ" : "បន្ថែមផ្លូវថ្មី"}</h2>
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
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">ទីតាំងចេញដំណើរ</label>
                <select required value={originId} onChange={(e) => setOriginId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                  <option value="">ជ្រើសរើសទីតាំង</option>
                  {locations.map((loc) => (
                    <option key={loc.location_id} value={loc.location_id}>
                      {formatLocationName(loc)} ({loc.name})
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">ទីតាំងគោលដៅ</label>
                <select required value={destinationId} onChange={(e) => setDestinationId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                  <option value="">ជ្រើសរើសទីតាំង</option>
                  {locations.map((loc) => (
                    <option key={loc.location_id} value={loc.location_id}>
                      {formatLocationName(loc)} ({loc.name})
                    </option>
                  ))}
                </select>
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">ចម្ងាយ (km)</label>
                  <input type="number" required min={1} value={distanceKm} onChange={(e) => setDistanceKm(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">រយៈពេល (នាទី)</label>
                  <input type="number" required min={1} value={durationMins} onChange={(e) => setDurationMins(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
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

      {/* Route Stations Modal */}
      {stationsRoute && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <div>
                <h2 className="text-lg font-bold text-ink">ស្ថានីយ៍តាមផ្លូវ · {formatRouteLabel(stationsRoute, locMap)}</h2>
                <p className="text-xs text-muted">គ្រប់គ្រងស្ថានីយ៍ឈប់តាមផ្លូវ (/routes/{stationsRoute.route_id}/stations)</p>
              </div>
              <button type="button" onClick={() => setStationsRoute(null)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>
            {formError && (
              <div className="mb-3 flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-xs text-red-700">
                <AlertCircle className="h-4 w-4 shrink-0" />
                <span>{formError}</span>
              </div>
            )}

            <div className="mb-4 max-h-56 overflow-y-auto divide-y divide-line rounded-lg border border-line">
              {stationsLoading ? (
                <div className="flex items-center justify-center py-8 text-xs text-muted gap-2">
                  <Loader2 className="h-4 w-4 animate-spin" /> កំពុងទាញយកស្ថានីយ៍...
                </div>
              ) : stations.length === 0 ? (
                <p className="py-6 text-center text-xs text-muted">មិនទាន់មានស្ថានីយ៍តាមផ្លូវនេះទេ</p>
              ) : (
                stations.map((s) => (
                  <div key={s.station_id} className="flex items-center justify-between px-3 py-2.5 text-sm">
                    <div>
                      <p className="font-semibold">
                        #{s.stop_order ?? "—"} · {s.stop_name}
                      </p>
                      <p className="text-xs text-muted">
                        {formatLocationName(locMap[s.location_id])} · {s.address || "—"} · +{s.arrival_offset_minutes ?? 0} នាទី
                      </p>
                    </div>
                    <button
                      type="button"
                      onClick={() => handleDetachStation(s)}
                      className="rounded p-1 text-muted hover:bg-red-50 hover:text-red-600"
                      title="ដកស្ថានីយ៍ចេញ"
                    >
                      <Trash2 className="h-4 w-4" />
                    </button>
                  </div>
                ))
              )}
            </div>

            <form onSubmit={handleAddStation} className="space-y-3 border-t border-line pt-4">
              <p className="text-xs font-bold text-ink">បន្ថែមស្ថានីយ៍ថ្មីលើផ្លូវនេះ</p>
              <select
                required
                value={stopLocationId}
                onChange={(e) => setStopLocationId(e.target.value)}
                className="w-full rounded-lg border border-line px-3 py-2 text-sm"
              >
                {locations.map((loc) => (
                  <option key={loc.location_id} value={loc.location_id}>
                    {formatLocationName(loc)} ({loc.name})
                  </option>
                ))}
              </select>
              <div className="grid grid-cols-3 gap-2">
                <input
                  required
                  value={stopName}
                  onChange={(e) => setStopName(e.target.value)}
                  placeholder="ឈ្មោះស្ថានីយ៍"
                  className="col-span-2 rounded-lg border border-line px-3 py-2 text-sm"
                />
                <input
                  type="number"
                  required
                  min={1}
                  value={stopOrder}
                  onChange={(e) => setStopOrder(e.target.value)}
                  placeholder="លំដាប់"
                  className="rounded-lg border border-line px-3 py-2 text-sm"
                />
              </div>
              <div className="grid grid-cols-3 gap-2">
                <input
                  value={stopAddress}
                  onChange={(e) => setStopAddress(e.target.value)}
                  placeholder="អាសយដ្ឋាន"
                  className="col-span-2 rounded-lg border border-line px-3 py-2 text-sm"
                />
                <input
                  type="number"
                  min={0}
                  value={stopOffset}
                  onChange={(e) => setStopOffset(e.target.value)}
                  placeholder="នាទី (+)"
                  className="rounded-lg border border-line px-3 py-2 text-sm"
                />
              </div>
              <div className="flex justify-end">
                <button type="submit" disabled={submitting} className="inline-flex items-center gap-1.5 rounded-lg bg-accent px-4 py-2 text-xs font-semibold text-white disabled:opacity-60">
                  {submitting && <Loader2 className="h-3.5 w-3.5 animate-spin" />}
                  បន្ថែមស្ថានីយ៍
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
