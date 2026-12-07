import { TrendingUp } from "lucide-react";
import { cn } from "@/lib/utils";
import type { TopRoute } from "@/types/dashboard";

interface TopRoutesProps {
  routes: TopRoute[];
}

export default function TopRoutes({ routes }: TopRoutesProps) {
  return (
    <section className="rounded-xl border border-line bg-white p-5 shadow-sm flex flex-col transition-colors duration-200">
      <div className="flex items-start justify-between">
        <div>
          <h2 className="font-bold text-base">ផ្លូវធ្វើដំណើរពេញនិយមបំផុត</h2>
          <p className="mt-0.5 text-xs text-muted">តាមចំនួនសំបុត្រដែលបានកក់</p>
        </div>
        <TrendingUp className="h-5 w-5 text-muted" />
      </div>

      <ol className="mt-4 flex-1 divide-y divide-line">
        {routes.map((route, index) => (
          <li key={route.id} className="flex items-center gap-3 py-3">
            <span
              className={cn(
                "flex h-7 w-7 shrink-0 items-center justify-center rounded-full text-xs font-bold",
                index === 0 ? "bg-accent text-white" : "bg-surface text-muted"
              )}
            >
              {index + 1}
            </span>
            <div className="min-w-0 flex-1">
              <p className="truncate text-sm font-semibold">{route.name}</p>
              <p className="text-xs text-muted">{route.tickets.toLocaleString("en-US")} សំបុត្រ</p>
            </div>
            <div className="text-right shrink-0">
              <p className="text-sm font-bold">${route.revenue.toLocaleString("en-US")}</p>
              <p className={cn("text-xs font-medium", route.occupancy >= 85 ? "text-emerald-600" : "text-accent")}>
                {route.occupancy}% បានកក់
              </p>
            </div>
          </li>
        ))}
      </ol>

      <div className="mt-3 pt-3 border-t border-line flex justify-between text-xs">
        <p className="text-muted">សរុប {routes.length} ផ្លូវ</p>
        <button type="button" className="text-accent font-semibold hover:underline">
          មើលបន្ថែម →
        </button>
      </div>
    </section>
  );
}
