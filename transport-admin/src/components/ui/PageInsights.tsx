import Link from "next/link";
import { ArrowUpRight, type LucideIcon } from "lucide-react";
import DataCard from "@/components/ui/DataCard";

export interface BreakdownRow {
  label: string;
  count: number | string;
  pct: number;
  barClass: string;
}

export interface QuickLinkItem {
  label: string;
  href: string;
  icon: LucideIcon;
  primary?: boolean;
}

export interface InsightStat {
  label: string;
  value: string | number;
  icon: LucideIcon;
  iconClass?: string;
}

interface BreakdownCardProps {
  title: string;
  subtitle?: string;
  headerRight?: React.ReactNode;
  rows: BreakdownRow[];
}

export function BreakdownCard({
  title,
  subtitle,
  headerRight,
  rows,
}: BreakdownCardProps) {
  return (
    <DataCard
      title={title}
      subtitle={subtitle}
      headerRight={headerRight}
      bodyClassName="space-y-3.5 p-5"
    >
      {rows.map((row) => (
        <div key={row.label}>
          <div className="flex items-center justify-between text-xs">
            <span className="font-medium text-ink">{row.label}</span>
            <span className="text-muted tabular-nums">
              {row.count} ({Math.max(0, Math.min(100, row.pct))}%)
            </span>
          </div>
          <div className="mt-1.5 h-2 overflow-hidden rounded-full bg-surface">
            <div
              className={`h-full rounded-full transition-all duration-500 ${row.barClass}`}
              style={{ width: `${Math.max(0, Math.min(100, row.pct))}%` }}
            />
          </div>
        </div>
      ))}
    </DataCard>
  );
}

interface QuickLinksCardProps {
  title?: string;
  subtitle?: string;
  stats: InsightStat[];
  links: QuickLinkItem[];
}

export function QuickLinksCard({
  title = "សង្ខេប & តំណភ្ជាប់រហ័ស",
  subtitle,
  stats,
  links,
}: QuickLinksCardProps) {
  return (
    <DataCard
      title={title}
      subtitle={subtitle}
      bodyClassName="flex h-full flex-col justify-between p-5"
    >
      <div className="space-y-3">
        {stats.map((s) => (
          <div
            key={s.label}
            className="flex items-center justify-between text-xs"
          >
            <span className="flex items-center gap-2 text-muted">
              <s.icon className={`h-3.5 w-3.5 ${s.iconClass ?? "text-accent"}`} />
              {s.label}
            </span>
            <span className="font-bold text-ink tabular-nums">{s.value}</span>
          </div>
        ))}
      </div>

      {links.length > 0 && (
        <div className="mt-5 grid grid-cols-2 gap-2 border-t border-line pt-4">
          {links.map((item) => (
            <Link
              key={item.href + item.label}
              href={item.href}
              className={
                item.primary
                  ? "inline-flex items-center justify-center gap-1.5 rounded-xl bg-accent px-3 py-2 text-xs font-semibold text-white transition hover:bg-accent-dark"
                  : "inline-flex items-center justify-center gap-1.5 rounded-xl border border-line bg-surface/60 px-3 py-2 text-xs font-semibold text-ink transition hover:border-accent/40 hover:bg-surface"
              }
            >
              <item.icon className="h-3.5 w-3.5 shrink-0" />
              <span className="truncate">{item.label}</span>
              <ArrowUpRight className="h-3 w-3 shrink-0 opacity-70" />
            </Link>
          ))}
        </div>
      )}
    </DataCard>
  );
}
