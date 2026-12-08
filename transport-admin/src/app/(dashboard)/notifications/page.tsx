"use client";

import { useState } from "react";
import { Bell, Ticket, AlertTriangle, Settings, DollarSign, Check, Trash2 } from "lucide-react";
import { cn } from "@/lib/utils";
import PageHero from "@/components/ui/PageHero";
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

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="NOTIFICATIONS CENTER"
        badgeIcon={Bell}
        title="មជ្ឈមណ្ឌលការជូនដំណឹង"
        description="តាមដានព្រឹត្តិការណ៍ការកក់ ការទូទាត់ និងការជូនដំណឹងពីប្រព័ន្ធ។"
        actions={
          <button
            type="button"
            onClick={markAllRead}
            className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
          >
            <Check className="h-4 w-4" /> សម្គាល់ទាំងអស់ថាបានអាន
          </button>
        }
        metrics={[
          { label: "សរុប", value: items.length, sublabel: "ការជូនដំណឹង", icon: Bell, tone: "blue" },
          { label: "មិនទាន់បានអាន", value: unread, sublabel: "ត្រូវការពិនិត្យ", icon: AlertTriangle, tone: "amber" },
        ]}
      />

      {/* Stats */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {[
          { label: "ការជូនដំណឹងសរុប", value: items.length, cls: "bg-blue-50 text-blue-600", icon: Bell },
          { label: "មិនទាន់បានអាន", value: unread, cls: "bg-orange-50 text-accent", icon: Bell },
          { label: "ការកក់", value: items.filter(n => n.type === "booking").length, cls: "bg-slate-100 text-ink", icon: Ticket },
          { label: "ការជូនដំណឹងប្រព័ន្ធ", value: items.filter(n => n.type === "system").length, cls: "bg-purple-50 text-purple-600", icon: Settings },
        ].map((c) => (
          <div key={c.label} className="rounded-xl border border-line bg-white p-4 shadow-sm">
            <div className="flex items-start justify-between gap-2">
              <p className="text-xs text-muted">{c.label}</p>
              <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${c.cls}`}>
                <c.icon className="h-4 w-4" />
              </span>
            </div>
            <p className="mt-3 text-2xl font-bold">{c.value}</p>
          </div>
        ))}
      </div>

      {/* Notification list */}
      <section className="rounded-xl border border-line bg-white shadow-sm">
        <div className="flex items-center justify-between border-b border-line p-4">
          <div className="flex gap-1">
            {(["all", "unread"] as const).map((f) => (
              <button key={f} type="button" onClick={() => setFilter(f)}
                className={cn("rounded-lg px-3 py-1.5 text-sm transition-colors",
                  filter === f ? "bg-ink font-semibold text-white" : "bg-surface text-muted hover:bg-line"
                )}>
                {f === "all" ? "ទាំងអស់" : `មិនទាន់បានអាន (${unread})`}
              </button>
            ))}
          </div>
        </div>

        <ul className="divide-y divide-line">
          {list.map((n) => {
            const Icon = TYPE_ICON[n.type];
            return (
              <li key={n.id} className={cn("flex items-start gap-4 p-4 transition-colors hover:bg-surface/50", !n.read && "bg-blue-50/30")}>
                <span className={`mt-0.5 flex h-10 w-10 shrink-0 items-center justify-center rounded-full ${TYPE_CLASS[n.type]}`}>
                  <Icon className="h-5 w-5" />
                </span>
                <div className="min-w-0 flex-1">
                  <div className="flex items-start justify-between gap-2">
                    <div>
                      <span className={cn("text-[10px] font-semibold uppercase tracking-wide px-1.5 py-0.5 rounded", TYPE_CLASS[n.type])}>
                        {TYPE_LABEL[n.type]}
                      </span>
                      <p className={cn("mt-1 font-semibold text-sm", !n.read && "text-ink")}>{n.title}</p>
                    </div>
                    <div className="flex shrink-0 items-center gap-2">
                      {!n.read && <span className="h-2 w-2 rounded-full bg-accent" />}
                      <span className="text-xs text-muted whitespace-nowrap">{n.time}</span>
                      <button
                        type="button"
                        onClick={() => removeItem(n.id)}
                        className="rounded-md p-1 text-muted hover:bg-red-50 hover:text-red-500 transition-colors"
                      >
                        <Trash2 className="h-3.5 w-3.5" />
                      </button>
                    </div>
                  </div>
                  <p className="mt-1 text-sm text-muted">{n.message}</p>
                </div>
              </li>
            );
          })}
        </ul>
      </section>
    </div>
  );
}
