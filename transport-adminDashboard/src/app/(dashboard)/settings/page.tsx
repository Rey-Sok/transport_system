"use client";

import { useState } from "react";
import { Save, Globe, Bell, Shield, Database, Bus } from "lucide-react";
import PageHeader from "@/components/ui/PageHeader";

const TABS = [
  { id: "general", label: "ទូទៅ", icon: Globe },
  { id: "notifications", label: "ការជូនដំណឹង", icon: Bell },
  { id: "security", label: "សុវត្ថិភាព", icon: Shield },
  { id: "system", label: "ប្រព័ន្ធ", icon: Database },
];

export default function SettingsPage() {
  const [tab, setTab] = useState("general");

  return (
    <div className="space-y-6">
      <PageHeader title="ការកំណត់ប្រព័ន្ធ" description="គ្រប់គ្រងការកំណត់ ការអនុញ្ញាត និងការកំណត់ប្រព័ន្ធ" />

      <div className="grid gap-6 lg:grid-cols-[220px_1fr]">
        {/* Sidebar tabs */}
        <nav className="space-y-1 rounded-xl border border-line bg-white p-3 shadow-sm h-fit">
          {TABS.map((t) => (
            <button key={t.id} type="button" onClick={() => setTab(t.id)}
              className={`flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-sm transition-colors text-left ${tab === t.id ? "bg-accent text-white font-semibold" : "text-muted hover:bg-surface hover:text-ink"}`}>
              <t.icon className="h-4 w-4 shrink-0" />
              {t.label}
            </button>
          ))}
        </nav>

        {/* Content */}
        <div className="space-y-4">
          {tab === "general" && (
            <>
              <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
                <div className="flex items-center gap-3 mb-5">
                  <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-accent">
                    <Bus className="h-5 w-5 text-white" />
                  </div>
                  <div>
                    <h2 className="font-bold">ព័ត៌មានក្រុមហ៊ុន</h2>
                    <p className="text-xs text-muted">ការកំណត់ព័ត៌មានមូលដ្ឋាន</p>
                  </div>
                </div>
                <div className="grid gap-4 sm:grid-cols-2">
                  {[
                    { label: "ឈ្មោះក្រុមហ៊ុន", value: "CamRide" },
                    { label: "ប្រភេទអាជីវកម្ម", value: "ក្រុមហ៊ុនដឹកជញ្ជូន" },
                    { label: "អ៊ីម៉ែល", value: "admin@camride.com" },
                    { label: "លេខទូរស័ព្ទ", value: "+855 23 456 789" },
                    { label: "ទីក្រុង", value: "ភ្នំពេញ, កម្ពុជា" },
                    { label: "គេហទំព័រ", value: "www.camride.com" },
                  ].map((f) => (
                    <div key={f.label}>
                      <label className="block text-xs font-semibold text-muted mb-1.5">{f.label}</label>
                      <input defaultValue={f.value} className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent" />
                    </div>
                  ))}
                </div>
                <div className="mt-5 flex justify-end">
                  <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
                    <Save className="h-4 w-4" /> រក្សាទុកការផ្លាស់ប្តូរ
                  </button>
                </div>
              </section>

              <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
                <h2 className="font-bold mb-1">ការកំណត់ទូទៅ</h2>
                <p className="text-xs text-muted mb-5">ភាសា រូបិយប័ណ្ណ និងតំបន់ពេលវេលា</p>
                <div className="grid gap-4 sm:grid-cols-3">
                  {[
                    { label: "ភាសា", value: "ភាសាខ្មែរ" },
                    { label: "រូបិយប័ណ្ណ", value: "ដុល្លារ (USD)" },
                    { label: "តំបន់ពេលវេលា", value: "Asia/Phnom_Penh (GMT+7)" },
                  ].map((f) => (
                    <div key={f.label}>
                      <label className="block text-xs font-semibold text-muted mb-1.5">{f.label}</label>
                      <select className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent">
                        <option>{f.value}</option>
                      </select>
                    </div>
                  ))}
                </div>
                <div className="mt-5 flex justify-end">
                  <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
                    <Save className="h-4 w-4" /> រក្សាទុក
                  </button>
                </div>
              </section>
            </>
          )}

          {tab === "notifications" && (
            <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
              <h2 className="font-bold mb-1">ការកំណត់ការជូនដំណឹង</h2>
              <p className="text-xs text-muted mb-5">ជ្រើសរើសប្រភេទការជូនដំណឹងដែលលោកអ្នកចង់ទទួល</p>
              <div className="space-y-4">
                {[
                  { label: "ការកក់សំបុត្រថ្មី", desc: "ទទួលការជូនដំណឹងនៅពេលអ្នកដំណើរធ្វើការកក់" },
                  { label: "ការបោះបង់", desc: "ទទួលការជូនដំណឹងនៅពេលការកក់ត្រូវបានបោះបង់" },
                  { label: "ការទូទាត់", desc: "ការជូនដំណឹងប្រតិបត្តិការហិរញ្ញវត្ថុ" },
                  { label: "ការជួសជុលយានជំនិះ", desc: "ការព្រមានថែទាំ និងស្ថានភាពយានជំនិះ" },
                  { label: "ប័ណ្ណបើកបរជិតផុតកំណត់", desc: "ការព្រមានមុនប័ណ្ណផុតកំណត់ 30 ថ្ងៃ" },
                  { label: "ការធ្វើបច្ចុប្បន្នភាពប្រព័ន្ធ", desc: "ការជូនដំណឹងប្រព័ន្ធ និងការថែរក្សា" },
                ].map((item, i) => (
                  <div key={item.label} className="flex items-start justify-between gap-4 rounded-lg border border-line p-4">
                    <div>
                      <p className="font-semibold text-sm">{item.label}</p>
                      <p className="text-xs text-muted mt-0.5">{item.desc}</p>
                    </div>
                    <label className="relative inline-flex shrink-0 cursor-pointer">
                      <input type="checkbox" defaultChecked={i < 4} className="sr-only peer" />
                      <div className="h-6 w-11 rounded-full bg-line peer-checked:bg-accent transition-colors after:absolute after:left-0.5 after:top-0.5 after:h-5 after:w-5 after:rounded-full after:bg-white after:transition-all peer-checked:after:translate-x-5" />
                    </label>
                  </div>
                ))}
              </div>
            </section>
          )}

          {tab === "security" && (
            <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
              <h2 className="font-bold mb-1">ការកំណត់សុវត្ថិភាព</h2>
              <p className="text-xs text-muted mb-5">ការពារគណនី និងការគ្រប់គ្រងលេខសម្ងាត់</p>
              <div className="space-y-4">
                {[
                  { label: "លេខសម្ងាត់បច្ចុប្បន្ន", placeholder: "••••••••" },
                  { label: "លេខសម្ងាត់ថ្មី", placeholder: "••••••••" },
                  { label: "បញ្ជាក់លេខសម្ងាត់ថ្មី", placeholder: "••••••••" },
                ].map((f) => (
                  <div key={f.label}>
                    <label className="block text-xs font-semibold text-muted mb-1.5">{f.label}</label>
                    <input type="password" placeholder={f.placeholder} className="w-full rounded-lg border border-line px-3 py-2.5 text-sm focus:outline-2 focus:outline-accent" />
                  </div>
                ))}
                <div className="pt-2 flex justify-end">
                  <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
                    <Save className="h-4 w-4" /> ផ្លាស់ប្តូរលេខសម្ងាត់
                  </button>
                </div>
              </div>
            </section>
          )}

          {tab === "system" && (
            <section className="rounded-xl border border-line bg-white p-6 shadow-sm">
              <h2 className="font-bold mb-1">ព័ត៌មានប្រព័ន្ធ</h2>
              <p className="text-xs text-muted mb-5">ស្ថានភាព និងព័ត៌មានបច្ចេកទេស</p>
              <div className="grid gap-3 sm:grid-cols-2">
                {[
                  { label: "កំណែប្រព័ន្ធ", value: "CamRide Admin v2.1.0" },
                  { label: "ក្របខ័ណ្ឌ", value: "Next.js 15 / React 19" },
                  { label: "ការបម្រុងទុកចុងក្រោយ", value: "26 វិច្ឆិកា 2026 00:00" },
                  { label: "ប្រព័ន្ធដំណើរការ", value: "Linux Ubuntu 22.04" },
                  { label: "ទំហំទិន្នន័យ", value: "2.4 GB / 50 GB" },
                  { label: "ស្ថានភាព API", value: "🟢 ដំណើរការធម្មតា" },
                ].map((f) => (
                  <div key={f.label} className="rounded-lg border border-line p-4">
                    <p className="text-xs text-muted mb-1">{f.label}</p>
                    <p className="font-semibold text-sm">{f.value}</p>
                  </div>
                ))}
              </div>
              <div className="mt-5 flex gap-3">
                <button type="button" className="inline-flex items-center gap-2 rounded-lg border border-line px-4 py-2 text-sm font-medium hover:bg-surface transition-colors">
                  <Database className="h-4 w-4" /> បម្រុងទុកឥឡូវ
                </button>
                <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
                  ពិនិត្យការធ្វើបច្ចុប្បន្នភាព
                </button>
              </div>
            </section>
          )}
        </div>
      </div>
    </div>
  );
}
