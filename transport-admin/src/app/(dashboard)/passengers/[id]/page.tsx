"use client";

import { use, useEffect, useState } from "react";
import Link from "next/link";
import { ChevronLeft, Save, X, Loader2, AlertCircle, CheckCircle, User } from "lucide-react";
import PageHero from "@/components/ui/PageHero";
import { getPassengerById, updatePassenger } from "@/services/passengers";
import { getApiErrorMessage } from "@/services/api";
import { formatDateTime, getInitials } from "@/lib/format";
import { useToast } from "@/components/ui/ToastProvider";
import type { ApiPassenger } from "@/types/api";

export default function PassengerDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { toast } = useToast();
  const { id } = use(params);
  const numericId = Number(id.replace("PAX-", ""));

  const [passenger, setPassenger] = useState<ApiPassenger | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [msg, setMsg] = useState<{ type: "ok" | "err"; text: string } | null>(null);

  const [firstName, setFirstName] = useState("");
  const [lastName, setLastName] = useState("");
  const [phone, setPhone] = useState("");
  const [email, setEmail] = useState("");
  const [gender, setGender] = useState("MALE");
  const [nationality, setNationality] = useState("");

  useEffect(() => {
    getPassengerById(numericId)
      .then((found) => {
        if (found) {
          setPassenger(found);
          setFirstName(found.first_name ?? "");
          setLastName(found.last_name ?? "");
          setPhone(found.phone_number ?? "");
          setEmail(found.email ?? "");
          setGender(found.gender ?? "MALE");
          setNationality(found.nationality ?? "");
        } else {
          setMsg({ type: "err", text: "រកមិនឃើញអ្នកដំណើរនេះទេ" });
        }
      })
      .catch((err) => setMsg({ type: "err", text: getApiErrorMessage(err) }))
      .finally(() => setLoading(false));
  }, [numericId]);

  async function handleSave(e: React.FormEvent) {
    e.preventDefault();
    if (!passenger) return;
    setSaving(true);
    setMsg(null);
    try {
      const updated = await updatePassenger(passenger.passenger_id, {
        first_name: firstName.trim(),
        last_name: lastName.trim(),
        phone_number: phone.trim(),
        email: email.trim(),
        gender,
        nationality: nationality.trim(),
      });
      setPassenger(updated);
      const okMsg = "រក្សាទុកព័ត៌មានអ្នកដំណើរដោយជោគជ័យ";
      setMsg({ type: "ok", text: okMsg });
      toast.success(okMsg);
    } catch (err) {
      const errMsg = getApiErrorMessage(err);
      setMsg({ type: "err", text: errMsg });
      toast.error(errMsg);
    } finally {
      setSaving(false);
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center py-20 text-sm text-muted gap-2">
        <Loader2 className="h-5 w-5 animate-spin text-accent" /> កំពុងទាញយកទិន្នន័យ...
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="PASSENGER PROFILE"
        badgeIcon={User}
        title={passenger ? `${passenger.first_name} ${passenger.last_name}`.trim() : "ព័ត៌មានអ្នកដំណើរ"}
        description={passenger ? `អ៊ីម៉ែល: ${passenger.email} · លេខទូរស័ព្ទ: ${passenger.phone_number}` : "ពិនិត្យ និងកែប្រែព័ត៌មានអ្នកដំណើរ"}
        actions={
          <Link
            href="/passengers"
            className="inline-flex items-center gap-1.5 rounded-xl border border-white/20 bg-white/10 px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-white/20"
          >
            <ChevronLeft className="h-4 w-4" />
            ត្រឡប់ទៅបញ្ជីអ្នកដំណើរ
          </Link>
        }
      />

      {msg && (
        <div className={`flex items-center gap-2 rounded-lg border p-3 text-sm ${msg.type === "ok" ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-red-200 bg-red-50 text-red-700"}`}>
          {msg.type === "ok" ? <CheckCircle className="h-4 w-4 shrink-0" /> : <AlertCircle className="h-4 w-4 shrink-0" />}
          <span>{msg.text}</span>
        </div>
      )}

      {passenger && (
        <div className="grid gap-6 lg:grid-cols-[300px_1fr]">
          {/* Left profile card */}
          <div className="space-y-4">
            <div className="rounded-xl border border-line bg-white p-6 text-center shadow-sm">
              <div className="mx-auto flex h-20 w-20 items-center justify-center rounded-full bg-accent text-2xl font-bold text-white">
                {getInitials(passenger.first_name, passenger.last_name)}
              </div>
              <h2 className="mt-4 text-lg font-bold text-ink">
                {passenger.first_name} {passenger.last_name}
              </h2>
              <p className="text-sm text-muted">{passenger.email}</p>
            </div>

            <div className="rounded-xl border border-line bg-white p-5 shadow-sm space-y-2 text-xs text-muted">
              <div className="flex justify-between">
                <span>លេខអត្តសញ្ញាណ:</span>
                <span className="text-ink font-semibold">#PAX-{passenger.passenger_id}</span>
              </div>
              <div className="flex justify-between">
                <span>ថ្ងៃចុះឈ្មោះ:</span>
                <span className="text-ink font-medium">{formatDateTime(passenger.created_at).date}</span>
              </div>
              <div className="flex justify-between">
                <span>ចូលចុងក្រោយ:</span>
                <span className="text-ink font-medium">{formatDateTime(passenger.last_login_at).date}</span>
              </div>
              <div className="flex justify-between">
                <span>ស្ថានភាព:</span>
                <span className={`font-semibold ${passenger.status === "active" ? "text-emerald-600" : "text-orange-600"}`}>
                  {passenger.status === "active" ? "សកម្ម" : passenger.status}
                </span>
              </div>
            </div>
          </div>

          {/* Right detail form */}
          <form onSubmit={handleSave} className="rounded-xl border border-line bg-white p-6 shadow-sm">
            <h3 className="font-bold text-base text-ink">កែប្រែព័ត៌មានអ្នកដំណើរ</h3>
            <p className="mt-1 text-xs text-muted mb-6">ធ្វើបច្ចុប្បន្នភាពព័ត៌មានអ្នកដំណើរ និងព័ត៌មានផ្ទាល់ខ្លួន</p>

            <div className="grid gap-4 sm:grid-cols-2">
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">នាមខ្លួន</label>
                <input
                  value={firstName}
                  onChange={(e) => setFirstName(e.target.value)}
                  className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">នាមត្រកូល</label>
                <input
                  value={lastName}
                  onChange={(e) => setLastName(e.target.value)}
                  className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">លេខទូរស័ព្ទ</label>
                <input
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                  className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">អ៊ីម៉ែល</label>
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">ភេទ</label>
                <select
                  value={gender}
                  onChange={(e) => setGender(e.target.value)}
                  className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent"
                >
                  <option value="MALE">ប្រុស</option>
                  <option value="FEMALE">ស្រី</option>
                  <option value="OTHER">ផ្សេងៗ</option>
                </select>
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">សញ្ជាតិ</label>
                <input
                  value={nationality}
                  onChange={(e) => setNationality(e.target.value)}
                  className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent"
                />
              </div>
            </div>

            <div className="mt-6 flex justify-end gap-3">
              <Link
                href="/passengers"
                className="inline-flex items-center gap-2 rounded-lg border border-line px-4 py-2 text-sm font-medium hover:bg-surface transition-colors"
              >
                <X className="h-4 w-4" />
                ត្រឡប់
              </Link>
              <button
                type="submit"
                disabled={saving}
                className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors disabled:opacity-60"
              >
                {saving ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}
                រក្សាទុកការផ្លាស់ប្តូរ
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
}
