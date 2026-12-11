import Link from "next/link";
import { ArrowUpRight, type LucideIcon } from "lucide-react";
import { cn } from "@/lib/utils";

export type KpiTone = "accent" | "blue" | "emerald" | "amber" | "violet" | "slate";

export interface KpiItem {
  id?: string;
  label: string;
  value: string | number;
  note: string;
  icon: LucideIcon;
  tone?: KpiTone;
  badge?: string;
  featured?: boolean;
  href?: string;
}

const TONE_MAP: Record<
  KpiTone,
  { iconBg: string; iconText: string; bar: string; badge: string }
> = {
  accent: {
    iconBg: "bg-orange-50 dark:bg-orange-500/15",
    iconText: "text-accent dark:text-orange-400",
    bar: "bg-accent",
    badge: "bg-orange-50 text-accent dark:bg-orange-500/15 dark:text-orange-300",
  },
  blue: {
    iconBg: "bg-blue-50 dark:bg-blue-500/15",
    iconText: "text-blue-600 dark:text-blue-400",
    bar: "bg-blue-500",
    badge: "bg-blue-50 text-blue-700 dark:bg-blue-500/15 dark:text-blue-300",
  },
  emerald: {
    iconBg: "bg-emerald-50 dark:bg-emerald-500/15",
    iconText: "text-emerald-600 dark:text-emerald-400",
    bar: "bg-emerald-500",
    badge: "bg-emerald-50 text-emerald-700 dark:bg-emerald-500/15 dark:text-emerald-300",
  },
  amber: {
    iconBg: "bg-amber-50 dark:bg-amber-500/15",
    iconText: "text-amber-600 dark:text-amber-400",
    bar: "bg-amber-500",
    badge: "bg-amber-50 text-amber-700 dark:bg-amber-500/15 dark:text-amber-300",
  },
  violet: {
    iconBg: "bg-violet-50 dark:bg-violet-500/15",
    iconText: "text-violet-600 dark:text-violet-400",
    bar: "bg-violet-500",
    badge: "bg-violet-50 text-violet-700 dark:bg-violet-500/15 dark:text-violet-300",
  },
  slate: {
    iconBg: "bg-slate-100 dark:bg-slate-700/40",
    iconText: "text-ink dark:text-slate-200",
    bar: "bg-slate-400",
    badge: "bg-slate-100 text-muted dark:bg-slate-700/50 dark:text-slate-300",
  },
};

function KpiCardInner({ item }: { item: KpiItem }) {
  const tone = TONE_MAP[item.tone ?? (item.featured ? "accent" : "blue")];
  const Icon = item.icon;

  return (
    <div
      className={cn(
        "group relative flex h-full flex-col justify-between overflow-hidden rounded-2xl border p-4 transition-all duration-200",
        item.featured
          ? "border-accent/35 bg-gradient-to-br from-orange-50/90 via-white to-white shadow-sm dark:border-accent/40 dark:from-orange-500/15 dark:via-[#131f33] dark:to-[#131f33]"
          : "border-line bg-white shadow-sm hover:border-accent/30",
        item.href && "hover:-translate-y-0.5 hover:shadow-md"
      )}
    >
      {/* Top row: icon + label + optional badge */}
      <div className="flex items-center justify-between gap-2">
        <div className="flex min-w-0 items-center gap-2.5">
          <span
            className={cn(
              "flex h-9 w-9 shrink-0 items-center justify-center rounded-xl",
              tone.iconBg,
              tone.iconText
            )}
          >
            <Icon className="h-4 w-4" aria-hidden="true" />
          </span>
          <span className="truncate text-xs font-semibold text-muted">
            {item.label}
          </span>
        </div>

        {item.badge ? (
          <span
            className={cn(
              "inline-flex shrink-0 items-center gap-0.5 rounded-full px-2 py-0.5 text-[11px] font-semibold tabular-nums",
              tone.badge
            )}
          >
            {item.badge}
          </span>
        ) : item.href ? (
          <ArrowUpRight className="h-4 w-4 shrink-0 text-muted/60 transition-transform group-hover:-translate-y-0.5 group-hover:translate-x-0.5 group-hover:text-accent" />
        ) : null}
      </div>

      {/* Middle: metric value */}
      <p className="mt-4 text-2xl font-bold tracking-tight text-ink tabular-nums">
        {item.value}
      </p>

      {/* Bottom row: note + subtle indicator bar */}
      <div className="mt-3 flex items-center justify-between gap-3">
        <span className="truncate text-[11px] text-muted">{item.note}</span>
        <span
          className={cn("h-1 w-9 shrink-0 rounded-full opacity-80", tone.bar)}
          aria-hidden="true"
        />
      </div>
    </div>
  );
}

interface KpiGridProps {
  items: KpiItem[];
  loading?: boolean;
}

/**
 * Unified 4-column KPI strip matching the clean template structure.
 */
export default function KpiGrid({ items, loading = false }: KpiGridProps) {
  if (loading) {
    return (
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        {Array.from({ length: 4 }).map((_, i) => (
          <div
            key={i}
            className="h-[132px] animate-pulse rounded-2xl border border-line bg-white p-4"
          >
            <div className="flex items-center gap-2.5">
              <div className="h-9 w-9 rounded-xl bg-surface" />
              <div className="h-3 w-24 rounded bg-surface" />
            </div>
            <div className="mt-5 h-7 w-28 rounded bg-surface" />
            <div className="mt-4 flex items-center justify-between">
              <div className="h-2.5 w-20 rounded bg-surface" />
              <div className="h-1 w-9 rounded-full bg-surface" />
            </div>
          </div>
        ))}
      </div>
    );
  }

  return (
    <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
      {items.map((item) =>
        item.href ? (
          <Link key={item.id ?? item.label} href={item.href} className="block">
            <KpiCardInner item={item} />
          </Link>
        ) : (
          <div key={item.id ?? item.label}>
            <KpiCardInner item={item} />
          </div>
        )
      )}
    </div>
  );
}
