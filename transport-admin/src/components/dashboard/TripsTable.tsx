"use client";

import { useMemo, useState } from "react";
import { ChevronLeft, ChevronRight, Eye, Search } from "lucide-react";
import { cn } from "@/lib/utils";
import type { TripRow, TripStatus } from "@/types/dashboard";

const PAGE_SIZE = 10;

const STATUS_LABEL: Record<TripStatus, string> = {
  departed: "បានចេញដំណើរ",
  waiting: "រង់ចាំ",
};

const STATUS_TABS: Array<{ value: "all" | TripStatus; label: string }> = [
  { value: "all", label: "ទាំងអស់" },
  { value: "departed", label: STATUS_LABEL.departed },
  { value: "waiting", label: STATUS_LABEL.waiting },
];

const selectClass =
  "rounded-md border border-line bg-white px-3 py-2 text-sm text-muted transition-colors duration-200 focus:outline-2 focus:outline-accent";

export default function TripsTable({ trips }: { trips: TripRow[] }) {
  // Filters live in state. Changing any filter sends the table back to page 1.
  const [query, setQuery] = useState("");
  const [route, setRoute] = useState("");
  const [busType, setBusType] = useState("");
  const [status, setStatus] = useState<"all" | TripStatus>("all");
  const [page, setPage] = useState(1);

  const routeOptions = useMemo(() => Array.from(new Set(trips.map((t) => t.route))), [trips]);
  const busOptions = useMemo(() => Array.from(new Set(trips.map((t) => t.busType))), [trips]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return trips.filter(
      (t) =>
        (!q || t.id.toLowerCase().includes(q) || t.route.includes(q)) &&
        (!route || t.route === route) &&
        (!busType || t.busType === busType) &&
        (status === "all" || t.status === status)
    );
  }, [trips, query, route, busType, status]);

  const pageCount = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE));
  const currentPage = Math.min(page, pageCount);
  const start = (currentPage - 1) * PAGE_SIZE;
  const rows = filtered.slice(start, start + PAGE_SIZE);

  function change<T>(setter: (value: T) => void) {
    return (value: T) => {
      setter(value);
      setPage(1);
    };
  }

  return (
    <section className="rounded-lg border border-line bg-white transition-colors duration-200">
      <div className="flex flex-wrap items-center gap-3 border-b border-line p-4">
        <div className="relative min-w-56 flex-1">
          <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" aria-hidden="true" />
          <input
            type="search"
            value={query}
            onChange={(e) => change(setQuery)(e.target.value)}
            placeholder="ស្វែងរកលេខកូដដំណើរ ឬទិសដៅ..."
            aria-label="Search trips"
            className="w-full rounded-md border border-line py-2 pl-9 pr-3 text-sm transition-colors duration-200 focus:outline-2 focus:outline-accent"
          />
        </div>

        <select value={route} onChange={(e) => change(setRoute)(e.target.value)} className={selectClass} aria-label="Filter by route">
          <option value="">ទិសដៅ: ទាំងអស់</option>
          {routeOptions.map((r) => (
            <option key={r} value={r}>{r}</option>
          ))}
        </select>

        <select value={busType} onChange={(e) => change(setBusType)(e.target.value)} className={selectClass} aria-label="Filter by bus type">
          <option value="">យានជំនិះ: ទាំងអស់</option>
          {busOptions.map((b) => (
            <option key={b} value={b}>{b}</option>
          ))}
        </select>

        <div className="flex gap-1" role="group" aria-label="Filter by status">
          {STATUS_TABS.map((tab) => (
            <button
              key={tab.value}
              type="button"
              onClick={() => change(setStatus)(tab.value)}
              aria-pressed={status === tab.value}
              className={cn(
                "rounded-md px-3 py-2 text-sm",
                status === tab.value ? "bg-ink font-medium text-white" : "bg-surface text-muted hover:bg-line"
              )}
            >
              {tab.label}
            </button>
          ))}
        </div>
      </div>

      <div className="overflow-x-auto">
        <table className="w-full min-w-[760px] text-left text-sm">
          <thead className="text-xs text-muted">
            <tr className="border-b border-line">
              <th className="px-4 py-3 font-medium">លេខកូដ</th>
              <th className="px-4 py-3 font-medium">ទិសដៅ</th>
              <th className="px-4 py-3 font-medium">យានជំនិះ</th>
              <th className="px-4 py-3 font-medium">កាលបរិច្ឆេទ</th>
              <th className="px-4 py-3 font-medium">អ្នកដំណើរ</th>
              <th className="px-4 py-3 font-medium">ស្ថានភាព</th>
              <th className="px-4 py-3 font-medium">សកម្មភាព</th>
            </tr>
          </thead>
          <tbody>
            {rows.length === 0 ? (
              <tr>
                <td colSpan={7} className="px-4 py-10 text-center text-muted">
                  រកមិនឃើញលទ្ធផលទេ។ សូមសាកល្បងប្តូរពាក្យស្វែងរក ឬតម្រង។
                </td>
              </tr>
            ) : (
              rows.map((trip) => (
                <tr key={trip.id} className="border-b border-line last:border-0">
                  <td className="px-4 py-3 font-semibold">{trip.id}</td>
                  <td className="px-4 py-3">{trip.route}</td>
                  <td className="px-4 py-3 text-muted">{trip.busType}</td>
                  <td className="px-4 py-3">
                    <p>{trip.dateLabel}</p>
                    <p className="text-xs text-muted">{trip.timeLabel}</p>
                  </td>
                  <td className="px-4 py-3 font-semibold">{trip.passengers}</td>
                  <td className="px-4 py-3">
                    <span
                      className={cn(
                        "inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-medium",
                        trip.status === "departed" ? "bg-emerald-50 text-emerald-700" : "bg-orange-50 text-accent-dark dark:text-orange-300"
                      )}
                    >
                      <span className="h-1.5 w-1.5 rounded-full bg-current" aria-hidden="true" />
                      {STATUS_LABEL[trip.status]}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    {/* TODO: link to the trip detail page when it exists. */}
                    <button type="button" className="inline-flex items-center gap-1.5 rounded-md border border-line px-3 py-1.5 text-xs hover:bg-surface">
                      <Eye className="h-3.5 w-3.5" aria-hidden="true" />
                      មើល
                    </button>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      <div className="flex flex-wrap items-center justify-between gap-3 p-4 text-xs text-muted">
        <p>
          {filtered.length === 0
            ? "បង្ហាញ 0 លទ្ធផល"
            : `បង្ហាញ ${start + 1} ដល់ ${start + rows.length} នៃ ${filtered.length} លទ្ធផលសរុប`}
        </p>
        <nav className="flex items-center gap-1" aria-label="Pagination">
          <button
            type="button"
            onClick={() => setPage(currentPage - 1)}
            disabled={currentPage === 1}
            aria-label="Previous page"
            className="rounded-md border border-line p-1.5 disabled:opacity-40"
          >
            <ChevronLeft className="h-4 w-4" />
          </button>
          {Array.from({ length: pageCount }, (_, i) => i + 1).map((p) => (
            <button
              key={p}
              type="button"
              onClick={() => setPage(p)}
              aria-current={p === currentPage ? "page" : undefined}
              className={cn(
                "h-8 w-8 rounded-md border text-xs",
                p === currentPage ? "border-ink bg-ink font-medium text-white" : "border-line hover:bg-surface"
              )}
            >
              {p}
            </button>
          ))}
          <button
            type="button"
            onClick={() => setPage(currentPage + 1)}
            disabled={currentPage === pageCount}
            aria-label="Next page"
            className="rounded-md border border-line p-1.5 disabled:opacity-40"
          >
            <ChevronRight className="h-4 w-4" />
          </button>
        </nav>
      </div>
    </section>
  );
}
