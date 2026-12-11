"use client";

import { useEffect, useMemo, useState } from "react";
import {
  AlertCircle,
  CheckCircle2,
  Eye,
  EyeOff,
  Loader2,
  UserCircle,
  Shield,
  Mail,
  Phone,
} from "lucide-react";
import PageTopBar from "@/components/ui/PageTopBar";
import KpiGrid, { type KpiItem } from "@/components/ui/KpiGrid";
import DataCard from "@/components/ui/DataCard";
import { ui } from "@/components/ui/uiClasses";
import { getMe, updateMe, changePassword } from "@/services/auth";
import { getApiErrorMessage } from "@/services/api";
import { useToast } from "@/components/ui/ToastProvider";
import type { StaffUser } from "@/types/api";

type Tab = "info" | "security";
type Message = { type: "ok" | "err"; text: string };

const GENDERS = [
  { value: "MALE", label: "ប្រុស" },
  { value: "FEMALE", label: "ស្រី" },
  { value: "OTHER", label: "ផ្សេងៗ" },
];

function firstChar(value: string) {
  const text = value.trim();
  if (!text) return "";
  const Seg = (
    Intl as unknown as {
      Segmenter?: new (
        l?: string,
        o?: object
      ) => { segment(s: string): Iterable<{ segment: string }> };
    }
  ).Segmenter;
  if (Seg) {
    for (const { segment } of new Seg(undefined, {
      granularity: "grapheme",
    }).segment(text))
      return segment;
  }
  return Array.from(text)[0];
}

function Field({
  id,
  label,
  hint,
  children,
}: {
  id: string;
  label: string;
  hint?: string;
  children: React.ReactNode;
}) {
  return (
    <div>
      <label htmlFor={id} className={ui.label}>
        {label}
      </label>
      {children}
      {hint && <p className="mt-1.5 text-xs text-muted">{hint}</p>}
    </div>
  );
}

function PasswordInput({
  id,
  value,
  onChange,
  autoComplete,
}: {
  id: string;
  value: string;
  onChange: (v: string) => void;
  autoComplete: string;
}) {
  const [show, setShow] = useState(false);
  return (
    <div className="relative">
      <input
        id={id}
        type={show ? "text" : "password"}
        required
        value={value}
        autoComplete={autoComplete}
        onChange={(e) => onChange(e.target.value)}
        className={`${ui.input} pr-11`}
      />
      <button
        type="button"
        onClick={() => setShow((s) => !s)}
        aria-label={show ? "លាក់លេខសម្ងាត់" : "បង្ហាញលេខសម្ងាត់"}
        className="absolute inset-y-0 right-0 flex w-11 items-center justify-center text-muted hover:text-ink"
      >
        {show ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
      </button>
    </div>
  );
}

export default function ProfilePage() {
  const { toast } = useToast();
  const [activeTab, setActiveTab] = useState<Tab>("info");
  const [user, setUser] = useState<StaffUser | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<Message | null>(null);

  const [firstName, setFirstName] = useState("");
  const [lastName, setLastName] = useState("");
  const [phone, setPhone] = useState("");
  const [gender, setGender] = useState("MALE");
  const [birthday, setBirthday] = useState("");

  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");

  function fillForm(u: StaffUser) {
    setFirstName(u.first_name ?? "");
    setLastName(u.last_name ?? "");
    setPhone(u.phone_number ?? "");
    setGender(u.gender ?? "MALE");
    setBirthday(u.birthday ? u.birthday.slice(0, 10) : "");
  }

  useEffect(() => {
    getMe()
      .then((u) => {
        setUser(u);
        fillForm(u);
      })
      .catch((err) =>
        setMessage({ type: "err", text: getApiErrorMessage(err) })
      )
      .finally(() => setLoading(false));
  }, []);

  useEffect(() => {
    if (!message) return;
    const t = setTimeout(() => setMessage(null), 5000);
    return () => clearTimeout(t);
  }, [message]);

  const dirty = useMemo(
    () =>
      !!user &&
      (firstName !== (user.first_name ?? "") ||
        lastName !== (user.last_name ?? "") ||
        phone !== (user.phone_number ?? "") ||
        gender !== (user.gender ?? "MALE") ||
        birthday !== (user.birthday ? user.birthday.slice(0, 10) : "")),
    [user, firstName, lastName, phone, gender, birthday]
  );

  const mismatch =
    confirmPassword.length > 0 && newPassword !== confirmPassword;
  const canChangePassword =
    !!currentPassword &&
    newPassword.length >= 8 &&
    newPassword === confirmPassword &&
    !saving;

  async function handleSaveInfo(e: React.FormEvent) {
    e.preventDefault();
    setMessage(null);
    setSaving(true);
    try {
      const updated = await updateMe({
        first_name: firstName,
        last_name: lastName,
        phone_number: phone,
        gender,
        birthday: birthday || undefined,
      });
      setUser(updated);
      fillForm(updated);
      const okMsg = "រក្សាទុកព័ត៌មានផ្ទាល់ខ្លួនដោយជោគជ័យ";
      setMessage({ type: "ok", text: okMsg });
      toast.success(okMsg);
    } catch (err) {
      const errMsg = getApiErrorMessage(err);
      setMessage({ type: "err", text: errMsg });
      toast.error(errMsg);
    } finally {
      setSaving(false);
    }
  }

  async function handleChangePassword(e: React.FormEvent) {
    e.preventDefault();
    setMessage(null);
    if (newPassword !== confirmPassword) {
      const errMsg = "លេខសម្ងាត់ថ្មី និងការបញ្ជាក់មិនដូចគ្នាទេ";
      setMessage({ type: "err", text: errMsg });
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
      setMessage({ type: "ok", text: okMsg });
      toast.success(okMsg);
    } catch (err) {
      const errMsg = getApiErrorMessage(err);
      setMessage({ type: "err", text: errMsg });
      toast.error(errMsg);
    } finally {
      setSaving(false);
    }
  }

  const fullName =
    `${firstName || user?.first_name || ""} ${lastName || user?.last_name || ""}`.trim() ||
    "Admin";
  const initials = `${firstChar(firstName || user?.first_name || "A")}${firstChar(
    lastName || user?.last_name || ""
  )}`;
  const active = !user?.status || user.status === "active";

  const tabs: { id: Tab; label: string }[] = [
    { id: "info", label: "ព័ត៌មានផ្ទាល់ខ្លួន" },
    { id: "security", label: "សុវត្ថិភាព" },
  ];

  const kpiItems: KpiItem[] = [
    {
      id: "role",
      label: "តួនាទីគណនី",
      value: user?.role?.toUpperCase() || "STAFF",
      note: "សិទ្ធិក្នុងប្រព័ន្ធ",
      icon: Shield,
      tone: "accent",
      featured: true,
    },
    {
      id: "status",
      label: "ស្ថានភាពគណនី",
      value: active ? "សកម្ម" : user?.status || "—",
      note: "ស្ថានភាពចូលប្រើ",
      icon: CheckCircle2,
      tone: "emerald",
    },
    {
      id: "phone",
      label: "លេខទូរស័ព្ទ",
      value: phone || user?.phone_number || "—",
      note: "ទំនាក់ទំនង",
      icon: Phone,
      tone: "blue",
    },
    {
      id: "email",
      label: "អ៊ីម៉ែល",
      value: user?.email ? user.email.split("@")[0] : "—",
      note: user?.email || "—",
      icon: Mail,
      tone: "violet",
    },
  ];

  return (
    <div className={ui.page}>
      <PageTopBar
        icon={UserCircle}
        title={loading ? "ព័ត៌មានផ្ទាល់ខ្លួន" : `សួស្តី, ${fullName}`}
        description="ធ្វើបច្ចុប្បន្នភាពព័ត៌មានផ្ទាល់ខ្លួន លេខទូរស័ព្ទ និងផ្លាស់ប្តូរលេខសម្ងាត់គណនីរបស់អ្នក។"
      />

      <KpiGrid items={kpiItems} loading={loading} />

      {message && (
        <div
          role={message.type === "err" ? "alert" : "status"}
          className={`flex items-center gap-2 rounded-2xl border px-4 py-3 text-sm ${
            message.type === "ok"
              ? "border-emerald-200 bg-emerald-50 text-emerald-700"
              : "border-red-200 bg-red-50 text-red-700"
          }`}
        >
          {message.type === "ok" ? (
            <CheckCircle2 className="h-4 w-4 shrink-0" />
          ) : (
            <AlertCircle className="h-4 w-4 shrink-0" />
          )}
          <span>{message.text}</span>
        </div>
      )}

      <DataCard>
        <div className="flex items-center gap-4 px-6 py-5">
          <div
            aria-hidden
            className="flex h-14 w-14 shrink-0 items-center justify-center rounded-full bg-ink text-lg font-bold text-white"
          >
            {loading ? "" : initials}
          </div>
          <div className="min-w-0 flex-1">
            <h3 className="truncate text-base font-bold text-ink">
              {loading ? "..." : fullName}
            </h3>
            <p className="truncate text-xs text-muted">
              {user?.email || "—"}
            </p>
          </div>
          <div className="hidden items-center gap-2 sm:flex">
            <span className="rounded-full bg-surface px-3 py-1 text-xs font-semibold text-ink">
              {user?.role?.toUpperCase() || "STAFF"}
            </span>
            <span
              className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-xs font-semibold ${
                active
                  ? "bg-emerald-50 text-emerald-700"
                  : "bg-surface text-muted"
              }`}
            >
              <span className="h-1.5 w-1.5 rounded-full bg-current" />
              {active ? "សកម្ម" : user?.status}
            </span>
          </div>
        </div>

        <div role="tablist" className="flex gap-6 border-y border-line px-6">
          {tabs.map((t) => {
            const on = activeTab === t.id;
            return (
              <button
                key={t.id}
                type="button"
                role="tab"
                aria-selected={on}
                onClick={() => setActiveTab(t.id)}
                className={`-mb-px border-b-2 py-3 text-sm font-semibold transition-colors ${
                  on
                    ? "border-accent text-accent"
                    : "border-transparent text-muted hover:text-ink"
                }`}
              >
                {t.label}
              </button>
            );
          })}
        </div>

        <div className="p-6">
          {loading ? (
            <div className="flex items-center justify-center gap-2 py-16 text-xs text-muted">
              <Loader2 className="h-4 w-4 animate-spin text-accent" />
              កំពុងទាញយកទិន្នន័យ...
            </div>
          ) : activeTab === "info" ? (
            <form onSubmit={handleSaveInfo} className="max-w-3xl">
              <div className="grid gap-4 sm:grid-cols-2">
                <Field id="first_name" label="ឈ្មោះដំបូង">
                  <input
                    id="first_name"
                    value={firstName}
                    onChange={(e) => setFirstName(e.target.value)}
                    className={ui.input}
                  />
                </Field>
                <Field id="last_name" label="ឈ្មោះចុងក្រោយ">
                  <input
                    id="last_name"
                    value={lastName}
                    onChange={(e) => setLastName(e.target.value)}
                    className={ui.input}
                  />
                </Field>
                <Field id="phone" label="លេខទូរស័ព្ទ">
                  <input
                    id="phone"
                    type="tel"
                    value={phone}
                    onChange={(e) => setPhone(e.target.value)}
                    className={ui.input}
                  />
                </Field>
                <Field id="gender" label="ភេទ">
                  <select
                    id="gender"
                    value={gender}
                    onChange={(e) => setGender(e.target.value)}
                    className={ui.input}
                  >
                    {GENDERS.map((g) => (
                      <option key={g.value} value={g.value}>
                        {g.label}
                      </option>
                    ))}
                  </select>
                </Field>
                <Field id="birthday" label="ថ្ងៃកំណើត">
                  <input
                    id="birthday"
                    type="date"
                    value={birthday}
                    onChange={(e) => setBirthday(e.target.value)}
                    className={ui.input}
                  />
                </Field>
                <Field id="email" label="អ៊ីម៉ែល" hint="មិនអាចកែប្រែបានទេ">
                  <input
                    id="email"
                    value={user?.email ?? ""}
                    disabled
                    className={`${ui.input} disabled:bg-surface disabled:text-muted`}
                  />
                </Field>
                <Field
                  id="role"
                  label="តួនាទី"
                  hint="កំណត់ដោយអ្នកគ្រប់គ្រងប្រព័ន្ធ"
                >
                  <input
                    id="role"
                    value={user?.role?.toUpperCase() ?? ""}
                    disabled
                    className={`${ui.input} disabled:bg-surface disabled:text-muted`}
                  />
                </Field>
              </div>

              <div className="mt-6 flex justify-end border-t border-line pt-4">
                <button
                  type="submit"
                  disabled={!dirty || saving}
                  className={ui.primaryBtn}
                >
                  {saving && <Loader2 className="h-4 w-4 animate-spin" />}
                  រក្សាទុក
                </button>
              </div>
            </form>
          ) : (
            <form
              onSubmit={handleChangePassword}
              className="max-w-md space-y-4"
            >
              <Field id="current_password" label="លេខសម្ងាត់បច្ចុប្បន្ន">
                <PasswordInput
                  id="current_password"
                  value={currentPassword}
                  onChange={setCurrentPassword}
                  autoComplete="current-password"
                />
              </Field>
              <Field
                id="new_password"
                label="លេខសម្ងាត់ថ្មី"
                hint="យ៉ាងតិច ៨ តួអក្សរ"
              >
                <PasswordInput
                  id="new_password"
                  value={newPassword}
                  onChange={setNewPassword}
                  autoComplete="new-password"
                />
              </Field>
              <div>
                <Field id="confirm_password" label="បញ្ជាក់លេខសម្ងាត់ថ្មី">
                  <PasswordInput
                    id="confirm_password"
                    value={confirmPassword}
                    onChange={setConfirmPassword}
                    autoComplete="new-password"
                  />
                </Field>
                {mismatch && (
                  <p className="mt-1.5 text-xs text-red-600" role="alert">
                    លេខសម្ងាត់មិនដូចគ្នាទេ
                  </p>
                )}
              </div>
              <div className="flex justify-end pt-2">
                <button
                  type="submit"
                  disabled={!canChangePassword}
                  className={ui.primaryBtn}
                >
                  {saving && <Loader2 className="h-4 w-4 animate-spin" />}
                  ផ្លាស់ប្តូរ
                </button>
              </div>
            </form>
          )}
        </div>
      </DataCard>
    </div>
  );
}
