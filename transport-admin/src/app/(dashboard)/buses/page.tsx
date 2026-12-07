"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import {
  Search,
  Plus,
  Bus as BusIcon,
  Wrench,
  Users,
  AlertCircle,
  Loader2,
  RefreshCw,
  X,
  Pencil,
  Armchair,
  Trash2,
  Tags,
} from "lucide-react";
import { cn } from "@/lib/utils";
import PageHero from "@/components/ui/PageHero";
import {
  createVehicle,
  createVehicleType,
  deleteVehicleSeat,
  deleteVehicleType,
  generateVehicleSeats,
  getVehicles,
  getVehicleSeats,
  getVehicleTypes,
  updateVehicle,
  updateVehicleStatus,
  updateVehicleType,
} from "@/services/vehicles";
import { getApiErrorMessage } from "@/services/api";
import { useToast } from "@/components/ui/ToastProvider";
import type { ApiVehicle, ApiVehicleSeat, ApiVehicleType, VehicleClass, VehicleStatus } from "@/types/api";

const STATUS_LABEL: Record<VehicleStatus, string> = {
  available: "សកម្ម / ទំនេរ",
  on_trip: "កំពុងធ្វើដំណើរ",
  maintenance: "កំពុងជួសជុល",
  retired: "ឈប់ប្រើប្រាស់",
};

const STATUS_CLASS: Record<VehicleStatus, string> = {
  available: "bg-emerald-50 text-emerald-700",
  on_trip: "bg-blue-50 text-blue-700",
  maintenance: "bg-amber-50 text-amber-700",
  retired: "bg-red-50 text-red-600",
};

export default function BusesPage() {
  const { toast } = useToast();
  const [vehicles, setVehicles] = useState<ApiVehicle[]>([]);
  const [vehicleTypes, setVehicleTypes] = useState<ApiVehicleType[]>([]);
  const [total, setTotal] = useState(0);
  const [query, setQuery] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  // Create / Edit Vehicle Modal
  const [showModal, setShowModal] = useState(false);
  const [editingVehicle, setEditingVehicle] = useState<ApiVehicle | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState("");

  const [licensePlate, setLicensePlate] = useState("");
  const [seatCapacity, setSeatCapacity] = useState("45");
  const [vehicleClass, setVehicleClass] = useState<VehicleClass>("normal");
  const [vehicleTypeId, setVehicleTypeId] = useState("");
  const [facilitiesText, setFacilitiesText] = useState("");

  // Vehicle Types Modal
  const [showTypesModal, setShowTypesModal] = useState(false);
  const [editingType, setEditingType] = useState<ApiVehicleType | null>(null);
  const [newTypeName, setNewTypeName] = useState("");
  const [newTypeDesc, setNewTypeDesc] = useState("");

  // Seat Layout Modal
  const [seatVehicle, setSeatVehicle] = useState<ApiVehicle | null>(null);
  const [seats, setSeats] = useState<ApiVehicleSeat[]>([]);
  const [seatsLoading, setSeatsLoading] = useState(false);
  const [genRows, setGenRows] = useState("10");
  const [genCols, setGenCols] = useState("4");

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const [vehRes, types] = await Promise.all([
        getVehicles({ page: 1, per_page: 100 }),
        getVehicleTypes().catch(() => [] as ApiVehicleType[]),
      ]);
      setVehicles(vehRes.data);
      setTotal(vehRes.meta?.total ?? vehRes.data.length);
      setVehicleTypes(types);
    } catch (err) {
      setError(getApiErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const typeMap = useMemo(() => {
    const m: Record<number, string> = {};
    for (const t of vehicleTypes) m[t.vehicle_type_id] = t.type_name;
    return m;
  }, [vehicleTypes]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return vehicles;
    return vehicles.filter(
      (b) =>
        b.license_plate.toLowerCase().includes(q) ||
        b.vehicle_class.toLowerCase().includes(q) ||
        String(b.vehicle_id).includes(q) ||
        (typeMap[b.vehicle_type_id] ?? "").toLowerCase().includes(q)
    );
  }, [vehicles, typeMap, query]);

  function openCreate() {
    setEditingVehicle(null);
    setFormError("");
    setLicensePlate("");
    setSeatCapacity("45");
    setVehicleClass("normal");
    setVehicleTypeId(vehicleTypes[0] ? String(vehicleTypes[0].vehicle_type_id) : "1");
    setFacilitiesText("");
    setShowModal(true);
  }

  function openEdit(v: ApiVehicle) {
    setEditingVehicle(v);
    setFormError("");
    setLicensePlate(v.license_plate);
    setSeatCapacity(String(v.seat_capacity));
    setVehicleClass(v.vehicle_class);
    setVehicleTypeId(String(v.vehicle_type_id));
    setFacilitiesText((v.facilities ?? []).join(", "));
    setShowModal(true);
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setSubmitting(true);
    setFormError("");
    try {
      const facilities = facilitiesText
        .split(",")
        .map((s) => s.trim())
        .filter(Boolean);
      const payload = {
        license_plate: licensePlate.trim(),
        seat_capacity: Number(seatCapacity),
        vehicle_class: vehicleClass,
        vehicle_type_id: Number(vehicleTypeId || 1),
        facilities: facilities.length ? facilities : undefined,
      };
      if (editingVehicle) {
        await updateVehicle(editingVehicle.vehicle_id, payload);
        toast.success("កែប្រែយានជំនិះដោយជោគជ័យ");
      } else {
        await createVehicle(payload);
        toast.success("បន្ថែមយានជំនិះថ្មីដោយជោគជ័យ");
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

  async function handleStatusChange(id: number, status: VehicleStatus) {
    try {
      await updateVehicleStatus(id, status);
      toast.success("បានផ្លាស់ប្តូរស្ថានភាពយានជំនិះ");
      await loadData();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    }
  }

  async function handleAddType(e: React.FormEvent) {
    e.preventDefault();
    setSubmitting(true);
    setFormError("");
    try {
      const payload = { type_name: newTypeName.trim(), description: newTypeDesc.trim() || undefined };
      if (editingType) {
        await updateVehicleType(editingType.vehicle_type_id, payload);
        toast.success("កែប្រែប្រភេទយានជំនិះដោយជោគជ័យ");
      } else {
        await createVehicleType(payload);
        toast.success("បន្ថែមប្រភេទយានជំនិះដោយជោគជ័យ");
      }
      setEditingType(null);
      setNewTypeName("");
      setNewTypeDesc("");
      const types = await getVehicleTypes();
      setVehicleTypes(types);
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setFormError(msg);
      toast.error(msg);
    } finally {
      setSubmitting(false);
    }
  }

  async function handleDeleteType(id: number) {
    try {
      await deleteVehicleType(id);
      toast.success("បានលុបប្រភេទយានជំនិះ");
      setVehicleTypes(await getVehicleTypes());
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setFormError(msg);
      toast.error(msg);
    }
  }

  async function openSeatsModal(v: ApiVehicle) {
    setSeatVehicle(v);
    setFormError("");
    setSeatsLoading(true);
    try {
      setSeats(await getVehicleSeats(v.vehicle_id));
    } catch (err) {
      setFormError(getApiErrorMessage(err));
    } finally {
      setSeatsLoading(false);
    }
  }

  async function handleGenerateSeats(e: React.FormEvent) {
    e.preventDefault();
    if (!seatVehicle) return;
    setSubmitting(true);
    setFormError("");
    try {
      const generated = await generateVehicleSeats(seatVehicle.vehicle_id, Number(genRows), Number(genCols));
      setSeats(generated);
      toast.success(`បានបង្កើតកៅអី ${generated.length} ដោយជោគជ័យ`);
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setFormError(msg);
      toast.error(msg);
    } finally {
      setSubmitting(false);
    }
  }

  async function handleDeleteSeat(seatId: number) {
    if (!seatVehicle) return;
    try {
      await deleteVehicleSeat(seatVehicle.vehicle_id, seatId);
      toast.success("បានលុបកៅអី");
      setSeats(await getVehicleSeats(seatVehicle.vehicle_id));
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setFormError(msg);
      toast.error(msg);
    }
  }

  const availableCount = vehicles.filter((v) => v.status === "available" || v.status === "on_trip").length;
  const maintenanceCount = vehicles.filter((v) => v.status === "maintenance").length;
  const totalCapacity = vehicles.reduce((s, v) => s + (v.seat_capacity || 0), 0);

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="FLEET & SEAT LAYOUT"
        badgeIcon={BusIcon}
        title="គ្រប់គ្រងយានជំនិះ និងប្លង់កៅអី"
        description="តាមដានស្ថានភាពយានជំនិះ ប្រភេទរថយន្ត ចំណុះកៅអី និងបង្កើតប្លង់កៅអីស្វ័យប្រវត្តិ។"
        actions={
          <>
            <button
              type="button"
              onClick={openCreate}
              className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
            >
              <Plus className="h-4 w-4" /> បន្ថែមយានជំនិះ
            </button>
            <button
              type="button"
              onClick={() => { setFormError(""); setShowTypesModal(true); }}
              className="inline-flex items-center gap-2 rounded-xl border border-white/20 bg-white/10 px-4 py-3 text-sm font-semibold text-white transition hover:bg-white/20"
            >
              <Tags className="h-4 w-4" /> ប្រភេទយានជំនិះ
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
          { label: "យានជំនិះសរុប", value: total, sublabel: `${availableCount} កំពុងប្រើ`, icon: BusIcon, tone: "blue" },
          { label: "កៅអីសរុប", value: totalCapacity.toLocaleString(), sublabel: "ចំណុះអ្នកដំណើរ", icon: Users, tone: "emerald" },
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
          { label: "យានជំនិះសរុប", value: total, note: "គ្រឿងទាំងអស់", icon: BusIcon, cls: "bg-blue-50 text-blue-600" },
          { label: "កំពុងប្រើប្រាស់ / ទំនេរ", value: availableCount, note: total ? `${Math.round((availableCount / total) * 100)}% នៃសរុប` : "0%", icon: BusIcon, cls: "bg-emerald-50 text-emerald-600" },
          { label: "កំពុងជួសជុល", value: maintenanceCount, note: "ត្រូវការថែទាំ", icon: Wrench, cls: "bg-amber-50 text-amber-600" },
          { label: "ចំណុះអ្នកដំណើរ", value: totalCapacity.toLocaleString(), note: "កៅអីសរុប", icon: Users, cls: "bg-purple-50 text-purple-600" },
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
              placeholder="ស្វែងរកលេខប្លាក, ប្រភេទ..."
              className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
            />
          </div>
          <p className="text-xs text-muted">
            សរុប <span className="font-semibold text-ink">{filtered.length}</span> យានជំនិះ
          </p>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[820px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">លេខប្លាក</th>
                <th className="px-4 py-3 font-semibold">ប្រភេទ / ថ្នាក់</th>
                <th className="px-4 py-3 font-semibold">ចំណុះ</th>
                <th className="px-4 py-3 font-semibold">បរិក្ខារ</th>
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
                    មិនទាន់មានទិន្នន័យយានជំនិះទេ
                  </td>
                </tr>
              ) : (
                filtered.map((bus) => (
                  <tr key={bus.vehicle_id} className="border-b border-line last:border-0 hover:bg-surface/50 transition-colors">
                    <td className="px-4 py-3">
                      <p className="font-bold">{bus.license_plate}</p>
                      <p className="text-xs text-muted">BUS-{bus.vehicle_id}</p>
                    </td>
                    <td className="px-4 py-3">
                      <p className="font-semibold">{typeMap[bus.vehicle_type_id] ?? `Type #${bus.vehicle_type_id}`}</p>
                      <p className="text-xs uppercase text-muted">{bus.vehicle_class}</p>
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-1">
                        <Users className="h-3.5 w-3.5 text-muted" />
                        <span className="font-semibold">{bus.seat_capacity}</span>
                      </div>
                    </td>
                    <td className="px-4 py-3 text-xs text-muted">
                      {bus.facilities && bus.facilities.length > 0 ? bus.facilities.join(", ") : "—"}
                    </td>
                    <td className="px-4 py-3">
                      <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold", STATUS_CLASS[bus.status] || "bg-slate-100 text-muted")}>
                        <span className="h-1.5 w-1.5 rounded-full bg-current" />
                        {STATUS_LABEL[bus.status] || bus.status}
                      </span>
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-1.5">
                        <button
                          type="button"
                          onClick={() => openSeatsModal(bus)}
                          className="inline-flex items-center gap-1 rounded-md border border-line px-2 py-1 text-xs hover:bg-surface"
                        >
                          <Armchair className="h-3.5 w-3.5" /> កៅអី
                        </button>
                        <button
                          type="button"
                          onClick={() => openEdit(bus)}
                          className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink"
                          title="កែប្រែ"
                        >
                          <Pencil className="h-4 w-4" />
                        </button>
                        <select
                          value={bus.status}
                          onChange={(e) => handleStatusChange(bus.vehicle_id, e.target.value as VehicleStatus)}
                          className="rounded-md border border-line bg-white px-2 py-1 text-xs"
                        >
                          <option value="available">ទំនេរ</option>
                          <option value="on_trip">ធ្វើដំណើរ</option>
                          <option value="maintenance">ជួសជុល</option>
                          <option value="retired">ឈប់ប្រើ</option>
                        </select>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </section>

      {/* Create / Edit Vehicle Modal */}
      {showModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">{editingVehicle ? "កែប្រែយានជំនិះ" : "បន្ថែមយានជំនិះ"}</h2>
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
                <label className="mb-1 block text-xs font-semibold text-muted">លេខប្លាក</label>
                <input required value={licensePlate} onChange={(e) => setLicensePlate(e.target.value)} placeholder="2A-1234" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">ប្រភេទ</label>
                  <select value={vehicleTypeId} onChange={(e) => setVehicleTypeId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                    {vehicleTypes.length === 0 ? (
                      <option value="1">Standard Bus</option>
                    ) : (
                      vehicleTypes.map((vt) => (
                        <option key={vt.vehicle_type_id} value={vt.vehicle_type_id}>
                          {vt.type_name}
                        </option>
                      ))
                    )}
                  </select>
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">ថ្នាក់</label>
                  <select value={vehicleClass} onChange={(e) => setVehicleClass(e.target.value as VehicleClass)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                    <option value="normal">Normal</option>
                    <option value="vip">VIP</option>
                  </select>
                </div>
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">ចំណុះកៅអី</label>
                <input type="number" required min={1} value={seatCapacity} onChange={(e) => setSeatCapacity(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">បរិក្ខារ (កាត់ដោយក្បៀស)</label>
                <input value={facilitiesText} onChange={(e) => setFacilitiesText(e.target.value)} placeholder="AC, WiFi, USB" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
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

      {/* Vehicle Types Modal */}
      {showTypesModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">ប្រភេទយានជំនិះ</h2>
              <button type="button" onClick={() => setShowTypesModal(false)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>
            {formError && (
              <div className="mb-3 flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-xs text-red-700">
                <AlertCircle className="h-4 w-4 shrink-0" />
                <span>{formError}</span>
              </div>
            )}
            <div className="mb-4 max-h-52 overflow-y-auto divide-y divide-line rounded-lg border border-line">
              {vehicleTypes.length === 0 ? (
                <p className="py-6 text-center text-xs text-muted">មិនទាន់មានប្រភេទទេ</p>
              ) : (
                vehicleTypes.map((vt) => (
                  <div key={vt.vehicle_type_id} className="flex items-center justify-between px-3 py-2 text-sm">
                    <div>
                      <p className="font-semibold">{vt.type_name}</p>
                      {vt.description && <p className="text-xs text-muted">{vt.description}</p>}
                    </div>
                    <div className="flex items-center gap-1">
                      <button
                        type="button"
                        onClick={() => {
                          setEditingType(vt);
                          setNewTypeName(vt.type_name);
                          setNewTypeDesc(vt.description ?? "");
                        }}
                        className="rounded p-1 text-muted hover:bg-surface hover:text-ink"
                        title="កែប្រែ"
                      >
                        <Pencil className="h-3.5 w-3.5" />
                      </button>
                      <button type="button" onClick={() => handleDeleteType(vt.vehicle_type_id)} className="rounded p-1 text-muted hover:bg-red-50 hover:text-red-600" title="លុប">
                        <Trash2 className="h-4 w-4" />
                      </button>
                    </div>
                  </div>
                ))
              )}
            </div>
            <form onSubmit={handleAddType} className="space-y-3 border-t border-line pt-3">
              <input required value={newTypeName} onChange={(e) => setNewTypeName(e.target.value)} placeholder="ឈ្មោះប្រភេទ (ឧ. VIP Van)" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              <input value={newTypeDesc} onChange={(e) => setNewTypeDesc(e.target.value)} placeholder="ការពិពណ៌នា" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              <div className="flex justify-end gap-2">
                {editingType && (
                  <button
                    type="button"
                    onClick={() => {
                      setEditingType(null);
                      setNewTypeName("");
                      setNewTypeDesc("");
                    }}
                    className="rounded-lg border border-line px-3 py-2 text-xs font-medium"
                  >
                    បោះបង់
                  </button>
                )}
                <button type="submit" disabled={submitting} className="inline-flex items-center gap-1.5 rounded-lg bg-accent px-4 py-2 text-xs font-semibold text-white disabled:opacity-60">
                  {submitting && <Loader2 className="h-3.5 w-3.5 animate-spin" />}
                  {editingType ? "រក្សាទុកការកែប្រែ" : "បន្ថែមប្រភេទ"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Vehicle Seat Layout Modal */}
      {seatVehicle && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <div>
                <h2 className="text-lg font-bold text-ink">ប្លង់កៅអី · {seatVehicle.license_plate}</h2>
                <p className="text-xs text-muted">បង្កើតប្លង់កៅអីស្វ័យប្រវត្តិ ឬលុបកៅអី</p>
              </div>
              <button type="button" onClick={() => setSeatVehicle(null)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>
            {formError && (
              <div className="mb-3 flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-xs text-red-700">
                <AlertCircle className="h-4 w-4 shrink-0" />
                <span>{formError}</span>
              </div>
            )}

            <form onSubmit={handleGenerateSeats} className="mb-4 flex flex-wrap items-end gap-2 rounded-lg bg-surface p-3">
              <div>
                <label className="block text-[10px] font-semibold text-muted">ជួរដេក (Rows)</label>
                <input type="number" min={1} max={30} required value={genRows} onChange={(e) => setGenRows(e.target.value)} className="w-24 rounded-md border border-line bg-white px-2.5 py-1.5 text-sm" />
              </div>
              <div>
                <label className="block text-[10px] font-semibold text-muted">ជួរឈរ (Columns)</label>
                <input type="number" min={1} max={6} required value={genCols} onChange={(e) => setGenCols(e.target.value)} className="w-24 rounded-md border border-line bg-white px-2.5 py-1.5 text-sm" />
              </div>
              <button type="submit" disabled={submitting} className="inline-flex items-center gap-1.5 rounded-lg bg-accent px-3 py-2 text-xs font-semibold text-white disabled:opacity-60">
                {submitting && <Loader2 className="h-3.5 w-3.5 animate-spin" />}
                បង្កើតកៅអី ({Number(genRows) * Number(genCols)})
              </button>
            </form>

            {seatsLoading ? (
              <div className="flex items-center justify-center py-10 text-xs text-muted gap-2">
                <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងទាញយកកៅអី...
              </div>
            ) : seats.length === 0 ? (
              <p className="py-8 text-center text-xs text-muted">មិនទាន់មានកៅអីទេ — សូមបង្កើតប្លង់កៅអីខាងលើ</p>
            ) : (
              <div className="grid grid-cols-4 gap-2 max-h-64 overflow-y-auto p-1">
                {seats.map((s) => (
                  <div key={s.seat_id} className="flex items-center justify-between rounded-lg border border-line bg-surface px-2.5 py-1.5 text-xs font-semibold">
                    <span>{s.seat_number}</span>
                    <button type="button" onClick={() => handleDeleteSeat(s.seat_id)} className="text-muted hover:text-red-600" title="លុប">
                      <X className="h-3 w-3" />
                    </button>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
