import type { LucideIcon } from "lucide-react";
import { cn } from "@/lib/utils";
import type { DashboardStat } from "@/types/dashboard";

interface StatCardProps {
  stat: DashboardStat;
  icon: LucideIcon;
  iconClassName: string;
}

export default function StatCard({ stat, icon: Icon, iconClassName }: StatCardProps) {
  return (
    <div className="rounded-xl border border-line bg-white p-4 shadow-sm hover:shadow-md transition-shadow">
      <div className="flex items-start justify-between gap-2">
        <p className="text-xs text-muted leading-snug">{stat.label}</p>
        <span className={cn("flex h-9 w-9 shrink-0 items-center justify-center rounded-lg", iconClassName)}>
          <Icon className="h-4 w-4" aria-hidden="true" />
        </span>
      </div>
      <p className="mt-3 text-2xl font-bold tracking-tight">{stat.value}</p>
      <p className={cn("mt-1 text-xs font-medium", stat.tone === "positive" ? "text-emerald-600" : "text-muted")}>
        {stat.note}
      </p>
    </div>
  );
}
