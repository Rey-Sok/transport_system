"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import {
  Search,
  Plus,
  UserRound,
  Star,
  Coffee,
  AlertCircle,
  Loader2,
  RefreshCw,
  X,
  Pencil,
  KeyRound,
  History,
} from "lucide-react";
import { cn } from "@/lib/utils";
import PageHero from "@/components/ui/PageHero";
import { createStaff, getDriverById, getDrivers, getStaff, resetStaffPassword, updateStaff, updateStaffStatus } from "@/services/drivers";
import { getApiErrorMessage } from "@/services/api";
import { formatDateTime, getInitials } from "@/lib/format";
import { useToast } from "@/components/ui/ToastProvider";
import type { AccountStatus, ApiStaffView, ApiTrip } from "@/types/api";

const STATUS_LABEL: Record<AccountStatus, string> = {
  active: "សកម្ម",
  inactive: "អសកម្ម",
  suspended: "ត្រូវបានផ្អាក",
};

const STATUS_CLASS: Record<AccountStatus, string> = {
  active: "bg-emerald-50 text-emerald-700",
  inactive: "bg-slate-100 text-muted",
  suspended: "bg-red-50 text-red-600",
};

function StarRating({ rating }: { rating: number }) {
  return (
    <div className="flex items-center gap-0.5">
      {[1, 2, 3, 4, 5].map((s) => (
        <Star
          key={s}
          className={cn("h-3 w-3", s <= Math.round(rating) ? "fill-amber-400 text-amber-400" : "text-line fill-line")}
        />
      ))}
      <span className="ml-1 text-xs font-semibold text-muted">{rating.toFixed(1)}</span>
    </div>
  );
}

export default function DriversPage() {
  const { toast } = useToast();
  const [viewMode, setViewMode] = useState<"drivers" | "staff">("drivers");
  const [drivers, setDrivers] = useState<ApiStaffView[]>([]);
  const [total, setTotal] = useState(0);
  const [query, setQuery] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  // Create / Edit modal
  const [showModal, setShowModal] = useState(false);
  const [editingStaff, setEditingStaff] = useState<ApiStaffView | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState("");

  const [firstName, setFirstName] = useState("");
  const [lastName, setLastName] = useState("");
  const [email, setEmail] = useState("");
  const [phone, setPhone] = useState("");
  const [password, setPassword] = useState("");
  const [role, setRole] = useState<"DRIVER" | "STAFF" | "ADMIN">("DRIVER");
  const [licenseNumber, setLicenseNumber] = useState("");
  const [licenseExpiry, setLicenseExpiry] = useState("");

  // Driver trip history modal
  const [historyDriver, setHistoryDriver] = useState<ApiStaffView | null>(null);
  const [historyTrips, setHistoryTrips] = useState<ApiTrip[]>([]);
  const [historyLoading, setHistoryLoading] = useState(false);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const res =
        viewMode === "drivers"
          ? await getDrivers({ page: 1, per_page: 100 })
          : await getStaff({ page: 1, per_page: 100 });
      setDrivers(res.data);
      setTotal(res.meta?.total ?? res.data.length);
    } catch (err) {
      setError(getApiErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, [viewMode]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return drivers;
    return drivers.filter((d) => {
      const fullName = `${d.first_name} ${d.last_name}`.toLowerCase();
      return (
        fullName.includes(q) ||
        d.phone_number.includes(q) ||
        d.email.toLowerCase().includes(q) ||
        (d.license_number ?? "").toLowerCase().includes(q)
      );
    });
  }, [drivers, query]);

  function openCreate() {
    setEditingStaff(null);
    setFormError("");
    setFirstName("");
    setLastName("");
    setEmail("");
    setPhone("");
    setPassword("");
    setRole(viewMode === "drivers" ? "DRIVER" : "STAFF");
    setLicenseNumber("");
    setLicenseExpiry("");
    setShowModal(true);
  }

  function openEdit(d: ApiStaffView) {
    setEditingStaff(d);
    setFormError("");
    setFirstName(d.first_name);
    setLastName(d.last_name);
    setEmail(d.email);
    setPhone(d.phone_number ?? "");
    setPassword("");
    const upperRole = (d.role || "DRIVER").toUpperCase();
    setRole(upperRole === "ADMIN" || upperRole === "STAFF" ? upperRole : "DRIVER");
    setLicenseNumber(d.license_number ?? "");
    setLicenseExpiry(d.license_expiry ? d.license_expiry.slice(0, 10) : "");
    setShowModal(true);
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setSubmitting(true);
    setError("");
    setFormError("");
    try {
      if (editingStaff) {
        await updateStaff(editingStaff.staff_id, {
          first_name: firstName.trim(),
          last_name: lastName.trim(),
          email: email.trim(),
          phone_number: phone.trim() || undefined,
          role,
          license_number: licenseNumber.trim() || undefined,
          license_expiry: licenseExpiry || undefined,
        });
        toast.success("កែប្រែព័ត៌មានបុគ្គលិកដោយជោគជ័យ");
      } else {
        await createStaff({
          first_name: firstName.trim(),
          last_name: lastName.trim(),
          email: email.trim(),
          phone_number: phone.trim() || undefined,
          password,
          role: role === "ADMIN" ? "STAFF" : role,
          license_number: licenseNumber.trim() || undefined,
          license_expiry: licenseExpiry || undefined,
        });
        toast.success("បន្ថែមបុគ្គលិកថ្មីដោយជោគជ័យ");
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

  async function handleStatusChange(id: number, status: AccountStatus) {
    try {
      await updateStaffStatus(id, status);
      toast.success("បានផ្លាស់ប្តូរស្ថានភាពបុគ្គលិក");
      await loadData();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    }
  }

  async function handleResetPassword(d: ApiStaffView) {
    const newPw = window.prompt(`បញ្ចូលលេខសម្ងាត់ថ្មីសម្រាប់ ${d.first_name} ${d.last_name}:`);
    if (!newPw) return;
    try {
      await resetStaffPassword(d.staff_id, newPw);
      toast.success(`បានផ្លាស់ប្តូរលេខសម្ងាត់សម្រាប់ ${d.first_name} ${d.last_name}`);
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    }
  }

  async function openHistory(d: ApiStaffView) {
    setHistoryDriver(d);
    setHistoryTrips([]);
    setHistoryLoading(true);
    try {
      const res = await getDriverById(d.staff_id, { page: 1, per_page: 20 });
      setHistoryTrips(res.trips ?? []);
    } catch (err) {
      setError(getApiErrorMessage(err));
    } finally {
      setHistoryLoading(false);
    }
  }

  const activeCount = drivers.filter((d) => d.status === "active").length;
  const inactiveCount = drivers.filter((d) => d.status !== "active").length;
  const rated = drivers.filter((d) => (d.rating_avg ?? 0) > 0);
  const avgRating =
    rated.length > 0 ? (rated.reduce((s, d) => s + (d.rating_avg ?? 0), 0) / rated.length).toFixed(1) : "—";

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="DRIVERS & STAFF"
        badgeIcon={UserRound}
        title="គ្រប់គ្រងអ្នកបើកបរ និងបុគ្គលិក"
        description="បង្កើតគណនីបុគ្គលិក កែប្រែប័ណ្ណបើកបរ តាមដានប្រវត្តិជើងដំណើរ និងកំណត់លេខសម្ងាត់ថ្មី។"
        actions={
          <>
            <button
              type="button"
              onClick={openCreate}
              className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
            >
              <Plus className="h-4 w-4" /> បន្ថែមបុគ្គលិក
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
          { label: "បុគ្គលិកសរុប", value: total, sublabel: `${activeCount} សកម្ម`, icon: UserRound, tone: "blue" },
          { label: "ការវាយតម្លៃមធ្យម", value: avgRating, sublabel: "ពិន្ទុពី 5", icon: Star, tone: "amber" },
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
          { label: "បុគ្គលិកសរុប", value: total, note: viewMode === "drivers" ? "អ្នកបើកបរ" : "បុគ្គលិកទាំងអស់", icon: UserRound, cls: "bg-blue-50 text-blue-600" },
          { label: "កំពុងធ្វើការ", value: activeCount, note: total ? `${Math.round((activeCount / total) * 100)}% នៃសរុប` : "0%", icon: UserRound, cls: "bg-emerald-50 text-emerald-600" },
          { label: "អសកម្ម / ផ្អាក", value: inactiveCount, note: "មិនទាន់ធ្វើការ", icon: Coffee, cls: "bg-amber-50 text-amber-600" },
          { label: "ការវាយតម្លៃមធ្យម", value: avgRating, note: "ពិន្ទុពី 5", icon: Star, cls: "bg-orange-50 text-accent" },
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
          <div className="flex flex-wrap items-center gap-3">
            <div className="flex gap-1">
              <button
                type="button"
                onClick={() => setViewMode("drivers")}
                className={cn("rounded-lg px-3 py-1.5 text-sm transition-colors", viewMode === "drivers" ? "bg-ink font-semibold text-white" : "bg-surface text-muted hover:bg-line")}
              >
                អ្នកបើកបរ (Drivers)
              </button>
              <button
                type="button"
                onClick={() => setViewMode("staff")}
                className={cn("rounded-lg px-3 py-1.5 text-sm transition-colors", viewMode === "staff" ? "bg-ink font-semibold text-white" : "bg-surface text-muted hover:bg-line")}
              >
                បុគ្គលិកទាំងអស់ (Staff)
              </button>
            </div>
            <div className="relative min-w-56">
              <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" />
              <input
                type="search"
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="ស្វែងរកឈ្មោះ, លេខទូរស័ព្ទ, ឬប័ណ្ណ..."
                className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
              />
            </div>
          </div>
          <p className="text-xs text-muted">
            សរុប <span className="font-semibold text-ink">{filtered.length}</span> បុគ្គលិក
          </p>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[850px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">បុគ្គលិក</th>
                <th className="px-4 py-3 font-semibold">តួនាទី</th>
                <th className="px-4 py-3 font-semibold">លេខប័ណ្ណ / ផុតកំណត់</th>
                <th className="px-4 py-3 font-semibold">អ៊ីម៉ែល</th>
                <th className="px-4 py-3 font-semibold">ការវាយតម្លៃ</th>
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
              ) : filtered.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-4 py-10 text-center text-muted">
                    មិនទាន់មានទិន្នន័យបុគ្គលិកទេ
                  </td>
                </tr>
              ) : (
                filtered.map((d) => {
                  const fullName = `${d.first_name} ${d.last_name}`.trim();
                  const expiry = d.license_expiry ? formatDateTime(d.license_expiry).date : "—";
                  return (
                    <tr key={d.staff_id} className="border-b border-line last:border-0 hover:bg-surface/50 transition-colors">
                      <td className="px-4 py-3">
                        <div className="flex items-center gap-3">
                          <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-ink text-xs font-bold text-white">
                            {getInitials(d.first_name, d.last_name)}
                          </span>
                          <div>
                            <p className="font-semibold">{fullName}</p>
                            <p className="text-xs text-accent">{d.phone_number}</p>
                          </div>
                        </div>
                      </td>
                      <td className="px-4 py-3 text-xs font-semibold uppercase">{d.role}</td>
                      <td className="px-4 py-3">
                        <p className="font-mono text-xs font-semibold">{d.license_number || "—"}</p>
                        <p className="text-xs text-muted">ផុត: {expiry}</p>
                      </td>
                      <td className="px-4 py-3 text-xs text-muted">{d.email}</td>
                      <td className="px-4 py-3">
                        <StarRating rating={d.rating_avg ?? 0} />
                      </td>
                      <td className="px-4 py-3">
                        <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold", STATUS_CLASS[d.status] || "bg-slate-100 text-muted")}>
                          <span className="h-1.5 w-1.5 rounded-full bg-current" />
                          {STATUS_LABEL[d.status] || d.status}
                        </span>
                      </td>
                      <td className="px-4 py-3">
                        <div className="flex items-center gap-1">
                          {(d.role || "").toUpperCase() === "DRIVER" && (
                            <button type="button" onClick={() => openHistory(d)} title="ប្រវត្តិជើងដំណើរ" className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink">
                              <History className="h-4 w-4" />
                            </button>
                          )}
                          <button type="button" onClick={() => openEdit(d)} title="កែប្រែ" className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink">
                            <Pencil className="h-4 w-4" />
                          </button>
                          <button type="button" onClick={() => handleResetPassword(d)} title="កំណត់លេខសម្ងាត់ថ្មី" className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink">
                            <KeyRound className="h-4 w-4" />
                          </button>
                          <select
                            value={d.status}
                            onChange={(e) => handleStatusChange(d.staff_id, e.target.value as AccountStatus)}
                            className="rounded-md border border-line bg-white px-2 py-1 text-xs"
                          >
                            <option value="active">សកម្ម</option>
                            <option value="inactive">អសកម្ម</option>
                            <option value="suspended">ផ្អាក</option>
                          </select>
                        </div>
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>
      </section>

      {/* Create / Edit Modal */}
      {showModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">{editingStaff ? "កែប្រែព័ត៌មានបុគ្គលិក" : "បន្ថែមបុគ្គលិកថ្មី"}</h2>
              <button type="button" onClick={() => { setShowModal(false); setFormError(""); }} className="rounded-md p-1 hover:bg-surface">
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
                  <label className="mb-1 block text-xs font-semibold text-muted">នាមខ្លួន</label>
                  <input required value={firstName} onChange={(e) => setFirstName(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">នាមត្រកូល</label>
                  <input required value={lastName} onChange={(e) => setLastName(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">អ៊ីម៉ែល</label>
                <input type="email" required value={email} onChange={(e) => setEmail(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">លេខទូរស័ព្ទ</label>
                  <input value={phone} onChange={(e) => setPhone(e.target.value)} placeholder="012334343" className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">តួនាទី</label>
                  <select value={role} onChange={(e) => setRole(e.target.value as "DRIVER" | "STAFF" | "ADMIN")} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                    <option value="DRIVER">DRIVER (អ្នកបើកបរ)</option>
                    <option value="STAFF">STAFF (បុគ្គលិក)</option>
                    {editingStaff && <option value="ADMIN">ADMIN</option>}
                  </select>
                </div>
              </div>
              {!editingStaff && (
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">លេខសម្ងាត់</label>
                  <input type="password" required value={password} onChange={(e) => setPassword(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
              )}
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">លេខប័ណ្ណបើកបរ</label>
                  <input value={licenseNumber} onChange={(e) => setLicenseNumber(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">ថ្ងៃផុតកំណត់</label>
                  <input type="date" value={licenseExpiry} onChange={(e) => setLicenseExpiry(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
              </div>
              <div className="flex justify-end gap-2 pt-2">
                <button type="button" onClick={() => { setShowModal(false); setFormError(""); }} className="rounded-lg border border-line px-4 py-2 text-sm font-medium">បោះបង់</button>
                <button type="submit" disabled={submitting} className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white disabled:opacity-60">
                  {submitting && <Loader2 className="h-4 w-4 animate-spin" />}
                  រក្សាទុក
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Driver Trip History Modal */}
      {historyDriver && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <div>
                <h2 className="text-lg font-bold text-ink">ប្រវត្តិជើងដំណើរ · {historyDriver.first_name} {historyDriver.last_name}</h2>
                <p className="text-xs text-muted">ជើងដំណើរដែលបានបញ្ចូលក្នុងប្រព័ន្ធ</p>
              </div>
              <button type="button" onClick={() => setHistoryDriver(null)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>
            {historyLoading ? (
              <div className="flex items-center justify-center py-10 text-xs text-muted gap-2">
                <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងទាញយកប្រវត្តិ...
              </div>
            ) : historyTrips.length === 0 ? (
              <p className="py-8 text-center text-xs text-muted">មិនទាន់មានប្រវត្តិជើងដំណើរទេ</p>
            ) : (
              <div className="max-h-72 overflow-y-auto divide-y divide-line rounded-lg border border-line">
                {historyTrips.map((t) => (
                  <div key={t.trip_id} className="flex items-center justify-between px-3 py-2.5 text-sm">
                    <div>
                      <p className="font-semibold">#TRP-{t.trip_id} · Route #{t.route_id}</p>
                      <p className="text-xs text-muted">{formatDateTime(t.departure_datetime).date} {formatDateTime(t.departure_datetime).time}</p>
                    </div>
                    <span className="rounded-full bg-surface px-2.5 py-1 text-xs font-semibold">{t.status}</span>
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
