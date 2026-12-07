"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { Users, UserCheck, UserX, UserPlus, Plus, RefreshCw, AlertCircle, Loader2, X, ChevronLeft, ChevronRight } from "lucide-react";
import PageHero from "@/components/ui/PageHero";
import PassengerTable from "@/components/passengers/PassengerTable";
import { createPassenger, deletePassenger, getPassengers } from "@/services/passengers";
import { getApiErrorMessage } from "@/services/api";
import { useToast } from "@/components/ui/ToastProvider";
import type { ApiPassenger } from "@/types/api";

const PAGE_SIZE = 20;

export default function PassengersPage() {
  const { toast } = useToast();
  const [passengers, setPassengers] = useState<ApiPassenger[]>([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [showModal, setShowModal] = useState(false);
  const [submitting, setSubmitting] = useState(false);

  const [firstName, setFirstName] = useState("");
  const [lastName, setLastName] = useState("");
  const [email, setEmail] = useState("");
  const [phone, setPhone] = useState("");
  const [password, setPassword] = useState("");
  const [gender, setGender] = useState<"MALE" | "FEMALE" | "OTHER">("MALE");
  const [nationality, setNationality] = useState("Cambodian");

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const res = await getPassengers({ page, per_page: PAGE_SIZE });
      setPassengers(res.data);
      setTotal(res.meta?.total ?? res.data.length);
      setTotalPages(Math.max(1, res.meta?.total_pages ?? 1));
    } catch (err) {
      setError(getApiErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, [page]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  async function handleCreate(e: React.FormEvent) {
    e.preventDefault();
    setSubmitting(true);
    setError("");
    try {
      await createPassenger({
        first_name: firstName.trim(),
        last_name: lastName.trim(),
        email: email.trim(),
        phone_number: phone.trim(),
        password,
        gender,
        nationality: nationality.trim() || "Cambodian",
      });
      setShowModal(false);
      setFirstName("");
      setLastName("");
      setEmail("");
      setPhone("");
      setPassword("");
      toast.success("បន្ថែមអ្នកដំណើរថ្មីដោយជោគជ័យ");
      await loadData();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    } finally {
      setSubmitting(false);
    }
  }

  async function handleDelete(id: number) {
    setError("");
    try {
      await deletePassenger(id);
      toast.success("បានលុបអ្នកដំណើរដោយជោគជ័យ");
      await loadData();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    }
  }

  const statCards = useMemo(() => {
    const active = passengers.filter((p) => p.status === "active").length;
    const inactive = passengers.filter((p) => p.status !== "active").length;
    const activePct = passengers.length ? ((active / passengers.length) * 100).toFixed(1) : "0";
    const inactivePct = passengers.length ? ((inactive / passengers.length) * 100).toFixed(1) : "0";

    return [
      {
        label: "អ្នកដំណើរសរុប",
        value: total.toLocaleString("en-US"),
        note: "គណនីក្នុងប្រព័ន្ធ",
        tone: "positive" as const,
        icon: Users,
        iconClass: "bg-orange-50 text-accent",
      },
      {
        label: "គណនីសកម្ម",
        value: active.toLocaleString("en-US"),
        note: `${activePct}% ក្នុងទំព័រនេះ`,
        tone: "positive" as const,
        icon: UserCheck,
        iconClass: "bg-emerald-50 text-emerald-600",
      },
      {
        label: "អសកម្ម / ផ្អាក",
        value: inactive.toLocaleString("en-US"),
        note: `${inactivePct}% ក្នុងទំព័រនេះ`,
        tone: "neutral" as const,
        icon: UserX,
        iconClass: "bg-orange-50 text-orange-500",
      },
      {
        label: "ទំព័របច្ចុប្បន្ន",
        value: `${page} / ${totalPages}`,
        note: `${passengers.length} នាក់ក្នុងទំព័រនេះ`,
        tone: "positive" as const,
        icon: UserPlus,
        iconClass: "bg-blue-50 text-blue-600",
      },
    ];
  }, [passengers, total, page, totalPages]);

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="PASSENGERS DIRECTORY"
        badgeIcon={Users}
        title="ការគ្រប់គ្រងអ្នកដំណើរ"
        description="គ្រប់គ្រងគណនីអ្នកដំណើរ ស្វែងរកព័ត៌មានលម្អិត និងតាមដានស្ថានភាពគណនីក្នុងប្រព័ន្ធ។"
        actions={
          <>
            <button
              type="button"
              onClick={() => setShowModal(true)}
              className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
            >
              <Plus className="h-4 w-4" /> បន្ថែមអ្នកដំណើរ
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
          { label: "អ្នកដំណើរសរុប", value: total.toLocaleString("en-US"), sublabel: "គណនីក្នុងប្រព័ន្ធ", icon: Users, tone: "blue" },
          {
            label: "គណនីសកម្ម",
            value: passengers.filter((p) => p.status === "active").length,
            sublabel: `ទំព័រ ${page}/${totalPages}`,
            icon: UserCheck,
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

      {/* Stat cards */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {statCards.map((card) => (
          <div key={card.label} className="rounded-xl border border-line bg-white p-4 shadow-sm">
            <div className="flex items-start justify-between gap-2">
              <p className="text-xs text-muted">{card.label}</p>
              <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${card.iconClass}`}>
                <card.icon className="h-4 w-4" />
              </span>
            </div>
            <p className="mt-3 text-2xl font-bold">{card.value}</p>
            <p className={`mt-1 text-xs font-medium ${card.tone === "positive" ? "text-emerald-600" : "text-muted"}`}>
              {card.note}
            </p>
          </div>
        ))}
      </div>

      <PassengerTable passengers={passengers} total={total} loading={loading} onDelete={handleDelete} />

      {totalPages > 1 && (
        <div className="flex items-center justify-end gap-2 text-xs text-muted">
          <span>ទំព័រ {page} នៃ {totalPages}</span>
          <button
            type="button"
            disabled={page <= 1}
            onClick={() => setPage((p) => Math.max(1, p - 1))}
            className="rounded-md border border-line bg-white p-1.5 disabled:opacity-40"
          >
            <ChevronLeft className="h-4 w-4" />
          </button>
          <button
            type="button"
            disabled={page >= totalPages}
            onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
            className="rounded-md border border-line bg-white p-1.5 disabled:opacity-40"
          >
            <ChevronRight className="h-4 w-4" />
          </button>
        </div>
      )}

      {showModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">បន្ថែមអ្នកដំណើរ</h2>
              <button type="button" onClick={() => setShowModal(false)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>
            <form onSubmit={handleCreate} className="space-y-3">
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
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">លេខទូរស័ព្ទ</label>
                <input required value={phone} onChange={(e) => setPhone(e.target.value)} placeholder="+855..." className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              </div>
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">លេខសម្ងាត់</label>
                <input type="password" required value={password} onChange={(e) => setPassword(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">ភេទ</label>
                  <select value={gender} onChange={(e) => setGender(e.target.value as "MALE" | "FEMALE" | "OTHER")} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                    <option value="MALE">ប្រុស</option>
                    <option value="FEMALE">ស្រី</option>
                    <option value="OTHER">ផ្សេងៗ</option>
                  </select>
                </div>
                <div>
                  <label className="mb-1 block text-xs font-semibold text-muted">សញ្ជាតិ</label>
                  <input value={nationality} onChange={(e) => setNationality(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm" />
                </div>
              </div>
              <div className="flex justify-end gap-2 pt-2">
                <button type="button" onClick={() => setShowModal(false)} className="rounded-lg border border-line px-4 py-2 text-sm font-medium">បោះបង់</button>
                <button type="submit" disabled={submitting} className="inline-flex items-center gap-2 rounded-lg bg-emerald-600 px-4 py-2 text-sm font-semibold text-white disabled:opacity-60">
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
