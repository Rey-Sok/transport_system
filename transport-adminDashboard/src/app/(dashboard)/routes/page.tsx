"use client";

import { useState, useMemo } from "react";
import { Search, Plus, MapPin, Clock, DollarSign, TrendingUp } from "lucide-react";
import { cn } from "@/lib/utils";
import PageHeader from "@/components/ui/PageHeader";
import { MOCK_ROUTES, ROUTE_STATS } from "@/lib/mock/routes";
import type { RouteStatus } from "@/types/route";

const STATUS_LABEL: Record<RouteStatus, string> = {
  active: "សកម្ម",
  inactive: "អសកម្ម",
  seasonal: "រដូវកាល",
};
const STATUS_CLASS: Record<RouteStatus, string> = {
  active: "bg-emerald-50 text-emerald-700",
  inactive: "bg-red-50 text-red-600",
  seasonal: "bg-amber-50 text-amber-700",
};

export default function RoutesPage() {
  const [query, setQuery] = useState("");

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return MOCK_ROUTES;
    return MOCK_ROUTES.filter(
      (r) => r.origin.includes(q) || r.destination.includes(q) || r.id.toLowerCase().includes(q)
    );
  }, [query]);

  return (
    <div className="space-y-6">
      <PageHeader
        title="ការគ្រប់គ្រងដំណើរ"
        description="គ្រប់គ្រង និងតាមដានផ្លូវវិ៍ ពេលវេលា និងសំណឹកប្រចាំថ្ងៃ"
        actions={
          <div className="flex gap-2">
            <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
              <Plus className="h-4 w-4" /> បន្ថែមផ្លូវវិ៍
            </button>
          </div>
        }
      />

      {/* Stats */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {[
          { label: "ផ្លូវវិ៍សរុប", value: ROUTE_STATS.total, note: "ផ្លូវវិ៍ទាំងអស់", icon: MapPin, cls: "bg-blue-50 text-blue-600" },
          { label: "ផ្លូវវិ៍សកម្ម", value: ROUTE_STATS.active, note: "ដំណើរការជាប្រចាំ", icon: TrendingUp, cls: "bg-emerald-50 text-emerald-600" },
          { label: "ដំណើរប្រចាំថ្ងៃ", value: ROUTE_STATS.totalDailyTrips, note: "ដំណើរក្នុងមួយថ្ងៃ", icon: Clock, cls: "bg-orange-50 text-accent" },
          { label: "តម្លៃបន្ទាប់បន្សំ", value: "$6-$22", note: "ជួរតម្លៃសំបុត្រ", icon: DollarSign, cls: "bg-purple-50 text-purple-600" },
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
            <input
              type="search" value={query} onChange={(e) => setQuery(e.target.value)}
              placeholder="ស្វែងរកផ្លូវវិ៍..."
              className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
            />
          </div>
          <p className="text-xs text-muted">សរុប <span className="font-semibold text-ink">{filtered.length}</span> ផ្លូវវិ៍</p>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[700px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">លេខកូដ</th>
                <th className="px-4 py-3 font-semibold">ទិសដៅ</th>
                <th className="px-4 py-3 font-semibold">ចម្ងាយ / រយៈពេល</th>
                <th className="px-4 py-3 font-semibold">ពេលចេញ → ដល់</th>
                <th className="px-4 py-3 font-semibold">ថ្លៃសំបុត្រ</th>
                <th className="px-4 py-3 font-semibold">ការបំពេញ</th>
                <th className="px-4 py-3 font-semibold">ស្ថានភាព</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((r) => (
                <tr key={r.id} className="border-b border-line last:border-0 hover:bg-surface/50 transition-colors">
                  <td className="px-4 py-3 font-mono text-xs font-semibold text-muted">{r.id}</td>
                  <td className="px-4 py-3">
                    <div className="flex items-center gap-1.5">
                      <MapPin className="h-3.5 w-3.5 text-accent shrink-0" />
                      <span className="font-semibold">{r.origin} → {r.destination}</span>
                    </div>
                  </td>
                  <td className="px-4 py-3">
                    <p className="font-medium">{r.distance}</p>
                    <p className="text-xs text-muted">{r.duration}</p>
                  </td>
                  <td className="px-4 py-3">
                    <p className="text-sm">{r.departureTime}</p>
                    <p className="text-xs text-muted">→ {r.arrivalTime}</p>
                  </td>
                  <td className="px-4 py-3 font-bold text-accent">${r.price}</td>
                  <td className="px-4 py-3">
                    <div className="flex items-center gap-2">
                      <div className="h-1.5 w-20 overflow-hidden rounded-full bg-line">
                        <div className={cn("h-full rounded-full", r.occupancy >= 85 ? "bg-emerald-500" : r.occupancy >= 60 ? "bg-amber-500" : "bg-red-400")} style={{ width: `${r.occupancy}%` }} />
                      </div>
                      <span className="text-xs font-semibold">{r.occupancy}%</span>
                    </div>
                  </td>
                  <td className="px-4 py-3">
                    <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold", STATUS_CLASS[r.status])}>
                      <span className="h-1.5 w-1.5 rounded-full bg-current" />
                      {STATUS_LABEL[r.status]}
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
