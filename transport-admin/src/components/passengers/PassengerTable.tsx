"use client";

import { useState, useMemo } from "react";
import Link from "next/link";
import { Search, Eye, Trash2, Loader2 } from "lucide-react";
import { cn } from "@/lib/utils";
import { formatDateTime, getInitials } from "@/lib/format";
import DataCard from "@/components/ui/DataCard";
import { ui } from "@/components/ui/uiClasses";
import type { ApiPassenger } from "@/types/api";

interface PassengerTableProps {
  passengers: ApiPassenger[];
  total: number;
  loading?: boolean;
  onDelete?: (id: number) => Promise<void>;
  footer?: React.ReactNode;
}

const AVATAR_COLORS = [
  "bg-blue-500",
  "bg-purple-500",
  "bg-emerald-500",
  "bg-rose-500",
  "bg-amber-500",
  "bg-cyan-500",
];

export default function PassengerTable({
  passengers,
  total,
  loading,
  onDelete,
  footer,
}: PassengerTableProps) {
  const [query, setQuery] = useState("");
  const [deletingId, setDeletingId] = useState<number | null>(null);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return passengers;
    return passengers.filter((p) => {
      const fullName = `${p.first_name} ${p.last_name}`.toLowerCase();
      return (
        fullName.includes(q) ||
        p.phone_number.includes(q) ||
        p.email.toLowerCase().includes(q) ||
        String(p.passenger_id).includes(q)
      );
    });
  }, [passengers, query]);

  async function handleDelete(p: ApiPassenger) {
    if (!onDelete) return;
    if (!window.confirm(`លុបអ្នកដំណើរ "${p.first_name} ${p.last_name}"?`))
      return;
    setDeletingId(p.passenger_id);
    try {
      await onDelete(p.passenger_id);
    } finally {
      setDeletingId(null);
    }
  }

  return (
    <DataCard
      toolbar={
        <>
          <div className="relative min-w-64 flex-1 max-w-sm">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="ស្វែងរកតាមឈ្មោះ, លេខទូរស័ព្ទ, អ៊ីម៉ែល"
              className={ui.searchInput}
            />
          </div>
          <p className="text-xs text-muted">
            បង្ហាញ{" "}
            <span className="font-semibold text-ink">{filtered.length}</span>{" "}
            ក្នុងចំណោម{" "}
            <span className="font-semibold text-ink">
              {total.toLocaleString("en-US")}
            </span>
          </p>
        </>
      }
      footer={footer}
    >
      <div className="overflow-x-auto">
        <table className="w-full min-w-[700px] text-left text-sm">
          <thead className="border-b border-line bg-surface/60">
            <tr>
              <th className={ui.th}>លេខអត្តសញ្ញាណ ID</th>
              <th className={ui.th}>អ្នកដំណើរ</th>
              <th className={ui.th}>អ៊ីម៉ែល / ភេទ</th>
              <th className={ui.th}>ចុះឈ្មោះ</th>
              <th className={ui.th}>ស្ថានភាព</th>
              <th className={ui.th}>សកម្មភាព</th>
            </tr>
          </thead>
          <tbody>
            {loading ? (
              <tr>
                <td colSpan={6} className="px-5 py-12 text-center text-xs text-muted">
                  <span className="inline-flex items-center gap-2">
                    <Loader2 className="h-4 w-4 animate-spin text-accent" />
                    កំពុងទាញយកទិន្នន័យ...
                  </span>
                </td>
              </tr>
            ) : filtered.length === 0 ? (
              <tr>
                <td colSpan={6} className="px-5 py-12 text-center text-xs text-muted">
                  រកមិនឃើញអ្នកដំណើរ។
                </td>
              </tr>
            ) : (
              filtered.map((p, idx) => {
                const fullName = `${p.first_name} ${p.last_name}`.trim();
                const avatarColor = AVATAR_COLORS[idx % AVATAR_COLORS.length];
                const { date } = formatDateTime(p.created_at);
                return (
                  <tr key={p.passenger_id} className={ui.tr}>
                    <td className={`${ui.td} font-mono text-xs font-semibold text-ink`}>
                      #PAX-{p.passenger_id}
                    </td>
                    <td className={ui.td}>
                      <div className="flex items-center gap-3">
                        <span
                          className={cn(
                            "flex h-9 w-9 shrink-0 items-center justify-center rounded-full text-xs font-bold text-white",
                            avatarColor
                          )}
                        >
                          {getInitials(p.first_name, p.last_name)}
                        </span>
                        <div>
                          <p className="font-semibold text-ink">
                            {fullName || "—"}
                          </p>
                          <p className="text-xs text-accent">{p.phone_number}</p>
                        </div>
                      </div>
                    </td>
                    <td className={ui.td}>
                      <p className="text-sm text-ink">{p.email}</p>
                      <p className="text-xs text-muted">{p.gender || "—"}</p>
                    </td>
                    <td className={`${ui.td} text-xs text-muted`}>{date}</td>
                    <td className={ui.td}>
                      <span
                        className={cn(
                          "inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold",
                          p.status === "active"
                            ? "bg-emerald-50 text-emerald-700"
                            : "bg-orange-50 text-orange-700"
                        )}
                      >
                        <span className="h-1.5 w-1.5 rounded-full bg-current" />
                        {p.status === "active"
                          ? "សកម្ម"
                          : p.status === "suspended"
                            ? "ត្រូវបានផ្អាក"
                            : "អសកម្ម"}
                      </span>
                    </td>
                    <td className={ui.td}>
                      <div className="flex items-center gap-1">
                        <Link
                          href={`/passengers/${p.passenger_id}`}
                          className={ui.iconBtn}
                          title="មើលព័ត៌មាន"
                        >
                          <Eye className="h-4 w-4" />
                        </Link>
                        {onDelete && (
                          <button
                            type="button"
                            disabled={deletingId === p.passenger_id}
                            onClick={() => handleDelete(p)}
                            className={`${ui.dangerIconBtn} disabled:opacity-50`}
                            title="លុប"
                          >
                            <Trash2 className="h-4 w-4" />
                          </button>
                        )}
                      </div>
                    </td>
                  </tr>
                );
              })
            )}
          </tbody>
        </table>
      </div>
    </DataCard>
  );
}
