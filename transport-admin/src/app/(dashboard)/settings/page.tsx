"use client";

import { useEffect, useState } from "react";
import { Save, Globe, Shield, Database, CreditCard, Loader2, CheckCircle, AlertCircle, Lock, Sun, Moon } from "lucide-react";
import PageHero from "@/components/ui/PageHero";
import { useTheme } from "@/components/ui/ThemeProvider";
import { changePassword } from "@/services/auth";
import { getPaymentMethods, getPermissions, getRolePermissions, getRoles, updateRolePermissions } from "@/services/system";
import { getApiErrorMessage } from "@/services/api";
import { useToast } from "@/components/ui/ToastProvider";
import type { ApiPaymentMethod, ApiPermission, ApiRole } from "@/types/api";

const TABS = [
  { id: "roles", label: "តួនាទី & សិទ្ធិ", icon: Shield },
  { id: "security", label: "សុវត្ថិភាព", icon: Lock },
  { id: "payments", label: "វិធីទូទាត់", icon: CreditCard },
  { id: "general", label: "ទូទៅ", icon: Globe },
  { id: "system", label: "ប្រព័ន្ធ", icon: Database },
];

export default function SettingsPage() {
  const { toast } = useToast();
  const { theme, setTheme } = useTheme();
  const [tab, setTab] = useState("roles");
  const [roles, setRoles] = useState<ApiRole[]>([]);
  const [permissions, setPermissions] = useState<ApiPermission[]>([]);
  const [selectedRoleId, setSelectedRoleId] = useState<number | null>(null);
  const [assignedIds, setAssignedIds] = useState<number[]>([]);
  const [paymentMethods, setPaymentMethods] = useState<ApiPaymentMethod[]>([]);
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [msg, setMsg] = useState<{ type: "ok" | "err"; text: string } | null>(null);

  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");

  useEffect(() => {
    setLoading(true);
    Promise.allSettled([getRoles(), getPermissions(), getPaymentMethods()])
      .then(([rRes, pRes, pmRes]) => {
        if (rRes.status === "fulfilled") {
          setRoles(Array.isArray(rRes.value) ? rRes.value : []);
          if (Array.isArray(rRes.value) && rRes.value[0]) setSelectedRoleId(rRes.value[0].role_id);
        }
        if (pRes.status === "fulfilled") setPermissions(Array.isArray(pRes.value) ? pRes.value : []);
        if (pmRes.status === "fulfilled") setPaymentMethods(Array.isArray(pmRes.value) ? pmRes.value : []);
      })
      .finally(() => setLoading(false));
  }, []);

  useEffect(() => {
    if (!selectedRoleId) return;
    getRolePermissions(selectedRoleId)
      .then((list) => setAssignedIds(list.map((p) => p.permission_id)))
      .catch((err) => setMsg({ type: "err", text: getApiErrorMessage(err) }));
  }, [selectedRoleId]);

  function togglePermission(id: number) {
    setAssignedIds((prev) => (prev.includes(id) ? prev.filter((p) => p !== id) : [...prev, id]));
  }

  async function handleSavePermissions() {
    if (!selectedRoleId) return;
    setSaving(true);
    setMsg(null);
    try {
      await updateRolePermissions(selectedRoleId, assignedIds);
      const okMsg = "រក្សាទុកសិទ្ធិតួនាទីដោយជោគជ័យ";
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

  async function handleChangePassword(e: React.FormEvent) {
    e.preventDefault();
    setMsg(null);
    if (newPassword !== confirmPassword) {
      const errMsg = "លេខសម្ងាត់ថ្មី និងការបញ្ជាក់មិនដូចគ្នាទេ";
      setMsg({ type: "err", text: errMsg });
      toast.warning(errMsg);
      return;
    }
    setSaving(true);
    try {
      await changePassword({ current_password: currentPassword, new_password: newPassword });
      setCurrentPassword("");
      setNewPassword("");
      setConfirmPassword("");
      const okMsg = "ផ្លាស់ប្តូរលេខសម្ងាត់ដោយជោគជ័យ";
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

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="SYSTEM SETTINGS & RBAC"
        badgeIcon={Shield}
        title="ការកំណត់ប្រព័ន្ធ និងសិទ្ធិតួនាទី"
        description="កំណត់សិទ្ធិប្រើប្រាស់តាមតួនាទី ផ្លាស់ប្តូរលេខសម្ងាត់ ពិនិត្យវិធីទូទាត់ និងជ្រើសរើសផ្ទាំងពណ៌ភ្លឺ/ងងឹត។"
        metrics={[
          { label: "តួនាទីសរុប", value: roles.length, sublabel: `${permissions.length} សិទ្ធិ`, icon: Shield, tone: "blue" },
          { label: "វិធីទូទាត់", value: paymentMethods.length, sublabel: "គាំទ្រ API", icon: CreditCard, tone: "emerald" },
        ]}
      />

      {msg && (
        <div className={`flex items-center gap-2 rounded-lg border p-3 text-sm ${msg.type === "ok" ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-red-200 bg-red-50 text-red-700"}`}>
          {msg.type === "ok" ? <CheckCircle className="h-4 w-4 shrink-0" /> : <AlertCircle className="h-4 w-4 shrink-0" />}
          <span>{msg.text}</span>
        </div>
      )}

      <div className="grid gap-6 lg:grid-cols-[220px_1fr]">
        {/* Sidebar tabs */}
        <nav className="space-y-1 rounded-xl border border-line bg-white p-3 shadow-sm h-fit">
          {TABS.map((t) => (
            <button
              key={t.id}
              type="button"
              onClick={() => setTab(t.id)}
              className={`flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-sm transition-colors text-left ${tab === t.id ? "bg-accent text-white font-semibold" : "text-muted hover:bg-surface hover:text-ink"}`}
            >
              <t.icon className="h-4 w-4 shrink-0" />
              {t.label}
            </button>
          ))}
        </nav>

        {/* Content */}
        <div className="space-y-4">
          {tab === "roles" && (
            <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
              <div className="flex flex-wrap items-center justify-between gap-3 mb-5">
                <div>
                  <h2 className="font-bold">តួនាទី និងសិទ្ធិប្រើប្រាស់</h2>
                  <p className="text-xs text-muted">ជ្រើសរើសតួនាទី ដើម្បីកំណត់សិទ្ធិម៉ូឌុលនីមួយៗ</p>
                </div>
                <select
                  value={selectedRoleId ?? ""}
                  onChange={(e) => setSelectedRoleId(Number(e.target.value))}
                  className="rounded-lg border border-line px-3 py-2 text-sm font-semibold"
                >
                  {roles.map((r) => (
                    <option key={r.role_id} value={r.role_id}>
                      {r.role_name}
                    </option>
                  ))}
                </select>
              </div>

              {loading ? (
                <div className="flex items-center justify-center py-10 text-xs text-muted gap-2">
                  <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងទាញយកសិទ្ធិ...
                </div>
              ) : (
                <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
                  {permissions.map((perm) => {
                    const checked = assignedIds.includes(perm.permission_id);
                    return (
                      <label
                        key={perm.permission_id}
                        className={`flex items-start gap-2.5 rounded-lg border p-3 text-xs cursor-pointer transition-colors ${checked ? "border-accent bg-orange-50/50" : "border-line hover:bg-surface"}`}
                      >
                        <input
                          type="checkbox"
                          checked={checked}
                          onChange={() => togglePermission(perm.permission_id)}
                          className="mt-0.5 accent-accent"
                        />
                        <div>
                          <p className="font-semibold text-ink">{perm.permission_name}</p>
                          <p className="text-[11px] text-muted">{perm.module} · {perm.action}</p>
                        </div>
                      </label>
                    );
                  })}
                </div>
              )}

              <div className="mt-5 flex justify-end">
                <button
                  type="button"
                  disabled={saving || !selectedRoleId}
                  onClick={handleSavePermissions}
                  className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors disabled:opacity-60"
                >
                  {saving ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}
                  រក្សាទុកសិទ្ធិ
                </button>
              </div>
            </section>
          )}

          {tab === "security" && (
            <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
              <h2 className="font-bold mb-1">ផ្លាស់ប្តូរលេខសម្ងាត់</h2>
              <p className="text-xs text-muted mb-5">ការពារគណនី និងធ្វើបច្ចុប្បន្នភាពលេខសម្ងាត់របស់អ្នក</p>
              <form onSubmit={handleChangePassword} className="space-y-4 max-w-md">
                <div>
                  <label className="block text-xs font-semibold text-muted mb-1.5">លេខសម្ងាត់បច្ចុប្បន្ន</label>
                  <input
                    type="password"
                    required
                    value={currentPassword}
                    onChange={(e) => setCurrentPassword(e.target.value)}
                    placeholder="••••••••"
                    className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted mb-1.5">លេខសម្ងាត់ថ្មី</label>
                  <input
                    type="password"
                    required
                    value={newPassword}
                    onChange={(e) => setNewPassword(e.target.value)}
                    placeholder="••••••••"
                    className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-muted mb-1.5">បញ្ជាក់លេខសម្ងាត់ថ្មី</label>
                  <input
                    type="password"
                    required
                    value={confirmPassword}
                    onChange={(e) => setConfirmPassword(e.target.value)}
                    placeholder="••••••••"
                    className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent"
                  />
                </div>
                <div className="pt-2 flex justify-end">
                  <button
                    type="submit"
                    disabled={saving}
                    className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors disabled:opacity-60"
                  >
                    {saving ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}
                    ផ្លាស់ប្តូរលេខសម្ងាត់
                  </button>
                </div>
              </form>
            </section>
          )}

          {tab === "payments" && (
            <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
              <h2 className="font-bold mb-1">វិធីសាស្ត្រទូទាត់</h2>
              <p className="text-xs text-muted mb-5">បញ្ជីវិធីទូទាត់ដែលគាំទ្រដោយប្រព័ន្ធ API</p>
              <div className="grid gap-3 sm:grid-cols-2">
                {paymentMethods.map((pm) => (
                  <div key={pm.payment_method_id} className="flex items-center justify-between rounded-lg border border-line p-4">
                    <div>
                      <p className="font-semibold text-sm">{pm.name}</p>
                      <p className="text-xs font-mono text-muted">{pm.code}</p>
                    </div>
                    <span className={`rounded-full px-2.5 py-1 text-xs font-semibold ${pm.is_active ? "bg-emerald-50 text-emerald-700" : "bg-slate-100 text-muted"}`}>
                      {pm.is_active ? "សកម្ម" : "អសកម្ម"}
                    </span>
                  </div>
                ))}
              </div>
            </section>
          )}

          {tab === "general" && (
            <>
              <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
                <h2 className="font-bold mb-1">រូបរាងផ្ទាំងគ្រប់គ្រង (Theme)</h2>
                <p className="text-xs text-muted mb-4">ជ្រើសរើសផ្ទាំងពណ៌ភ្លឺ ឬងងឹតតាមចំណង់ចំណូលចិត្ត</p>
                <div className="grid gap-3 sm:grid-cols-2 max-w-md">
                  <button
                    type="button"
                    onClick={() => {
                      setTheme("light");
                      toast.info("បានប្តូរទៅផ្ទាំងភ្លឺ (Light Mode)");
                    }}
                    className={`flex items-center gap-3 rounded-xl border p-4 text-left transition-colors ${theme === "light" ? "border-accent bg-orange-50/50" : "border-line hover:bg-surface"}`}
                  >
                    <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-amber-50 text-amber-500">
                      <Sun className="h-5 w-5" />
                    </span>
                    <div>
                      <p className="text-sm font-semibold text-ink">ផ្ទាំងភ្លឺ (Light)</p>
                      <p className="text-xs text-muted">ពណ៌សភ្លឺច្បាស់</p>
                    </div>
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setTheme("dark");
                      toast.info("បានប្តូរទៅផ្ទាំងងងឹត (Dark Mode)");
                    }}
                    className={`flex items-center gap-3 rounded-xl border p-4 text-left transition-colors ${theme === "dark" ? "border-accent bg-orange-50/50" : "border-line hover:bg-surface"}`}
                  >
                    <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-slate-100 text-ink">
                      <Moon className="h-5 w-5" />
                    </span>
                    <div>
                      <p className="text-sm font-semibold text-ink">ផ្ទាំងងងឹត (Dark)</p>
                      <p className="text-xs text-muted">ស្រួលភ្នែកពេលយប់</p>
                    </div>
                  </button>
                </div>
              </section>

              <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
                <div className="flex items-center gap-3 mb-5">
                  <img
                    src="/logo.jpg"
                    alt="CamRide logo"
                    className="h-10 w-10 rounded-lg object-cover border border-line"
                  />
                  <div>
                    <h2 className="font-bold">ព័ត៌មានក្រុមហ៊ុន</h2>
                    <p className="text-xs text-muted">ការកំណត់ព័ត៌មានមូលដ្ឋាន</p>
                  </div>
                </div>
                <div className="grid gap-4 sm:grid-cols-2">
                  {[
                    { label: "ឈ្មោះក្រុមហ៊ុន", value: "CamRide" },
                    { label: "ប្រភេទអាជីវកម្ម", value: "ក្រុមហ៊ុនដឹកជញ្ជូន" },
                    { label: "ទីក្រុង", value: "ភ្នំពេញ, កម្ពុជា" },
                    { label: "ភាសា / រូបិយប័ណ្ណ", value: "ភាសាខ្មែរ · USD" },
                  ].map((f) => (
                    <div key={f.label}>
                      <label className="block text-xs font-semibold text-muted mb-1.5">{f.label}</label>
                      <input defaultValue={f.value} className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent" />
                    </div>
                  ))}
                </div>
              </section>
            </>
          )}

          {tab === "system" && (
            <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
              <h2 className="font-bold mb-1">ព័ត៌មានប្រព័ន្ធ</h2>
              <p className="text-xs text-muted mb-5">ស្ថានភាព និងការភ្ជាប់ API</p>
              <div className="grid gap-3 sm:grid-cols-2">
                {[
                  { label: "កំណែប្រព័ន្ធ", value: "CamRide Admin v2.1.0" },
                  { label: "API Endpoint", value: "transport-api-rnn3.onrender.com" },
                  { label: "ក្របខ័ណ្ឌ", value: "Next.js 16 / React 19" },
                  { label: "ស្ថានភាព API", value: "🟢 បានភ្ជាប់" },
                ].map((f) => (
                  <div key={f.label} className="rounded-lg border border-line p-4">
                    <p className="text-xs text-muted mb-1">{f.label}</p>
                    <p className="font-semibold text-sm">{f.value}</p>
                  </div>
                ))}
              </div>
            </section>
          )}
        </div>
      </div>
    </div>
  );
}
