"use client";

import { useState } from "react";
import { Save, Camera, Mail, Phone, Shield } from "lucide-react";
import PageHeader from "@/components/ui/PageHeader";

export default function ProfilePage() {
  const [activeTab, setActiveTab] = useState<"info" | "security">("info");

  return (
    <div className="space-y-6">
      <PageHeader title="ព័ត៌មានផ្ទាល់ខ្លួន" description="គ្រប់គ្រងព័ត៌មានគណនី និងការកំណត់ផ្ទាល់ខ្លួន" />

      <div className="grid gap-6 lg:grid-cols-[300px_1fr]">
        {/* Profile card */}
        <div className="space-y-4">
          <div className="rounded-xl border border-line bg-white p-6 text-center shadow-sm">
            <div className="relative mx-auto w-fit">
              <div className="flex h-24 w-24 items-center justify-center rounded-full bg-ink text-3xl font-bold text-white">
                AD
              </div>
              <button type="button" className="absolute -bottom-1 -right-1 flex h-8 w-8 items-center justify-center rounded-full bg-accent text-white hover:bg-accent-dark transition-colors">
                <Camera className="h-4 w-4" />
              </button>
            </div>
            <h2 className="mt-4 text-xl font-bold">Admin CamRide</h2>
            <p className="text-sm text-muted">Super Admin</p>
            <span className="mt-2 inline-flex items-center gap-1.5 rounded-full bg-emerald-50 px-3 py-1 text-xs font-semibold text-emerald-700">
              <span className="h-1.5 w-1.5 rounded-full bg-current" /> សកម្ម
            </span>
          </div>

          <div className="rounded-xl border border-line bg-white p-5 shadow-sm space-y-3">
            <h3 className="font-semibold text-sm">ព័ត៌មានទំនាក់ទំនង</h3>
            <div className="flex items-center gap-3 text-sm">
              <Mail className="h-4 w-4 text-muted shrink-0" />
              <span>admin@camride.com</span>
            </div>
            <div className="flex items-center gap-3 text-sm">
              <Phone className="h-4 w-4 text-muted shrink-0" />
              <span>+855 23 456 789</span>
            </div>
            <div className="flex items-center gap-3 text-sm">
              <Shield className="h-4 w-4 text-muted shrink-0" />
              <span>Super Admin</span>
            </div>
          </div>

          <div className="rounded-xl border border-line bg-white p-5 shadow-sm">
            <h3 className="font-semibold text-sm mb-3">ស្ថិតិការងារ</h3>
            <div className="grid grid-cols-2 gap-3 text-center">
              {[
                { label: "ការចូលប្រព័ន្ធ", value: "1,247" },
                { label: "ការកែប្រែ", value: "384" },
                { label: "ការអនុម័ត", value: "2,841" },
                { label: "ឆ្នាំបទពិសោធ", value: "3" },
              ].map((s) => (
                <div key={s.label} className="rounded-lg bg-surface p-3">
                  <p className="text-lg font-bold">{s.value}</p>
                  <p className="text-xs text-muted mt-0.5">{s.label}</p>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Detail card */}
        <div className="rounded-xl border border-line bg-white shadow-sm">
          <div className="flex border-b border-line">
            <button type="button" onClick={() => setActiveTab("info")}
              className={`flex items-center gap-2 border-b-2 px-5 py-4 text-sm font-semibold transition-colors ${activeTab === "info" ? "border-accent text-accent" : "border-transparent text-muted hover:text-ink"}`}>
              ព័ត៌មានផ្ទាល់ខ្លួន
            </button>
            <button type="button" onClick={() => setActiveTab("security")}
              className={`flex items-center gap-2 border-b-2 px-5 py-4 text-sm font-semibold transition-colors ${activeTab === "security" ? "border-accent text-accent" : "border-transparent text-muted hover:text-ink"}`}>
              <Shield className="h-4 w-4" /> សុវត្ថិភាព
            </button>
          </div>

          <div className="p-6">
            {activeTab === "info" ? (
              <>
                <h3 className="font-bold mb-1">កែប្រែព័ត៌មានផ្ទាល់ខ្លួន</h3>
                <p className="text-xs text-muted mb-6">ធ្វើបច្ចុប្បន្នភាពព័ត៌មានចូលប្រព័ន្ធ</p>
                <div className="grid gap-4 sm:grid-cols-2">
                  {[
                    { label: "ឈ្មោះដំបូង", value: "Admin" },
                    { label: "ឈ្មោះចុងក្រោយ", value: "CamRide" },
                    { label: "អ៊ីម៉ែល", value: "admin@camride.com" },
                    { label: "លេខទូរស័ព្ទ", value: "+855 23 456 789" },
                    { label: "តួនាទី", value: "Super Admin" },
                    { label: "ភាសា", value: "ភាសាខ្មែរ" },
                  ].map((f) => (
                    <div key={f.label}>
                      <label className="block text-xs font-semibold text-muted mb-1.5">{f.label}</label>
                      <input defaultValue={f.value} className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent" />
                    </div>
                  ))}
                </div>
                <div className="mt-6 flex justify-end gap-3">
                  <button type="button" className="rounded-lg border border-line px-4 py-2 text-sm font-medium hover:bg-surface transition-colors">បោះបង់</button>
                  <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
                    <Save className="h-4 w-4" /> រក្សាទុក
                  </button>
                </div>
              </>
            ) : (
              <>
                <h3 className="font-bold mb-1">ផ្លាស់ប្តូរលេខសម្ងាត់</h3>
                <p className="text-xs text-muted mb-6">ផ្លាស់ប្តូរលេខសម្ងាត់ជាញឹកញាប់ ដើម្បីសុវត្ថិភាព</p>
                <div className="space-y-4 max-w-md">
                  {[
                    { label: "លេខសម្ងាត់បច្ចុប្បន្ន" },
                    { label: "លេខសម្ងាត់ថ្មី" },
                    { label: "បញ្ជាក់លេខសម្ងាត់ថ្មី" },
                  ].map((f) => (
                    <div key={f.label}>
                      <label className="block text-xs font-semibold text-muted mb-1.5">{f.label}</label>
                      <input type="password" placeholder="••••••••" className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent" />
                    </div>
                  ))}
                  <div className="pt-2 flex justify-end gap-3">
                    <button type="button" className="rounded-lg border border-line px-4 py-2 text-sm font-medium hover:bg-surface transition-colors">បោះបង់</button>
                    <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
                      <Save className="h-4 w-4" /> ផ្លាស់ប្តូរ
                    </button>
                  </div>
                </div>
              </>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
