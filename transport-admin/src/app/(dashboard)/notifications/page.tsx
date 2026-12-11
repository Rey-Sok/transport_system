"use client";

import { useState } from "react";
import {
  Bell,
  Ticket,
  AlertTriangle,
  Settings,
  DollarSign,
  Check,
  Trash2,
} from "lucide-react";
import { cn } from "@/lib/utils";
import PageTopBar from "@/components/ui/PageTopBar";
import KpiGrid, { type KpiItem } from "@/components/ui/KpiGrid";
import DataCard from "@/components/ui/DataCard";
import { BreakdownCard, QuickLinksCard } from "@/components/ui/PageInsights";
import { ui } from "@/components/ui/uiClasses";
import { useToast } from "@/components/ui/ToastProvider";
import { MOCK_NOTIFICATIONS } from "@/lib/mock/notifications";
import type { NotificationType } from "@/lib/mock/notifications";

const TYPE_ICON: Record<NotificationType, typeof Bell> = {
  booking: Ticket,
  alert: AlertTriangle,
  system: Settings,
  payment: DollarSign,
};
const TYPE_CLASS: Record<NotificationType, string> = {
  booking: "bg-blue-50 text-blue-600",
  alert: "bg-amber-50 text-amber-600",
  system: "bg-purple-50 text-purple-600",
  payment: "bg-emerald-50 text-emerald-600",
};
const TYPE_LABEL: Record<NotificationType, string> = {
  booking: "ការកក់",
  alert: "ការជូនដំណឹង",
  system: "ប្រព័ន្ធ",
  payment: "ការទូទាត់",
};

export default function NotificationsPage() {
  const { toast } = useToast();
  const [items, setItems] = useState(MOCK_NOTIFICATIONS);
  const [filter, setFilter] = useState<"all" | "unread">("all");
  const unread = items.filter((n) => !n.read).length;
  const list = filter === "unread" ? items.filter((n) => !n.read) : items;

  function markAllRead() {
    setItems((prev) => prev.map((n) => ({ ...n, read: true })));
    toast.success("បានសម្គាល់ការជូនដំណឹងទាំងអស់ថាបានអាន");
  }

  function removeItem(id: string) {
    setItems((prev) => prev.filter((n) => n.id !== id));
    toast.info("បានលុបការជូនដំណឹង");
  }

  const kpiItems: KpiItem[] = [
    {
      id: "total",
      label: "ការជូនដំណឹងសរុប",
      value: items.length,
      note: "ព្រឹត្តិការណ៍ទាំងអស់",
      icon: Bell,
      tone: "accent",
      featured: true,
    },
    {
      id: "unread",
      label: "មិនទាន់បានអាន",
      value: unread,
      note: "ត្រូវការពិនិត្យ",
      icon: AlertTriangle,
      tone: "amber",
    },
    {
      id: "bookings",
      label: "ការកក់",
      value: items.filter((n) => n.type === "booking").length,
      note: "ព្រឹត្តិការណ៍កក់សំបុត្រ",
      icon: Ticket,
      tone: "blue",
    },
    {
      id: "system",
      label: "ការជូនដំណឹងប្រព័ន្ធ",
      value: items.filter((n) => n.type === "system").length,
      note: "បច្ចុប្បន្នភាពប្រព័ន្ធ",
      icon: Settings,
      tone: "violet",
    },
  ];

  return (
    <div className={ui.page}>
      <PageTopBar
        icon={Bell}
        title="មជ្ឈមណ្ឌលការជូនដំណឹង"
        description="តាមដានព្រឹត្តិការណ៍ការកក់ ការទូទាត់ និងការជូនដំណឹងពីប្រព័ន្ធ។"
        actions={
          <button type="button" onClick={markAllRead} className={ui.primaryBtn}>
            <Check className="h-4 w-4" />
            សម្គាល់ទាំងអស់ថាបានអាន
          </button>
        }
      />

      <KpiGrid items={kpiItems} />

      <section className="grid min-w-0 gap-4 lg:grid-cols-12">
        <div className="min-w-0 lg:col-span-7">
          <BreakdownCard
            title="ការវិភាគតាមប្រភេទការជូនដំណឹង"
            subtitle="សមាមាត្រព្រឹត្តិការណ៍ប្រព័ន្ធ"
            rows={[
              {
                label: "ការកក់សំបុត្រ (Booking)",
                count: items.filter((n) => n.type === "booking").length,
                pct: Math.round((items.filter((n) => n.type === "booking").length / Math.max(1, items.length)) * 100),
                barClass: "bg-blue-500",
              },
              {
                label: "ការទូទាត់ (Payment)",
                count: items.filter((n) => n.type === "payment").length,
                pct: Math.round((items.filter((n) => n.type === "payment").length / Math.max(1, items.length)) * 100),
                barClass: "bg-emerald-500",
              },
              {
                label: "ការជូនដំណឹង (Alert)",
                count: items.filter((n) => n.type === "alert").length,
                pct: Math.round((items.filter((n) => n.type === "alert").length / Math.max(1, items.length)) * 100),
                barClass: "bg-amber-500",
              },
              {
                label: "ប្រព័ន្ធ (System)",
                count: items.filter((n) => n.type === "system").length,
                pct: Math.round((items.filter((n) => n.type === "system").length / Math.max(1, items.length)) * 100),
                barClass: "bg-violet-500",
              },
            ]}
          />
        </div>
        <div className="min-w-0 lg:col-span-5">
          <QuickLinksCard
            title="ស្ថានភាព & តំណភ្ជាប់"
            stats={[
              {
                label: "បានអានរួចរាល់",
                value: `${items.length - unread} ការជូនដំណឹង`,
                icon: Check,
                iconClass: "text-emerald-500",
              },
              {
                label: "មិនទាន់បានអាន",
                value: `${unread} ការជូនដំណឹង`,
                icon: AlertTriangle,
                iconClass: "text-amber-500",
              },
            ]}
            links={[
              { label: "ការកក់សំបុត្រ", href: "/bookings", icon: Ticket, primary: true },
              { label: "ការកំណត់ប្រព័ន្ធ", href: "/settings", icon: Settings },
            ]}
          />
        </div>
      </section>

      <DataCard
        toolbar={
          <>
            <div className={ui.pillGroup}>
              {(["all", "unread"] as const).map((f) => (
                <button
                  key={f}
                  type="button"
                  onClick={() => setFilter(f)}
                  className={filter === f ? ui.pillActive : ui.pillIdle}
                >
                  {f === "all" ? "ទាំងអស់" : `មិនទាន់បានអាន (${unread})`}
                </button>
              ))}
            </div>
            <p className="text-xs text-muted">
              បង្ហាញ <span className="font-semibold text-ink">{list.length}</span>{" "}
              ការជូនដំណឹង
            </p>
          </>
        }
      >
        {list.length === 0 ? (
          <div className="px-5 py-12 text-center text-xs text-muted">
            មិនមានការជូនដំណឹងទេ
          </div>
        ) : (
          <ul className="divide-y divide-line">
            {list.map((n) => {
              const Icon = TYPE_ICON[n.type];
              return (
                <li
                  key={n.id}
                  className={cn(
                    "flex items-start gap-4 px-5 py-4 transition-colors hover:bg-surface/50",
                    !n.read && "bg-blue-50/30"
                  )}
                >
                  <span
                    className={`mt-0.5 flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${TYPE_CLASS[n.type]}`}
                  >
                    <Icon className="h-4.5 w-4.5" />
                  </span>
                  <div className="min-w-0 flex-1">
                    <div className="flex items-start justify-between gap-2">
                      <div>
                        <span
                          className={cn(
                            "rounded-md px-2 py-0.5 text-[10px] font-semibold uppercase tracking-wide",
                            TYPE_CLASS[n.type]
                          )}
                        >
                          {TYPE_LABEL[n.type]}
                        </span>
                        <p className="mt-1.5 text-sm font-semibold text-ink">
                          {n.title}
                        </p>
                      </div>
                      <div className="flex shrink-0 items-center gap-2">
                        {!n.read && (
                          <span className="h-2 w-2 rounded-full bg-accent" />
                        )}
                        <span className="whitespace-nowrap text-xs text-muted">
                          {n.time}
                        </span>
                        <button
                          type="button"
                          onClick={() => removeItem(n.id)}
                          className={ui.dangerIconBtn}
                          title="លុប"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </div>
                    </div>
                    <p className="mt-1 text-xs leading-relaxed text-muted">
                      {n.message}
                    </p>
                  </div>
                </li>
              );
            })}
          </ul>
        )}
      </DataCard>
    </div>
  );
}
