"use client";

import { useEffect, useState } from "react";
import {
  Save,
  Globe,
  Shield,
  Database,
  CreditCard,
  Loader2,
  CheckCircle,
  AlertCircle,
  Lock,
  Sun,
  Moon,
  Settings,
} from "lucide-react";
import PageTopBar from "@/components/ui/PageTopBar";
import KpiGrid, { type KpiItem } from "@/components/ui/KpiGrid";
import DataCard from "@/components/ui/DataCard";
import { ui } from "@/components/ui/uiClasses";
import { useTheme } from "@/components/ui/ThemeProvider";
import { changePassword } from "@/services/auth";
import {
  getPaymentMethods,
  getPermissions,
  getRolePermissions,
  getRoles,
  updateRolePermissions,
} from "@/services/system";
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
  const [msg, setMsg] = useState<{ type: "ok" | "err"; text: string } | null>(
    null
  );

  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");

  useEffect(() => {
    setLoading(true);
    Promise.allSettled([getRoles(), getPermissions(), getPaymentMethods()])
      .then(([rRes, pRes, pmRes]) => {
        if (rRes.status === "fulfilled") {
          setRoles(Array.isArray(rRes.value) ? rRes.value : []);
          if (Array.isArray(rRes.value) && rRes.value[0])
            setSelectedRoleId(rRes.value[0].role_id);
        }
        if (pRes.status === "fulfilled")
          setPermissions(Array.isArray(pRes.value) ? pRes.value : []);
        if (pmRes.status === "fulfilled")
          setPaymentMethods(Array.isArray(pmRes.value) ? pmRes.value : []);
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
    setAssignedIds((prev) =>
      prev.includes(id) ? prev.filter((p) => p !== id) : [...prev, id]
    );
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
      await changePassword({
        current_password: currentPassword,
        new_password: newPassword,
      });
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

  const kpiItems: KpiItem[] = [
    {
      id: "roles",
      label: "តួនាទីសរុប",
      value: roles.length,
      note: "តួនាទីក្នុងប្រព័ន្ធ",
      icon: Shield,
      tone: "accent",
      featured: true,
    },
    {
      id: "perms",
      label: "សិទ្ធិប្រើប្រាស់",
      value: permissions.length,
      note: `${assignedIds.length} បានផ្តល់ឱ្យតួនាទីនេះ`,
      icon: Lock,
      tone: "blue",
    },
    {
      id: "payments",
      label: "វិធីទូទាត់",
      value: paymentMethods.length,
      note: `${paymentMethods.filter((pm) => pm.is_active).length} កំពុងសកម្ម`,
      icon: CreditCard,
      tone: "emerald",
    },
    {
      id: "theme",
      label: "រូបរាងបច្ចុប្បន្ន",
      value: theme === "dark" ? "ងងឹត (Dark)" : "ភ្លឺ (Light)",
      note: "Theme Mode",
      icon: theme === "dark" ? Moon : Sun,
      tone: "violet",
    },
  ];

  return (
    <div className={ui.page}>
      <PageTopBar
        icon={Settings}
        title="ការកំណត់ប្រព័ន្ធ និងសិទ្ធិតួនាទី"
        description="កំណត់សិទ្ធិប្រើប្រាស់តាមតួនាទី ផ្លាស់ប្តូរលេខសម្ងាត់ ពិនិត្យវិធីទូទាត់ និងជ្រើសរើសផ្ទាំងពណ៌ភ្លឺ/ងងឹត។"
      />

      <KpiGrid items={kpiItems} loading={loading && roles.length === 0} />

      {msg && (
        <div
          className={`flex items-center gap-2 rounded-2xl border px-4 py-3 text-sm ${
            msg.type === "ok"
              ? "border-emerald-200 bg-emerald-50 text-emerald-700"
              : "border-red-200 bg-red-50 text-red-700"
          }`}
        >
          {msg.type === "ok" ? (
            <CheckCircle className="h-4 w-4 shrink-0" />
          ) : (
            <AlertCircle className="h-4 w-4 shrink-0" />
          )}
          <span>{msg.text}</span>
        </div>
      )}

      <div className="grid gap-5 lg:grid-cols-[230px_1fr]">
        <DataCard className="h-fit" bodyClassName="space-y-1 p-2.5">
          {TABS.map((t) => (
            <button
              key={t.id}
              type="button"
              onClick={() => setTab(t.id)}
              className={`flex w-full items-center gap-3 rounded-xl px-3.5 py-2.5 text-left text-xs font-semibold transition-colors sm:text-sm ${
                tab === t.id
                  ? "bg-accent text-white shadow-sm"
                  : "text-muted hover:bg-surface hover:text-ink"
              }`}
            >
              <t.icon className="h-4 w-4 shrink-0" />
              {t.label}
            </button>
          ))}
        </DataCard>

        <div className="space-y-4">
          {tab === "roles" && (
            <DataCard
              title="តួនាទី និងសិទ្ធិប្រើប្រាស់"
              subtitle="ជ្រើសរើសតួនាទី ដើម្បីកំណត់សិទ្ធិម៉ូឌុលនីមួយៗ"
              headerRight={
                <select
                  value={selectedRoleId ?? ""}
                  onChange={(e) => setSelectedRoleId(Number(e.target.value))}
                  className={`${ui.select} font-semibold`}
                >
                  {roles.map((r) => (
                    <option key={r.role_id} value={r.role_id}>
                      {r.role_name}
                    </option>
                  ))}
                </select>
              }
              bodyClassName="p-5"
            >
              {loading ? (
                <div className="flex items-center justify-center gap-2 py-10 text-xs text-muted">
                  <Loader2 className="h-4 w-4 animate-spin text-accent" />
                  កំពុងទាញយកសិទ្ធិ...
                </div>
              ) : (
                <div className="grid gap-2.5 sm:grid-cols-2 lg:grid-cols-3">
                  {permissions.map((perm) => {
                    const checked = assignedIds.includes(perm.permission_id);
                    return (
                      <label
                        key={perm.permission_id}
                        className={`flex cursor-pointer items-start gap-2.5 rounded-xl border p-3 text-xs transition-colors ${
                          checked
                            ? "border-accent bg-orange-50/50"
                            : "border-line hover:bg-surface"
                        }`}
                      >
                        <input
                          type="checkbox"
                          checked={checked}
                          onChange={() => togglePermission(perm.permission_id)}
                          className="mt-0.5 accent-accent"
                        />
                        <div>
                          <p className="font-semibold text-ink">
                            {perm.permission_name}
                          </p>
                          <p className="text-[11px] text-muted">
                            {perm.module} · {perm.action}
                          </p>
                        </div>
                      </label>
                    );
                  })}
                </div>
              )}

              <div className="mt-5 flex justify-end border-t border-line pt-4">
                <button
                  type="button"
                  disabled={saving || !selectedRoleId}
                  onClick={handleSavePermissions}
                  className={ui.primaryBtn}
                >
                  {saving ? (
                    <Loader2 className="h-4 w-4 animate-spin" />
                  ) : (
                    <Save className="h-4 w-4" />
                  )}
                  រក្សាទុកសិទ្ធិ
                </button>
              </div>
            </DataCard>
          )}

          {tab === "security" && (
            <DataCard
              title="ផ្លាស់ប្តូរលេខសម្ងាត់"
              subtitle="ការពារគណនី និងធ្វើបច្ចុប្បន្នភាពលេខសម្ងាត់របស់អ្នក"
              bodyClassName="p-5"
            >
              <form
                onSubmit={handleChangePassword}
                className="max-w-md space-y-4"
              >
                <div>
                  <label className={ui.label}>លេខសម្ងាត់បច្ចុប្បន្ន</label>
                  <input
                    type="password"
                    required
                    value={currentPassword}
                    onChange={(e) => setCurrentPassword(e.target.value)}
                    placeholder="••••••••"
                    className={ui.input}
                  />
                </div>
                <div>
                  <label className={ui.label}>លេខសម្ងាត់ថ្មី</label>
                  <input
                    type="password"
                    required
                    value={newPassword}
                    onChange={(e) => setNewPassword(e.target.value)}
                    placeholder="••••••••"
                    className={ui.input}
                  />
                </div>
                <div>
                  <label className={ui.label}>បញ្ជាក់លេខសម្ងាត់ថ្មី</label>
                  <input
                    type="password"
                    required
                    value={confirmPassword}
                    onChange={(e) => setConfirmPassword(e.target.value)}
                    placeholder="••••••••"
                    className={ui.input}
                  />
                </div>
                <div className="flex justify-end pt-2">
                  <button
                    type="submit"
                    disabled={saving}
                    className={ui.primaryBtn}
                  >
                    {saving ? (
                      <Loader2 className="h-4 w-4 animate-spin" />
                    ) : (
                      <Save className="h-4 w-4" />
                    )}
                    ផ្លាស់ប្តូរលេខសម្ងាត់
                  </button>
                </div>
              </form>
            </DataCard>
          )}

          {tab === "payments" && (
            <DataCard
              title="វិធីសាស្ត្រទូទាត់"
              subtitle="បញ្ជីវិធីទូទាត់ដែលគាំទ្រដោយប្រព័ន្ធ API"
              bodyClassName="p-5"
            >
              <div className="grid gap-3 sm:grid-cols-2">
                {paymentMethods.map((pm) => (
                  <div
                    key={pm.payment_method_id}
                    className="flex items-center justify-between rounded-xl border border-line p-4"
                  >
                    <div>
                      <p className="text-sm font-semibold text-ink">
                        {pm.name}
                      </p>
                      <p className="font-mono text-xs text-muted">{pm.code}</p>
                    </div>
                    <span
                      className={`rounded-full px-2.5 py-1 text-xs font-semibold ${
                        pm.is_active
                          ? "bg-emerald-50 text-emerald-700"
                          : "bg-slate-100 text-muted"
                      }`}
                    >
                      {pm.is_active ? "សកម្ម" : "អសកម្ម"}
                    </span>
                  </div>
                ))}
              </div>
            </DataCard>
          )}

          {tab === "general" && (
            <>
              <DataCard
                title="រូបរាងផ្ទាំងគ្រប់គ្រង (Theme)"
                subtitle="ជ្រើសរើសផ្ទាំងពណ៌ភ្លឺ ឬងងឹតតាមចំណង់ចំណូលចិត្ត"
                bodyClassName="p-5"
              >
                <div className="grid max-w-md gap-3 sm:grid-cols-2">
                  <button
                    type="button"
                    onClick={() => {
                      setTheme("light");
                      toast.info("បានប្តូរទៅផ្ទាំងភ្លឺ (Light Mode)");
                    }}
                    className={`flex items-center gap-3 rounded-xl border p-4 text-left transition-colors ${
                      theme === "light"
                        ? "border-accent bg-orange-50/50"
                        : "border-line hover:bg-surface"
                    }`}
                  >
                    <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-amber-50 text-amber-500">
                      <Sun className="h-5 w-5" />
                    </span>
                    <div>
                      <p className="text-sm font-semibold text-ink">
                        ផ្ទាំងភ្លឺ (Light)
                      </p>
                      <p className="text-xs text-muted">ពណ៌សភ្លឺច្បាស់</p>
                    </div>
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setTheme("dark");
                      toast.info("បានប្តូរទៅផ្ទាំងងងឹត (Dark Mode)");
                    }}
                    className={`flex items-center gap-3 rounded-xl border p-4 text-left transition-colors ${
                      theme === "dark"
                        ? "border-accent bg-orange-50/50"
                        : "border-line hover:bg-surface"
                    }`}
                  >
                    <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-slate-100 text-ink">
                      <Moon className="h-5 w-5" />
                    </span>
                    <div>
                      <p className="text-sm font-semibold text-ink">
                        ផ្ទាំងងងឹត (Dark)
                      </p>
                      <p className="text-xs text-muted">ស្រួលភ្នែកពេលយប់</p>
                    </div>
                  </button>
                </div>
              </DataCard>

              <DataCard
                title="ព័ត៌មានក្រុមហ៊ុន"
                subtitle="ការកំណត់ព័ត៌មានមូលដ្ឋាន"
                bodyClassName="p-5"
              >
                <div className="grid gap-4 sm:grid-cols-2">
                  {[
                    { label: "ឈ្មោះក្រុមហ៊ុន", value: "CamRide" },
                    {
                      label: "ប្រភេទអាជីវកម្ម",
                      value: "ក្រុមហ៊ុនដឹកជញ្ជូន",
                    },
                    { label: "ទីក្រុង", value: "ភ្នំពេញ, កម្ពុជា" },
                    {
                      label: "ភាសា / រូបិយប័ណ្ណ",
                      value: "ភាសាខ្មែរ · USD",
                    },
                  ].map((f) => (
                    <div key={f.label}>
                      <label className={ui.label}>{f.label}</label>
                      <input defaultValue={f.value} className={ui.input} />
                    </div>
                  ))}
                </div>
              </DataCard>
            </>
          )}

          {tab === "system" && (
            <DataCard
              title="ព័ត៌មានប្រព័ន្ធ"
              subtitle="ស្ថានភាព និងការភ្ជាប់ API"
              bodyClassName="p-5"
            >
              <div className="grid gap-3 sm:grid-cols-2">
                {[
                  { label: "កំណែប្រព័ន្ធ", value: "CamRide Admin v2.1.0" },
                  {
                    label: "API Endpoint",
                    value: "transport-api-rnn3.onrender.com",
                  },
                  { label: "ក្របខ័ណ្ឌ", value: "Next.js 16 / React 19" },
                  { label: "ស្ថានភាព API", value: "🟢 បានភ្ជាប់" },
                ].map((f) => (
                  <div
                    key={f.label}
                    className="rounded-xl border border-line p-4"
                  >
                    <p className="mb-1 text-xs text-muted">{f.label}</p>
                    <p className="text-sm font-semibold text-ink">{f.value}</p>
                  </div>
                ))}
              </div>
            </DataCard>
          )}
        </div>
      </div>
    </div>
  );
}
