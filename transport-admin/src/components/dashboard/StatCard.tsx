import type { LucideIcon } from "lucide-react";
import Link from "next/link";
import { cn } from "@/lib/utils";
import type { DashboardStat } from "@/types/dashboard";

interface StatCardProps {
  stat: DashboardStat;
  icon: LucideIcon;
  iconClassName: string;
  href: string;
}

export default function StatCard({ stat, icon: Icon, iconClassName, href }: StatCardProps) {
  return (
    <Link
      href={href}
      aria-label={`${stat.label}: ${stat.value}`}
      className="block rounded-xl border border-line bg-white p-4 shadow-sm transition-shadow hover:shadow-md focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent"
    >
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
    </Link>
  );
}
