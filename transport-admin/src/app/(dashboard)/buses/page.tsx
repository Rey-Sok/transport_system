"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import {
  Search,
  Plus,
  Bus as BusIcon,
  Wrench,
  Users,
  Loader2,
  RefreshCw,
  X,
  Pencil,
  Armchair,
  Trash2,
  Tags,
} from "lucide-react";
import { cn } from "@/lib/utils";
import PageTopBar from "@/components/ui/PageTopBar";
import KpiGrid, { type KpiItem } from "@/components/ui/KpiGrid";
import DataCard from "@/components/ui/DataCard";
import { BreakdownCard, QuickLinksCard } from "@/components/ui/PageInsights";
import FleetDonutCard from "@/components/dashboard/FleetDonutCard";
import ModalShell from "@/components/ui/ModalShell";
import ErrorBanner from "@/components/ui/ErrorBanner";
import { ui } from "@/components/ui/uiClasses";
import { CalendarClock, UserRound } from "lucide-react";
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
import type {
  ApiVehicle,
  ApiVehicleSeat,
  ApiVehicleType,
  VehicleClass,
  VehicleStatus,
} from "@/types/api";

const STATUS_LABEL: Record<VehicleStatus, string> = {
  available: "ទំនេរ",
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

  const [showModal, setShowModal] = useState(false);
  const [editingVehicle, setEditingVehicle] = useState<ApiVehicle | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState("");

  const [licensePlate, setLicensePlate] = useState("");
  const [seatCapacity, setSeatCapacity] = useState("45");
  const [vehicleClass, setVehicleClass] = useState<VehicleClass>("normal");
  const [vehicleTypeId, setVehicleTypeId] = useState("");
  const [facilitiesText, setFacilitiesText] = useState("");

  const [showTypesModal, setShowTypesModal] = useState(false);
  const [editingType, setEditingType] = useState<ApiVehicleType | null>(null);
  const [newTypeName, setNewTypeName] = useState("");
  const [newTypeDesc, setNewTypeDesc] = useState("");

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
    setVehicleTypeId(
      vehicleTypes[0] ? String(vehicleTypes[0].vehicle_type_id) : "1"
    );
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
      const payload = {
        type_name: newTypeName.trim(),
        description: newTypeDesc.trim() || undefined,
      };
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
      setVehicleTypes(await getVehicleTypes());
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
      const generated = await generateVehicleSeats(
        seatVehicle.vehicle_id,
        Number(genRows),
        Number(genCols)
      );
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

  const availableCount = vehicles.filter(
    (v) => v.status === "available" || v.status === "on_trip"
  ).length;
  const maintenanceCount = vehicles.filter(
    (v) => v.status === "maintenance"
  ).length;
  const totalCapacity = vehicles.reduce(
    (s, v) => s + (v.seat_capacity || 0),
    0
  );

  const kpiItems: KpiItem[] = [
    {
      id: "total",
      label: "យានជំនិះសរុប",
      value: total,
      note: "គ្រឿងទាំងអស់",
      icon: BusIcon,
      tone: "accent",
      featured: true,
    },
    {
      id: "active",
      label: "កំពុងប្រើប្រាស់ / ទំនេរ",
      value: availableCount,
      note: total ? `${Math.round((availableCount / total) * 100)}% នៃសរុប` : "0%",
      icon: BusIcon,
      tone: "emerald",
    },
    {
      id: "maintenance",
      label: "កំពុងជួសជុល",
      value: maintenanceCount,
      note: "ត្រូវការថែទាំ",
      icon: Wrench,
      tone: "amber",
    },
    {
      id: "seats",
      label: "ចំណុះអ្នកដំណើរ",
      value: totalCapacity.toLocaleString("en-US"),
      note: "កៅអីសរុប",
      icon: Users,
      tone: "violet",
    },
  ];

  return (
    <div className={ui.page}>
      <PageTopBar
        icon={BusIcon}
        title="គ្រប់គ្រងយានជំនិះ និងប្លង់កៅអី"
        description="តាមដានស្ថានភាពយានជំនិះ ប្រភេទរថយន្ត ចំណុះកៅអី និងបង្កើតប្លង់កៅអីស្វ័យប្រវត្តិ។"
        actions={
          <>
            <button
              type="button"
              onClick={loadData}
              disabled={loading}
              className={ui.secondaryBtn}
            >
              <RefreshCw className={`h-4 w-4 ${loading ? "animate-spin" : ""}`} />
              ផ្ទុកឡើងវិញ
            </button>
            <button
              type="button"
              onClick={() => {
                setFormError("");
                setShowTypesModal(true);
              }}
              className={ui.secondaryBtn}
            >
              <Tags className="h-4 w-4" />
              ប្រភេទយានជំនិះ
            </button>
            <button type="button" onClick={openCreate} className={ui.primaryBtn}>
              <Plus className="h-4 w-4" />
              បន្ថែមយានជំនិះ
            </button>
          </>
        }
      />

      <ErrorBanner message={error} onRetry={loadData} />

      <KpiGrid items={kpiItems} loading={loading && vehicles.length === 0} />

      <section className="grid min-w-0 gap-4 lg:grid-cols-12">
        <div className="min-w-0 lg:col-span-4">
          <FleetDonutCard
            available={vehicles.filter((v) => v.status === "available").length}
            onTrip={vehicles.filter((v) => v.status === "on_trip").length}
            maintenance={maintenanceCount}
            totalSeats={totalCapacity}
          />
        </div>
        <div className="min-w-0 lg:col-span-4">
          <BreakdownCard
            title="ថ្នាក់ និងប្រភេទយានជំនិះ"
            subtitle="សមាមាត្រ VIP និង Normal"
            rows={[
              {
                label: "រថយន្ត VIP",
                count: vehicles.filter((v) => v.vehicle_class === "vip").length,
                pct: Math.round((vehicles.filter((v) => v.vehicle_class === "vip").length / Math.max(1, vehicles.length)) * 100),
                barClass: "bg-accent",
              },
              {
                label: "រថយន្ត Normal",
                count: vehicles.filter((v) => v.vehicle_class === "normal").length,
                pct: Math.round((vehicles.filter((v) => v.vehicle_class === "normal").length / Math.max(1, vehicles.length)) * 100),
                barClass: "bg-blue-500",
              },
              {
                label: "រួចរាល់សម្រាប់ជើងដំណើរ",
                count: availableCount,
                pct: Math.round((availableCount / Math.max(1, vehicles.length)) * 100),
                barClass: "bg-emerald-500",
              },
            ]}
          />
        </div>
        <div className="min-w-0 lg:col-span-4">
          <QuickLinksCard
            title="សង្ខេប & ប្រតិបត្តិការ"
            stats={[
              {
                label: "ប្រភេទយានជំនិះ",
                value: `${vehicleTypes.length} ប្រភេទ`,
                icon: Tags,
                iconClass: "text-accent",
              },
              {
                label: "កៅអីមធ្យមក្នុង ១ គ្រឿង",
                value: `${vehicles.length > 0 ? Math.round(totalCapacity / vehicles.length) : 0} កៅអី`,
                icon: Armchair,
                iconClass: "text-blue-500",
              },
              {
                label: "កំពុងជួសជុល",
                value: `${maintenanceCount} គ្រឿង`,
                icon: Wrench,
                iconClass: "text-amber-500",
              },
            ]}
            links={[
              { label: "អ្នកបើកបរ", href: "/drivers", icon: UserRound },
              { label: "ជើងដំណើរ", href: "/trips", icon: CalendarClock, primary: true },
            ]}
          />
        </div>
      </section>

      <DataCard
        toolbar={
          <>
            <div className="relative min-w-56 flex-1 max-w-sm">
              <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" />
              <input
                type="search"
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="ស្វែងរកលេខប្លាក, ប្រភេទ..."
                className={ui.searchInput}
              />
            </div>
            <p className="text-xs text-muted">
              សរុប <span className="font-semibold text-ink">{filtered.length}</span> យានជំនិះ
            </p>
          </>
        }
      >
        <div className="overflow-x-auto">
          <table className="w-full min-w-[820px] text-left text-sm">
            <thead className="border-b border-line bg-surface/60">
              <tr>
                <th className={ui.th}>លេខប្លាក</th>
                <th className={ui.th}>ប្រភេទ</th>
                <th className={ui.th}>កៅអី</th>
                <th className={ui.th}>បរិក្ខារ</th>
                <th className={ui.th}>ស្ថានភាព</th>
                <th className={ui.th}>សកម្មភាព</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan={6} className="px-5 py-12 text-center text-xs text-muted">
                    <span className="inline-flex items-center gap-2">
                      <Loader2 className="h-4 w-4 animate-spin text-accent" />
                      កំពុងទាញយកទិន្នន័យ...
                    </span>
                  </td>
                </tr>
              ) : filtered.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-5 py-12 text-center text-xs text-muted">
                    មិនទាន់មានទិន្នន័យយានជំនិះទេ
                  </td>
                </tr>
              ) : (
                filtered.map((bus) => (
                  <tr key={bus.vehicle_id} className={ui.tr}>
                    <td className={ui.td}>
                      <p className="font-bold text-ink">{bus.license_plate}</p>
                      <p className="text-xs text-muted">BUS-{bus.vehicle_id}</p>
                    </td>
                    <td className={ui.td}>
                      <p className="font-semibold text-ink">
                        {typeMap[bus.vehicle_type_id] ??
                          `Type #${bus.vehicle_type_id}`}
                      </p>
                      <p className="text-xs uppercase text-muted">
                        {bus.vehicle_class}
                      </p>
                    </td>
                    <td className={ui.td}>
                      <div className="flex items-center gap-1.5 text-ink">
                        <Users className="h-3.5 w-3.5 text-muted" />
                        <span className="font-semibold tabular-nums">
                          {bus.seat_capacity}
                        </span>
                      </div>
                    </td>
                    <td className={`${ui.td} text-xs text-muted`}>
                      {bus.facilities && bus.facilities.length > 0
                        ? bus.facilities.join(", ")
                        : "—"}
                    </td>
                    <td className={ui.td}>
                      <span
                        className={cn(
                          "inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold",
                          STATUS_CLASS[bus.status] || "bg-slate-100 text-muted"
                        )}
                      >
                        <span className="h-1.5 w-1.5 rounded-full bg-current" />
                        {STATUS_LABEL[bus.status] || bus.status}
                      </span>
                    </td>
                    <td className={ui.td}>
                      <div className="flex items-center gap-1.5">
                        <button
                          type="button"
                          onClick={() => openSeatsModal(bus)}
                          className="inline-flex items-center gap-1 rounded-lg border border-line px-2.5 py-1 text-xs font-medium text-ink transition hover:bg-surface"
                        >
                          <Armchair className="h-3.5 w-3.5" /> កៅអី
                        </button>
                        <button
                          type="button"
                          onClick={() => openEdit(bus)}
                          className={ui.iconBtn}
                          title="កែប្រែ"
                        >
                          <Pencil className="h-4 w-4" />
                        </button>
                        <select
                          value={bus.status}
                          onChange={(e) =>
                            handleStatusChange(
                              bus.vehicle_id,
                              e.target.value as VehicleStatus
                            )
                          }
                          className="rounded-lg border border-line bg-white px-2 py-1 text-xs text-ink"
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
      </DataCard>

      {/* Create / Edit Vehicle Modal */}
      <ModalShell
        open={showModal}
        onClose={() => setShowModal(false)}
        title={editingVehicle ? "កែប្រែយានជំនិះ" : "បន្ថែមយានជំនិះ"}
        error={formError}
      >
        <form onSubmit={handleSubmit} className="space-y-3.5">
          <div>
            <label className={ui.label}>លេខប្លាក</label>
            <input
              required
              value={licensePlate}
              onChange={(e) => setLicensePlate(e.target.value)}
              placeholder="2A-1234"
              className={ui.input}
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className={ui.label}>ប្រភេទ</label>
              <select
                value={vehicleTypeId}
                onChange={(e) => setVehicleTypeId(e.target.value)}
                className={ui.input}
              >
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
              <label className={ui.label}>ថ្នាក់</label>
              <select
                value={vehicleClass}
                onChange={(e) =>
                  setVehicleClass(e.target.value as VehicleClass)
                }
                className={ui.input}
              >
                <option value="normal">Normal</option>
                <option value="vip">VIP</option>
              </select>
            </div>
          </div>
          <div>
            <label className={ui.label}>ចំណុះកៅអី</label>
            <input
              type="number"
              required
              min={1}
              value={seatCapacity}
              onChange={(e) => setSeatCapacity(e.target.value)}
              className={ui.input}
            />
          </div>
          <div>
            <label className={ui.label}>បរិក្ខារ (កាត់ដោយក្បៀស)</label>
            <input
              value={facilitiesText}
              onChange={(e) => setFacilitiesText(e.target.value)}
              placeholder="AC, WiFi, USB"
              className={ui.input}
            />
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setShowModal(false)}
              className={ui.secondaryBtn}
            >
              បោះបង់
            </button>
            <button type="submit" disabled={submitting} className={ui.primaryBtn}>
              {submitting && <Loader2 className="h-4 w-4 animate-spin" />}
              រក្សាទុក
            </button>
          </div>
        </form>
      </ModalShell>

      {/* Vehicle Types Modal */}
      <ModalShell
        open={showTypesModal}
        onClose={() => setShowTypesModal(false)}
        title="ប្រភេទយានជំនិះ"
        error={formError}
      >
        <div className="mb-4 max-h-52 divide-y divide-line overflow-y-auto rounded-xl border border-line">
          {vehicleTypes.length === 0 ? (
            <p className="py-6 text-center text-xs text-muted">
              មិនទាន់មានប្រភេទទេ
            </p>
          ) : (
            vehicleTypes.map((vt) => (
              <div
                key={vt.vehicle_type_id}
                className="flex items-center justify-between px-3.5 py-2.5 text-sm"
              >
                <div>
                  <p className="font-semibold text-ink">{vt.type_name}</p>
                  {vt.description && (
                    <p className="text-xs text-muted">{vt.description}</p>
                  )}
                </div>
                <div className="flex items-center gap-1">
                  <button
                    type="button"
                    onClick={() => {
                      setEditingType(vt);
                      setNewTypeName(vt.type_name);
                      setNewTypeDesc(vt.description ?? "");
                    }}
                    className={ui.iconBtn}
                    title="កែប្រែ"
                  >
                    <Pencil className="h-3.5 w-3.5" />
                  </button>
                  <button
                    type="button"
                    onClick={() => handleDeleteType(vt.vehicle_type_id)}
                    className={ui.dangerIconBtn}
                    title="លុប"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>
              </div>
            ))
          )}
        </div>
        <form
          onSubmit={handleAddType}
          className="space-y-3 border-t border-line pt-3"
        >
          <input
            required
            value={newTypeName}
            onChange={(e) => setNewTypeName(e.target.value)}
            placeholder="ឈ្មោះប្រភេទ (ឧ. VIP Van)"
            className={ui.input}
          />
          <input
            value={newTypeDesc}
            onChange={(e) => setNewTypeDesc(e.target.value)}
            placeholder="ការពិពណ៌នា"
            className={ui.input}
          />
          <div className="flex justify-end gap-2">
            {editingType && (
              <button
                type="button"
                onClick={() => {
                  setEditingType(null);
                  setNewTypeName("");
                  setNewTypeDesc("");
                }}
                className={ui.secondaryBtn}
              >
                បោះបង់
              </button>
            )}
            <button type="submit" disabled={submitting} className={ui.primaryBtn}>
              {submitting && <Loader2 className="h-3.5 w-3.5 animate-spin" />}
              {editingType ? "រក្សាទុកការកែប្រែ" : "បន្ថែមប្រភេទ"}
            </button>
          </div>
        </form>
      </ModalShell>

      {/* Seat Layout Modal */}
      <ModalShell
        open={Boolean(seatVehicle)}
        onClose={() => setSeatVehicle(null)}
        title={seatVehicle ? `ប្លង់កៅអី · ${seatVehicle.license_plate}` : ""}
        subtitle="បង្កើតប្លង់កៅអីស្វ័យប្រវត្តិ ឬលុបកៅអី"
        error={formError}
        maxWidth="lg"
      >
        <form
          onSubmit={handleGenerateSeats}
          className="mb-4 flex flex-wrap items-end gap-3 rounded-xl border border-line bg-surface p-3.5"
        >
          <div>
            <label className="mb-1 block text-[11px] font-semibold text-muted">
              ជួរដេក (Rows)
            </label>
            <input
              type="number"
              min={1}
              max={30}
              required
              value={genRows}
              onChange={(e) => setGenRows(e.target.value)}
              className="w-24 rounded-lg border border-line bg-white px-2.5 py-1.5 text-sm text-ink"
            />
          </div>
          <div>
            <label className="mb-1 block text-[11px] font-semibold text-muted">
              ជួរឈរ (Columns)
            </label>
            <input
              type="number"
              min={1}
              max={6}
              required
              value={genCols}
              onChange={(e) => setGenCols(e.target.value)}
              className="w-24 rounded-lg border border-line bg-white px-2.5 py-1.5 text-sm text-ink"
            />
          </div>
          <button type="submit" disabled={submitting} className={ui.primaryBtn}>
            {submitting && <Loader2 className="h-3.5 w-3.5 animate-spin" />}
            បង្កើតកៅអី ({Number(genRows) * Number(genCols)})
          </button>
        </form>

        {seatsLoading ? (
          <div className="flex items-center justify-center gap-2 py-10 text-xs text-muted">
            <Loader2 className="h-4 w-4 animate-spin text-accent" />
            កំពុងទាញយកកៅអី...
          </div>
        ) : seats.length === 0 ? (
          <p className="py-8 text-center text-xs text-muted">
            មិនទាន់មានកៅអីទេ — សូមបង្កើតប្លង់កៅអីខាងលើ
          </p>
        ) : (
          <div className="grid max-h-64 grid-cols-4 gap-2 overflow-y-auto p-1">
            {seats.map((s) => (
              <div
                key={s.seat_id}
                className="flex items-center justify-between rounded-lg border border-line bg-surface px-2.5 py-1.5 text-xs font-semibold text-ink"
              >
                <span>{s.seat_number}</span>
                <button
                  type="button"
                  onClick={() => handleDeleteSeat(s.seat_id)}
                  className="text-muted hover:text-red-600"
                  title="លុប"
                >
                  <X className="h-3 w-3" />
                </button>
              </div>
            ))}
          </div>
        )}
      </ModalShell>
    </div>
  );
}
