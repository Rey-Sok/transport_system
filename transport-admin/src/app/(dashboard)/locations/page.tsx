"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { MapPin, Plus, RefreshCw, Search, Pencil, Trash2, AlertCircle, Loader2, X } from "lucide-react";
import PageHero from "@/components/ui/PageHero";
import DashboardPanel from "@/components/ui/DashboardPanel";
import { createLocation, deleteLocation, getLocations, updateLocation } from "@/services/locations";
import { getApiErrorMessage } from "@/services/api";
import { useToast } from "@/components/ui/ToastProvider";
import type { ApiLocation } from "@/types/api";

export default function LocationsPage() {
  const { toast } = useToast();
  const [locations, setLocations] = useState<ApiLocation[]>([]);
  const [query, setQuery] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const [showModal, setShowModal] = useState(false);
  const [editing, setEditing] = useState<ApiLocation | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState("");

  const [name, setName] = useState("");
  const [nameKm, setNameKm] = useState("");
  const [address, setAddress] = useState("");
  const [latitude, setLatitude] = useState("");
  const [longitude, setLongitude] = useState("");

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const data = await getLocations();
      setLocations(data);
    } catch (err) {
      setError(getApiErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return locations;
    return locations.filter(
      (l) =>
        l.name.toLowerCase().includes(q) ||
        (l.name_km ?? "").includes(q) ||
        (l.address ?? "").toLowerCase().includes(q)
    );
  }, [locations, query]);

  function openCreate() {
    setEditing(null);
    setFormError("");
    setName("");
    setNameKm("");
    setAddress("");
    setLatitude("");
    setLongitude("");
    setShowModal(true);
  }

  function openEdit(loc: ApiLocation) {
    setEditing(loc);
    setFormError("");
    setName(loc.name);
    setNameKm(loc.name_km ?? "");
    setAddress(loc.address ?? "");
    setLatitude(loc.latitude != null ? String(loc.latitude) : "");
    setLongitude(loc.longitude != null ? String(loc.longitude) : "");
    setShowModal(true);
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setSubmitting(true);
    setFormError("");
    try {
      const payload = {
        name: name.trim(),
        name_km: nameKm.trim() || undefined,
        address: address.trim() || undefined,
        latitude: latitude ? Number(latitude) : undefined,
        longitude: longitude ? Number(longitude) : undefined,
      };
      if (editing) {
        await updateLocation(editing.location_id, payload);
        toast.success("កែប្រែទីតាំងដោយជោគជ័យ");
      } else {
        await createLocation(payload);
        toast.success("បន្ថែមទីតាំងថ្មីដោយជោគជ័យ");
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

  async function handleDelete(loc: ApiLocation) {
    if (!window.confirm(`លុបទីតាំង "${loc.name_km || loc.name}"?`)) return;
    try {
      await deleteLocation(loc.location_id);
      toast.success("បានលុបទីតាំងដោយជោគជ័យ");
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
        badge="LOCATIONS & PROVINCES"
        badgeIcon={MapPin}
        title="គ្រប់គ្រងទីតាំង និងខេត្ត-ក្រុង"
        description="បន្ថែម កែប្រែ និងកំណត់កូអរដោនេទីតាំងសម្រាប់ការបង្កើតផ្លូវធ្វើដំណើរ និងស្ថានីយ៍។"
        actions={
          <>
            <button
              type="button"
              onClick={openCreate}
              className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
            >
              <Plus className="h-4 w-4" /> បន្ថែមទីតាំង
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
            label: "ទីតាំងសរុប",
            value: locations.length,
            sublabel: "ក្នុងប្រព័ន្ធ",
            icon: MapPin,
            tone: "blue",
          },
          {
            label: "លទ្ធផលស្វែងរក",
            value: filtered.length,
            sublabel: "កំពុងបង្ហាញ",
            icon: Search,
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
        title="បញ្ជីទីតាំង"
        description="ទិន្នន័យខេត្ត-ក្រុង និងកូអរដោនេ"
        icon={MapPin}
      >
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-line p-4">
          <div className="relative min-w-56 flex-1 max-w-sm">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="ស្វែងរកទីតាំង..."
              className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
            />
          </div>
          <p className="text-xs text-muted">
            សរុប <span className="font-semibold text-ink">{filtered.length}</span> ទីតាំង
          </p>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[700px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">លេខកូដ</th>
                <th className="px-4 py-3 font-semibold">ឈ្មោះ (ខ្មែរ / អង់គ្លេស)</th>
                <th className="px-4 py-3 font-semibold">អាសយដ្ឋាន</th>
                <th className="px-4 py-3 font-semibold">កូអរដោនេ (Lat, Lng)</th>
                <th className="px-4 py-3 font-semibold">សកម្មភាព</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan={5} className="px-4 py-12 text-center text-muted">
                    <span className="inline-flex items-center gap-2">
                      <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងទាញយកទិន្នន័យ...
                    </span>
                  </td>
                </tr>
              ) : filtered.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-4 py-10 text-center text-muted">
                    មិនទាន់មានទីតាំងទេ
                  </td>
                </tr>
              ) : (
                filtered.map((loc) => (
                  <tr key={loc.location_id} className="border-b border-line last:border-0 hover:bg-surface/50">
                    <td className="px-4 py-3 font-mono text-xs font-semibold text-muted">LOC-{loc.location_id}</td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2">
                        <MapPin className="h-4 w-4 text-accent shrink-0" />
                        <div>
                          <p className="font-semibold text-ink">{loc.name_km || loc.name}</p>
                          <p className="text-xs text-muted">{loc.name}</p>
                        </div>
                      </div>
                    </td>
                    <td className="px-4 py-3 text-muted">{loc.address || "—"}</td>
                    <td className="px-4 py-3 font-mono text-xs text-muted">
                      {loc.latitude != null && loc.longitude != null ? `${loc.latitude}, ${loc.longitude}` : "—"}
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-1">
                        <button type="button" onClick={() => openEdit(loc)} className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink" title="កែប្រែ">
                          <Pencil className="h-4 w-4" />
                        </button>
                        <button type="button" onClick={() => handleDelete(loc)} className="rounded-md p-1.5 text-muted hover:bg-red-50 hover:text-red-600" title="លុប">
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
              <h2 className="text-lg font-bold text-ink">{editing ? "កែប្រែទីតាំង" : "បន្ថែមទីតាំងថ្មី"}</h2>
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
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">ឈ្មោះ (English)</label>
                  <input required value={name} onChange={(e) => setName(e.target.value)} placeholder="Phnom Penh" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">ឈ្មោះ (ខ្មែរ)</label>
                  <input value={nameKm} onChange={(e) => setNameKm(e.target.value)} placeholder="ភ្នំពេញ" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">អាសយដ្ឋាន</label>
                <input value={address} onChange={(e) => setAddress(e.target.value)} placeholder="Orussey Market, Phnom Penh" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">Latitude</label>
                  <input type="number" step="any" value={latitude} onChange={(e) => setLatitude(e.target.value)} placeholder="11.56211" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">Longitude</label>
                  <input type="number" step="any" value={longitude} onChange={(e) => setLongitude(e.target.value)} placeholder="104.91814" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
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
    </div>
  );
}
