"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { Building2, Plus, RefreshCw, Search, Pencil, Trash2, AlertCircle, Loader2, X } from "lucide-react";
import PageHero from "@/components/ui/PageHero";
import DashboardPanel from "@/components/ui/DashboardPanel";
import { createStation, deleteStation, getStations, updateStation } from "@/services/stations";
import { getLocations } from "@/services/locations";
import { getRoutes } from "@/services/routes";
import { getApiErrorMessage } from "@/services/api";
import { buildLocationMap, formatLocationName, formatRouteLabel } from "@/lib/format";
import { useToast } from "@/components/ui/ToastProvider";
import type { ApiLocation, ApiRoute, ApiStation } from "@/types/api";

export default function StationsPage() {
  const { toast } = useToast();
  const [stations, setStations] = useState<ApiStation[]>([]);
  const [locations, setLocations] = useState<ApiLocation[]>([]);
  const [routes, setRoutes] = useState<ApiRoute[]>([]);
  const [locationFilter, setLocationFilter] = useState("");
  const [routeFilter, setRouteFilter] = useState("");
  const [query, setQuery] = useState("");

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const [showModal, setShowModal] = useState(false);
  const [editing, setEditing] = useState<ApiStation | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState("");

  const [locationId, setLocationId] = useState("");
  const [stopName, setStopName] = useState("");
  const [routeId, setRouteId] = useState("");
  const [stopOrder, setStopOrder] = useState("");
  const [offsetMins, setOffsetMins] = useState("0");
  const [address, setAddress] = useState("");

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");
    const [stRes, locRes, rtRes] = await Promise.allSettled([
      getStations({
        location_id: locationFilter ? Number(locationFilter) : undefined,
        route_id: routeFilter ? Number(routeFilter) : undefined,
      }),
      getLocations(),
      getRoutes({ page: 1, per_page: 100 }),
    ]);

    if (stRes.status === "fulfilled") setStations(stRes.value);
    else setError(getApiErrorMessage(stRes.reason));
    if (locRes.status === "fulfilled") setLocations(locRes.value);
    if (rtRes.status === "fulfilled") setRoutes(rtRes.value.data);
    setLoading(false);
  }, [locationFilter, routeFilter]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const locMap = useMemo(() => buildLocationMap(locations), [locations]);
  const routeMap = useMemo(() => {
    const m: Record<number, ApiRoute> = {};
    for (const r of routes) m[r.route_id] = r;
    return m;
  }, [routes]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return stations;
    return stations.filter(
      (s) =>
        s.stop_name.toLowerCase().includes(q) ||
        (s.address ?? "").toLowerCase().includes(q) ||
        formatLocationName(locMap[s.location_id]).toLowerCase().includes(q)
    );
  }, [stations, locMap, query]);

  function openCreate() {
    setEditing(null);
    setFormError("");
    setLocationId(locations[0] ? String(locations[0].location_id) : "");
    setStopName("");
    setRouteId("");
    setStopOrder("");
    setOffsetMins("0");
    setAddress("");
    setShowModal(true);
  }

  function openEdit(st: ApiStation) {
    setEditing(st);
    setFormError("");
    setLocationId(String(st.location_id));
    setStopName(st.stop_name);
    setRouteId(st.route_id ? String(st.route_id) : "");
    setStopOrder(st.stop_order != null ? String(st.stop_order) : "");
    setOffsetMins(st.arrival_offset_minutes != null ? String(st.arrival_offset_minutes) : "0");
    setAddress(st.address ?? "");
    setShowModal(true);
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setFormError("");
    if ((routeId && !stopOrder) || (!routeId && stopOrder)) {
      setFormError("សូមបញ្ចូលទាំង ផ្លូវ (Route) និង លំដាប់ (Stop order) ជាមួយគ្នា ឬទុកឱ្យទទេទាំងពីរ");
      return;
    }
    setSubmitting(true);
    try {
      const payload = {
        location_id: Number(locationId),
        stop_name: stopName.trim(),
        address: address.trim() || undefined,
        route_id: routeId ? Number(routeId) : undefined,
        stop_order: stopOrder ? Number(stopOrder) : undefined,
        arrival_offset_minutes: routeId ? Number(offsetMins || 0) : undefined,
        clear_route: editing && editing.route_id && !routeId ? true : undefined,
      };
      if (editing) {
        await updateStation(editing.station_id, payload);
        toast.success("កែប្រែស្ថានីយ៍ដោយជោគជ័យ");
      } else {
        await createStation(payload);
        toast.success("បន្ថែមស្ថានីយ៍ថ្មីដោយជោគជ័យ");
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

  async function handleDelete(st: ApiStation) {
    if (!window.confirm(`លុបស្ថានីយ៍ "${st.stop_name}"?`)) return;
    try {
      await deleteStation(st.station_id);
      toast.success("បានលុបស្ថានីយ៍ដោយជោគជ័យ");
      await loadData();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    }
  }

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="STATIONS MANAGEMENT"
        badgeIcon={Building2}
        title="គ្រប់គ្រងស្ថានីយ៍ឡើង-ចុះ"
        description="គ្រប់គ្រងស្ថានីយ៍ឈប់តាមទីតាំង ភ្ជាប់ទៅផ្លូវធ្វើដំណើរ និងកំណត់លំដាប់ឈប់។"
        actions={
          <>
            <button
              type="button"
              onClick={openCreate}
              className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
            >
              <Plus className="h-4 w-4" /> បន្ថែមស្ថានីយ៍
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
          {
            label: "ស្ថានីយ៍សរុប",
            value: stations.length,
            sublabel: "ក្នុងប្រព័ន្ធ",
            icon: Building2,
            tone: "blue",
          },
          {
            label: "បានភ្ជាប់ផ្លូវ",
            value: stations.filter((s) => Boolean(s.route_id)).length,
            sublabel: "ស្ថានីយ៍សកម្ម",
            icon: Building2,
            tone: "emerald",
          },
        ]}
      />

      {error && (
        <div className="flex items-center gap-2 rounded-2xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle className="h-4 w-4 shrink-0" />
          <span>{error}</span>
        </div>
      )}

      <DashboardPanel
        title="បញ្ជីស្ថានីយ៍"
        description="ស្វែងរកតាមទីតាំង ឬផ្លូវ"
        icon={Building2}
      >
        <div className="flex flex-wrap items-center gap-3 border-b border-line p-4">
          <div className="relative min-w-56 flex-1 max-w-sm">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="ស្វែងរកឈ្មោះស្ថានីយ៍ ឬអាសយដ្ឋាន..."
              className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
            />
          </div>
          <select
            value={locationFilter}
            onChange={(e) => setLocationFilter(e.target.value)}
            className="rounded-lg border border-line bg-white px-3 py-2 text-sm"
          >
            <option value="">ទីតាំង: ទាំងអស់</option>
            {locations.map((loc) => (
              <option key={loc.location_id} value={loc.location_id}>
                {formatLocationName(loc)}
              </option>
            ))}
          </select>
          <select
            value={routeFilter}
            onChange={(e) => setRouteFilter(e.target.value)}
            className="rounded-lg border border-line bg-white px-3 py-2 text-sm"
          >
            <option value="">ផ្លូវ: ទាំងអស់</option>
            {routes.map((r) => (
              <option key={r.route_id} value={r.route_id}>
                {formatRouteLabel(r, locMap)}
              </option>
            ))}
          </select>
          <p className="ml-auto text-xs text-muted">
            សរុប <span className="font-semibold text-ink">{filtered.length}</span> ស្ថានីយ៍
          </p>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[780px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">លេខកូដ</th>
                <th className="px-4 py-3 font-semibold">ឈ្មោះស្ថានីយ៍</th>
                <th className="px-4 py-3 font-semibold">ទីតាំង</th>
                <th className="px-4 py-3 font-semibold">ផ្លូវ / លំដាប់</th>
                <th className="px-4 py-3 font-semibold">អាសយដ្ឋាន</th>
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
                    មិនទាន់មានស្ថានីយ៍ទេ
                  </td>
                </tr>
              ) : (
                filtered.map((st) => (
                  <tr key={st.station_id} className="border-b border-line last:border-0 hover:bg-surface/50">
                    <td className="px-4 py-3 font-mono text-xs font-semibold text-muted">ST-{st.station_id}</td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2">
                        <Building2 className="h-4 w-4 text-accent shrink-0" />
                        <span className="font-semibold text-ink">{st.stop_name}</span>
                      </div>
                    </td>
                    <td className="px-4 py-3 text-sm">{formatLocationName(locMap[st.location_id])}</td>
                    <td className="px-4 py-3">
                      {st.route_id ? (
                        <div>
                          <p className="font-medium text-xs">{formatRouteLabel(routeMap[st.route_id], locMap)}</p>
                          <p className="text-[11px] text-muted">
                            លំដាប់ #{st.stop_order ?? "—"} · +{st.arrival_offset_minutes ?? 0} នាទី
                          </p>
                        </div>
                      ) : (
                        <span className="text-xs text-muted">មិនទាន់ភ្ជាប់ផ្លូវ</span>
                      )}
                    </td>
                    <td className="px-4 py-3 text-xs text-muted">{st.address || "—"}</td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-1">
                        <button type="button" onClick={() => openEdit(st)} className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink" title="កែប្រែ">
                          <Pencil className="h-4 w-4" />
                        </button>
                        <button type="button" onClick={() => handleDelete(st)} className="rounded-md p-1.5 text-muted hover:bg-red-50 hover:text-red-600" title="លុប">
                          <Trash2 className="h-4 w-4" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </DashboardPanel>

      {showModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">{editing ? "កែប្រែស្ថានីយ៍" : "បន្ថែមស្ថានីយ៍ថ្មី"}</h2>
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
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">ទីតាំង (Location) *</label>
                <select required value={locationId} onChange={(e) => setLocationId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                  <option value="">ជ្រើសរើសទីតាំង</option>
                  {locations.map((loc) => (
                    <option key={loc.location_id} value={loc.location_id}>
                      {formatLocationName(loc)} ({loc.name})
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">ឈ្មោះស្ថានីយ៍ *</label>
                <input required value={stopName} onChange={(e) => setStopName(e.target.value)} placeholder="ស្ថានីយ៍អូរឫស្សី" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">អាសយដ្ឋាន</label>
                <input value={address} onChange={(e) => setAddress(e.target.value)} placeholder="Street 182, Phnom Penh" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">ផ្លូវ (ស្រេចចិត្ត)</label>
                <select value={routeId} onChange={(e) => setRouteId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                  <option value="">មិនភ្ជាប់ផ្លូវ</option>
                  {routes.map((r) => (
                    <option key={r.route_id} value={r.route_id}>
                      {formatRouteLabel(r, locMap)}
                    </option>
                  ))}
                </select>
              </div>
              {routeId && (
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="mb-1 block text-xs font-semibold text-muted">លំដាប់ (Stop order) *</label>
                    <input type="number" min={1} required value={stopOrder} onChange={(e) => setStopOrder(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                  </div>
                  <div>
                    <label className="mb-1 block text-xs font-semibold text-muted">នាទីមកដល់ (+)</label>
                    <input type="number" min={0} value={offsetMins} onChange={(e) => setOffsetMins(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                  </div>
                </div>
              )}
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
    </div>
  );
}
