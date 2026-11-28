"use client";

import { useState, useMemo } from "react";
import { Search, Plus, UserRound, Star, Coffee } from "lucide-react";
import { cn } from "@/lib/utils";
import PageHeader from "@/components/ui/PageHeader";
import { MOCK_DRIVERS, DRIVER_STATS } from "@/lib/mock/drivers";
import type { DriverStatus } from "@/types/driver";

const STATUS_LABEL: Record<DriverStatus, string> = {
  active: "សកម្ម",
  on_leave: "ឈប់សម្រាក",
  inactive: "អសកម្ម",
};
const STATUS_CLASS: Record<DriverStatus, string> = {
  active: "bg-emerald-50 text-emerald-700",
  on_leave: "bg-amber-50 text-amber-700",
  inactive: "bg-red-50 text-red-600",
};

function StarRating({ rating }: { rating: number }) {
  return (
    <div className="flex items-center gap-0.5">
      {[1,2,3,4,5].map((s) => (
        <Star key={s} className={cn("h-3 w-3", s <= Math.round(rating) ? "fill-amber-400 text-amber-400" : "text-line fill-line")} />
      ))}
      <span className="ml-1 text-xs font-semibold text-muted">{rating}</span>
    </div>
  );
}

export default function DriversPage() {
  const [query, setQuery] = useState("");

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return MOCK_DRIVERS;
    return MOCK_DRIVERS.filter(
      (d) => d.fullName.includes(q) || d.phone.includes(q) || d.id.toLowerCase().includes(q) || d.licenseNumber.toLowerCase().includes(q)
    );
  }, [query]);

  return (
    <div className="space-y-6">
      <PageHeader
        title="គ្រប់គ្រងបុគ្គលិក"
        description="គ្រប់គ្រង និងតាមដានព័ត៌មានអ្នកបើកបរ ប្រវត្តិដំណើរ និងស្ថានភាព"
        actions={
          <div className="flex gap-2">
            <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
              <Plus className="h-4 w-4" /> បន្ថែមបុគ្គលិក
            </button>
          </div>
        }
      />

      {/* Stats */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {[
          { label: "បុគ្គលិកសរុប", value: DRIVER_STATS.total, note: "អ្នកបើកបរទាំងអស់", icon: UserRound, cls: "bg-blue-50 text-blue-600" },
          { label: "កំពុងធ្វើការ", value: DRIVER_STATS.active, note: `${Math.round(DRIVER_STATS.active/DRIVER_STATS.total*100)}% ពេញអង្គ`, icon: UserRound, cls: "bg-emerald-50 text-emerald-600" },
          { label: "ឈប់សម្រាក", value: DRIVER_STATS.onLeave, note: "ឈប់បណ្ដោះអាសន្ន", icon: Coffee, cls: "bg-amber-50 text-amber-600" },
          { label: "ការវាយតម្លៃមធ្យម", value: DRIVER_STATS.avgRating, note: "ពិន្ទុពី 5", icon: Star, cls: "bg-orange-50 text-accent" },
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
            <input type="search" value={query} onChange={(e) => setQuery(e.target.value)}
              placeholder="ស្វែងរកឈ្មោះ, លេខទូរស័ព្ទ, ឬប័ណ្ណ..."
              className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
            />
          </div>
          <p className="text-xs text-muted">សរុប <span className="font-semibold text-ink">{filtered.length}</span> បុគ្គលិក</p>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[800px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">បុគ្គលិក</th>
                <th className="px-4 py-3 font-semibold">លេខប័ណ្ណ / ផុតកំណត់</th>
                <th className="px-4 py-3 font-semibold">យានជំនិះ</th>
                <th className="px-4 py-3 font-semibold">ដំណើរ</th>
                <th className="px-4 py-3 font-semibold">ការវាយតម្លៃ</th>
                <th className="px-4 py-3 font-semibold">បទពិសោធ</th>
                <th className="px-4 py-3 font-semibold">ស្ថានភាព</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((d) => (
                <tr key={d.id} className="border-b border-line last:border-0 hover:bg-surface/50 transition-colors">
                  <td className="px-4 py-3">
                    <div className="flex items-center gap-3">
                      <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-full text-xs font-bold text-white ${d.avatarColor}`}>{d.initials}</span>
                      <div>
                        <p className="font-semibold">{d.fullName}</p>
                        <p className="text-xs text-accent">{d.phone}</p>
                      </div>
                    </div>
                  </td>
                  <td className="px-4 py-3">
                    <p className="font-mono text-xs font-semibold">{d.licenseNumber}</p>
                    <p className="text-xs text-muted">ផុត: {d.licenseExpiry}</p>
                  </td>
                  <td className="px-4 py-3 font-semibold text-sm">{d.assignedBus}</td>
                  <td className="px-4 py-3 font-bold">{d.totalTrips.toLocaleString()} <span className="text-xs font-normal text-muted">ដំណើរ</span></td>
                  <td className="px-4 py-3"><StarRating rating={d.rating} /></td>
                  <td className="px-4 py-3 text-sm">{d.experience}</td>
                  <td className="px-4 py-3">
                    <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold", STATUS_CLASS[d.status])}>
                      <span className="h-1.5 w-1.5 rounded-full bg-current" />
                      {STATUS_LABEL[d.status]}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}
