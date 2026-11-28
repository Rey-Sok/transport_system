"use client";

import { useState, useMemo } from "react";
import { Search, Plus, Bus as BusIcon, Wrench, AlertCircle, Users } from "lucide-react";
import { cn } from "@/lib/utils";
import PageHeader from "@/components/ui/PageHeader";
import { MOCK_BUSES, BUS_STATS } from "@/lib/mock/buses";
import type { BusStatus } from "@/types/bus";

const STATUS_LABEL: Record<BusStatus, string> = {
  active: "សកម្ម",
  maintenance: "កំពុងជួសជុល",
  inactive: "អសកម្ម",
};
const STATUS_CLASS: Record<BusStatus, string> = {
  active: "bg-emerald-50 text-emerald-700",
  maintenance: "bg-amber-50 text-amber-700",
  inactive: "bg-red-50 text-red-600",
};

export default function BusesPage() {
  const [query, setQuery] = useState("");

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return MOCK_BUSES;
    return MOCK_BUSES.filter(
      (b) => b.plateNumber.toLowerCase().includes(q) || b.model.toLowerCase().includes(q) || b.id.toLowerCase().includes(q) || b.driverName.includes(q)
    );
  }, [query]);

  return (
    <div className="space-y-6">
      <PageHeader
        title="គ្រប់គ្រងយានជំនិះ"
        description="គ្រប់គ្រង និងតាមដានស្ថានភាព ការថែទាំ និងការប្រើប្រាស់យានជំនិះ"
        actions={
          <div className="flex gap-2">
            <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
              <Plus className="h-4 w-4" /> បន្ថែមយានជំនិះ
            </button>
          </div>
        }
      />

      {/* Stats */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {[
          { label: "យានជំនិះសរុប", value: BUS_STATS.total, note: "គ្រឿងទាំងអស់", icon: BusIcon, cls: "bg-blue-50 text-blue-600" },
          { label: "កំពុងប្រើប្រាស់", value: BUS_STATS.active, note: `${Math.round(BUS_STATS.active/BUS_STATS.total*100)}% នៃសរុប`, icon: BusIcon, cls: "bg-emerald-50 text-emerald-600" },
          { label: "កំពុងជួសជុល", value: BUS_STATS.maintenance, note: "ត្រូវការថែទាំ", icon: Wrench, cls: "bg-amber-50 text-amber-600" },
          { label: "ចំណុះអ្នកដំណើរ", value: BUS_STATS.totalCapacity.toLocaleString(), note: "កៅអីសរុប", icon: Users, cls: "bg-purple-50 text-purple-600" },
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
              placeholder="ស្វែងរកលេខប្លាក, ម៉ូដែល, ឬអ្នកបើកបរ..."
              className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
            />
          </div>
          <p className="text-xs text-muted">សរុប <span className="font-semibold text-ink">{filtered.length}</span> យានជំនិះ</p>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[800px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">លេខប្លាក</th>
                <th className="px-4 py-3 font-semibold">ម៉ូដែល / ប្រភេទ</th>
                <th className="px-4 py-3 font-semibold">ចំណុះ</th>
                <th className="px-4 py-3 font-semibold">អ្នកបើកបរ</th>
                <th className="px-4 py-3 font-semibold">ផ្លូវវិ៍បច្ចុប្បន្ន</th>
                <th className="px-4 py-3 font-semibold">ថែទាំចុងក្រោយ</th>
                <th className="px-4 py-3 font-semibold">ស្ថានភាព</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((bus) => (
                <tr key={bus.id} className="border-b border-line last:border-0 hover:bg-surface/50 transition-colors">
                  <td className="px-4 py-3">
                    <p className="font-bold">{bus.plateNumber}</p>
                    <p className="text-xs text-muted">{bus.id} · {bus.year}</p>
                  </td>
                  <td className="px-4 py-3">
                    <p className="font-semibold">{bus.model}</p>
                    <p className="text-xs text-muted">{bus.type}</p>
                  </td>
                  <td className="px-4 py-3">
                    <div className="flex items-center gap-1">
                      <Users className="h-3.5 w-3.5 text-muted" />
                      <span className="font-semibold">{bus.capacity}</span>
                    </div>
                  </td>
                  <td className="px-4 py-3 font-medium">{bus.driverName}</td>
                  <td className="px-4 py-3 text-sm text-muted">{bus.currentRoute}</td>
                  <td className="px-4 py-3">
                    <p className="text-sm">{bus.lastService}</p>
                    <p className="text-xs text-muted">{bus.mileage}</p>
                  </td>
                  <td className="px-4 py-3">
                    <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold", STATUS_CLASS[bus.status])}>
                      <span className="h-1.5 w-1.5 rounded-full bg-current" />
                      {STATUS_LABEL[bus.status]}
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
