import Link from "next/link";
import DataCard from "@/components/ui/DataCard";
import { cn } from "@/lib/utils";
import type { TopRoute } from "@/types/dashboard";

interface TopRoutesProps {
  routes: TopRoute[];
}

export default function TopRoutes({ routes }: TopRoutesProps) {
  return (
    <DataCard
      title="ផ្លូវពេញនិយម"
      headerRight={
        <Link
          href="/routes"
          className="text-xs font-semibold text-accent hover:underline"
        >
          មើលទាំងអស់
        </Link>
      }
      bodyClassName="p-5"
    >
      {routes.length === 0 ? (
        <div className="flex h-44 items-center justify-center text-xs text-muted">
          មិនទាន់មានទិន្នន័យផ្លូវទេ
        </div>
      ) : (
        <ol className="divide-y divide-line">
          {routes.slice(0, 5).map((route, index) => (
            <li
              key={route.id}
              className="flex items-center gap-3 py-2.5 first:pt-0 last:pb-0"
            >
              <span
                className={cn(
                  "flex h-6 w-6 shrink-0 items-center justify-center rounded-lg text-[11px] font-bold tabular-nums",
                  index === 0
                    ? "bg-accent text-white"
                    : "bg-surface text-muted"
                )}
              >
                {index + 1}
              </span>
              <div className="min-w-0 flex-1">
                <p className="truncate text-xs font-semibold text-ink">
                  {route.name}
                </p>
                <p className="text-[11px] text-muted tabular-nums">
                  {route.tickets.toLocaleString("en-US")} សំបុត្រ
                </p>
              </div>
              <span className="shrink-0 text-xs font-bold text-ink tabular-nums">
                ${route.revenue.toLocaleString("en-US")}
              </span>
            </li>
          ))}
        </ol>
      )}
    </DataCard>
  );
}
