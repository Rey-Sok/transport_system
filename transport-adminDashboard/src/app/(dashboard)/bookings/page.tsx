"use client";

import { useState, useMemo } from "react";
import { Search, Download, Plus, Eye, Pencil, Trash2, ChevronLeft, ChevronRight } from "lucide-react";
import { Ticket, CheckCircle, Clock, XCircle, DollarSign } from "lucide-react";
import { cn } from "@/lib/utils";
import PageHeader from "@/components/ui/PageHeader";
import { MOCK_BOOKINGS, BOOKING_STATS } from "@/lib/mock/bookings";
import type { BookingStatus } from "@/types/booking";

const PAGE_SIZE = 10;

const STATUS_LABEL: Record<BookingStatus, string> = {
  confirmed: "បានបញ្ជាក់",
  pending: "កំពុងរង់ចាំ",
  cancelled: "បានបោះបង់",
};
const STATUS_CLASS: Record<BookingStatus, string> = {
  confirmed: "bg-emerald-50 text-emerald-700",
  pending: "bg-amber-50 text-amber-700",
  cancelled: "bg-red-50 text-red-600",
};

const TABS: Array<{ value: "all" | BookingStatus; label: string }> = [
  { value: "all", label: "ទាំងអស់" },
  { value: "confirmed", label: "បានបញ្ជាក់" },
  { value: "pending", label: "កំពុងរង់ចាំ" },
  { value: "cancelled", label: "បានបោះបង់" },
];

const STAT_CARDS = [
  { label: "ការកក់សរុប", value: BOOKING_STATS.total.toLocaleString(), note: "+8.1% ធៀបខែមុន", positive: true, icon: Ticket, cls: "bg-slate-100 text-ink" },
  { label: "បានបញ្ជាក់", value: BOOKING_STATS.confirmed.toLocaleString(), note: `${BOOKING_STATS.confirmedPercent}% ចំណែកសរុប`, positive: true, icon: CheckCircle, cls: "bg-emerald-50 text-emerald-600" },
  { label: "កំពុងរង់ចាំ", value: BOOKING_STATS.pending.toLocaleString(), note: `${BOOKING_STATS.pendingPercent}% ចំណែកសរុប`, positive: false, icon: Clock, cls: "bg-amber-50 text-amber-600" },
  { label: "ចំណូលសរុប", value: `$${BOOKING_STATS.revenue.toLocaleString()}`, note: "+15.2% ធៀបខែមុន", positive: true, icon: DollarSign, cls: "bg-emerald-50 text-emerald-600" },
];

export default function BookingsPage() {
  const [query, setQuery] = useState("");
  const [activeTab, setActiveTab] = useState<"all" | BookingStatus>("all");
  const [page, setPage] = useState(1);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return MOCK_BOOKINGS.filter(
      (b) =>
        (activeTab === "all" || b.status === activeTab) &&
        (!q || b.id.toLowerCase().includes(q) || b.passengerName.includes(q) || b.route.includes(q))
    );
  }, [query, activeTab]);

  const pageCount = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE));
  const cur = Math.min(page, pageCount);
  const rows = filtered.slice((cur - 1) * PAGE_SIZE, cur * PAGE_SIZE);

  function switchTab(v: typeof activeTab) { setActiveTab(v); setPage(1); }

  return (
    <div className="space-y-6">
      <PageHeader
        title="ការកក់សំបុត្រ"
        description="គ្រប់គ្រង និងតាមដានការកក់សំបុត្ររបស់អ្នកដំណើរទាំងអស់"
        actions={
          <div className="flex flex-wrap gap-2">
            <button type="button" className="inline-flex items-center gap-2 rounded-lg border border-line bg-white px-4 py-2 text-sm font-medium hover:bg-surface transition-colors">
              <Download className="h-4 w-4" /> ទាញយករបាយការណ៍
            </button>
            <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
              <Plus className="h-4 w-4" /> បន្ថែមការកក់
            </button>
          </div>
        }
      />

      {/* Stat cards */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {STAT_CARDS.map((c) => (
          <div key={c.label} className="rounded-xl border border-line bg-white p-4 shadow-sm">
            <div className="flex items-start justify-between gap-2">
              <p className="text-xs text-muted">{c.label}</p>
              <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${c.cls}`}>
                <c.icon className="h-4 w-4" />
              </span>
            </div>
            <p className="mt-3 text-2xl font-bold">{c.value}</p>
            <p className={`mt-1 text-xs font-medium ${c.positive ? "text-emerald-600" : "text-muted"}`}>{c.note}</p>
          </div>
        ))}
      </div>

      {/* Table card */}
      <section className="rounded-xl border border-line bg-white shadow-sm">
        {/* Filters */}
        <div className="flex flex-wrap items-center gap-3 border-b border-line p-4">
          <div className="relative min-w-56 flex-1 max-w-sm">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" />
            <input
              type="search" value={query} onChange={(e) => { setQuery(e.target.value); setPage(1); }}
              placeholder="ស្វែងរកលេខកូដ, ឈ្មោះ, ឬទិសដៅ..."
              className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
            />
          </div>
          <div className="flex gap-1">
            {TABS.map((t) => (
              <button key={t.value} type="button" onClick={() => switchTab(t.value)}
                className={cn("rounded-lg px-3 py-2 text-sm transition-colors",
                  activeTab === t.value ? "bg-ink font-semibold text-white" : "bg-surface text-muted hover:bg-line"
                )}>
                {t.label}
              </button>
            ))}
          </div>
        </div>

        {/* Table */}
        <div className="overflow-x-auto">
          <table className="w-full min-w-[800px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">លេខកូដ</th>
                <th className="px-4 py-3 font-semibold">អ្នកដំណើរ</th>
                <th className="px-4 py-3 font-semibold">ទិសដៅ</th>
                <th className="px-4 py-3 font-semibold">កៅអី / ប្រភេទ</th>
                <th className="px-4 py-3 font-semibold">កាលបរិច្ឆេទ</th>
                <th className="px-4 py-3 font-semibold">ថ្លៃ</th>
                <th className="px-4 py-3 font-semibold">ស្ថានភាព</th>
                <th className="px-4 py-3 font-semibold">សកម្មភាព</th>
              </tr>
            </thead>
            <tbody>
              {rows.length === 0 ? (
                <tr><td colSpan={8} className="px-4 py-10 text-center text-muted">រកមិនឃើញការកក់ណាមួយទេ</td></tr>
              ) : rows.map((b) => (
                <tr key={b.id} className="border-b border-line last:border-0 hover:bg-surface/50 transition-colors">
                  <td className="px-4 py-3 font-mono text-xs font-semibold">{b.id}</td>
                  <td className="px-4 py-3">
                    <div className="flex items-center gap-2">
                      <span className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-full text-xs font-bold text-white ${b.avatarColor}`}>{b.passengerInitials}</span>
                      <div>
                        <p className="font-semibold text-sm">{b.passengerName}</p>
                        <p className="text-xs text-muted">{b.passengerPhone}</p>
                      </div>
                    </div>
                  </td>
                  <td className="px-4 py-3 text-sm">{b.route}</td>
                  <td className="px-4 py-3">
                    <p className="font-semibold">{b.seatNumber}</p>
                    <p className="text-xs text-muted">{b.busType}</p>
                  </td>
                  <td className="px-4 py-3">
                    <p className="text-sm">{b.travelDate}</p>
                    <p className="text-xs text-muted">{b.travelTime}</p>
                  </td>
                  <td className="px-4 py-3 font-bold text-accent">${b.amount}</td>
                  <td className="px-4 py-3">
                    <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold", STATUS_CLASS[b.status])}>
                      <span className="h-1.5 w-1.5 rounded-full bg-current" />
                      {STATUS_LABEL[b.status]}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <div className="flex items-center gap-1">
                      <button type="button" className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink transition-colors"><Eye className="h-4 w-4" /></button>
                      <button type="button" className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink transition-colors"><Pencil className="h-4 w-4" /></button>
                      <button type="button" className="rounded-md p-1.5 text-muted hover:bg-red-50 hover:text-red-600 transition-colors"><Trash2 className="h-4 w-4" /></button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        <div className="flex flex-wrap items-center justify-between gap-3 p-4 text-xs text-muted">
          <p>បង្ហាញ {rows.length === 0 ? 0 : (cur - 1) * PAGE_SIZE + 1} ដល់ {(cur - 1) * PAGE_SIZE + rows.length} នៃ {filtered.length} លទ្ធផល</p>
          <nav className="flex items-center gap-1">
            <button type="button" onClick={() => setPage(cur - 1)} disabled={cur === 1} className="rounded-md border border-line p-1.5 disabled:opacity-40"><ChevronLeft className="h-4 w-4" /></button>
            {Array.from({ length: Math.min(pageCount, 5) }, (_, i) => i + 1).map((p) => (
              <button key={p} type="button" onClick={() => setPage(p)}
                className={cn("h-8 w-8 rounded-md border text-xs", p === cur ? "border-ink bg-ink font-semibold text-white" : "border-line hover:bg-surface")}>
                {p}
              </button>
            ))}
            <button type="button" onClick={() => setPage(cur + 1)} disabled={cur === pageCount} className="rounded-md border border-line p-1.5 disabled:opacity-40"><ChevronRight className="h-4 w-4" /></button>
          </nav>
        </div>
      </section>
    </div>
  );
}
