"use client";

import { useState, useMemo } from "react";
import Link from "next/link";
import { Search, Eye, Pencil, Trash2 } from "lucide-react";
import { cn } from "@/lib/utils";
import type { Passenger } from "@/types/passenger";

export default function PassengerTable({ passengers }: { passengers: Passenger[] }) {
  const [query, setQuery] = useState("");

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return passengers;
    return passengers.filter(
      (p) =>
        p.fullName.includes(q) ||
        p.phone.includes(q) ||
        p.email.toLowerCase().includes(q) ||
        p.id.toLowerCase().includes(q)
    );
  }, [passengers, query]);

  return (
    <section className="rounded-xl border border-line bg-white shadow-sm">
      {/* Search + count */}
      <div className="flex flex-wrap items-center justify-between gap-3 p-4">
        <div className="relative min-w-64 flex-1 max-w-sm">
          <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" />
          <input
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="ស្វែងរកតាមឈ្មោះ, លេខទូរស័ព្ទ, អ៊ីម៉ែល"
            className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
          />
        </div>
        <p className="text-xs text-muted">
          សរុប <span className="font-semibold text-ink">{filtered.length}</span> ដំបូងលោចក{" "}
          <span className="font-semibold text-ink">28,450</span>
        </p>
      </div>

      {/* Table */}
      <div className="overflow-x-auto">
        <table className="w-full min-w-[700px] text-left text-sm">
          <thead className="border-y border-line bg-surface text-xs text-muted">
            <tr>
              <th className="px-4 py-3 font-semibold">លេខអត្តសញ្ញាណ ID</th>
              <th className="px-4 py-3 font-semibold">អ្នកដំណើរ</th>
              <th className="px-4 py-3 font-semibold">ការធ្វើដំណើរ / ចំណាយ</th>
              <th className="px-4 py-3 font-semibold">សូចនាករ</th>
              <th className="px-4 py-3 font-semibold">សកម្មភាព</th>
            </tr>
          </thead>
          <tbody>
            {filtered.map((p) => (
              <tr key={p.id + p.phone} className="border-b border-line last:border-0 hover:bg-surface/50">
                <td className="px-4 py-3 font-mono text-sm font-semibold text-ink">{p.id}</td>
                <td className="px-4 py-3">
                  <div className="flex items-center gap-3">
                    <span className={cn("flex h-9 w-9 shrink-0 items-center justify-center rounded-full text-xs font-bold text-white", p.avatarColor)}>
                      {p.initials}
                    </span>
                    <div>
                      <p className="font-semibold text-ink">{p.fullName}</p>
                      <p className="text-xs text-accent">{p.phone}</p>
                    </div>
                  </div>
                </td>
                <td className="px-4 py-3">
                  <p className="font-medium">{p.trips} ដង</p>
                  <p className="text-xs text-accent font-semibold">${p.totalSpend.toFixed(2)}</p>
                </td>
                <td className="px-4 py-3">
                  <span className={cn(
                    "inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold",
                    p.status === "active" ? "bg-emerald-50 text-emerald-700" : "bg-orange-50 text-orange-700"
                  )}>
                    <span className="h-1.5 w-1.5 rounded-full bg-current" />
                    {p.status === "active" ? "សកម្ម" : "អសកម្ម"}
                  </span>
                </td>
                <td className="px-4 py-3">
                  <div className="flex items-center gap-1">
                    <Link
                      href={`/passengers/${p.id.replace("#", "")}`}
                      className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink transition-colors"
                      title="មើលព័ត៌មាន"
                    >
                      <Eye className="h-4 w-4" />
                    </Link>
                    <button type="button" className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink transition-colors" title="កែប្រែ">
                      <Pencil className="h-4 w-4" />
                    </button>
                    <button type="button" className="rounded-md p-1.5 text-muted hover:bg-red-50 hover:text-red-600 transition-colors" title="លុប">
                      <Trash2 className="h-4 w-4" />
                    </button>
                  </div>
                </td>
              </tr>
            ))}
            {filtered.length === 0 && (
              <tr>
                <td colSpan={5} className="px-4 py-10 text-center text-muted">
                  រកមិនឃើញអ្នកដំណើរ។ សូមសាកល្បងប្តូរពាក្យស្វែងរក។
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </section>
  );
}
