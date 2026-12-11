import DataCard from "@/components/ui/DataCard";
import type { WeeklyPoint } from "@/types/dashboard";

interface WeeklyChartProps {
  data: WeeklyPoint[];
}

export default function WeeklyChart({ data }: WeeklyChartProps) {
  const maxRevenue = Math.max(100, ...data.map((d) => d.revenue));
  const maxTickets = Math.max(10, ...data.map((d) => d.tickets));

  return (
    <DataCard
      title="ការកក់ និងចំណូល"
      headerRight={
        <div className="flex items-center gap-3 text-[11px] text-muted">
          <span className="flex items-center gap-1.5">
            <span className="h-2 w-2 rounded-full bg-ink dark:bg-sky-400" />
            ចំណូល
          </span>
          <span className="flex items-center gap-1.5">
            <span className="h-2 w-2 rounded-full bg-accent" />
            សំបុត្រ
          </span>
        </div>
      }
      bodyClassName="p-5"
    >
      <div
        role="img"
        aria-label={`Weekly revenue and tickets: ${data
          .map((d) => `${d.day} $${d.revenue}, ${d.tickets} tickets`)
          .join("; ")}`}
        className="flex h-44 items-end justify-around gap-3 border-b border-line px-2 pt-2"
      >
        {data.map((point) => (
          <div
            key={point.day}
            className="flex h-full flex-1 items-end justify-center gap-1.5"
          >
            <div
              className="w-4 max-w-[42%] rounded-t-md bg-ink transition-all hover:opacity-80 dark:bg-sky-400 sm:w-6"
              style={{
                height: `${Math.max(4, Math.min(100, (point.revenue / maxRevenue) * 100))}%`,
              }}
              title={`$${point.revenue.toLocaleString("en-US")}`}
            />
            <div
              className="w-4 max-w-[42%] rounded-t-md bg-accent transition-all hover:opacity-80 sm:w-6"
              style={{
                height: `${Math.max(4, Math.min(100, (point.tickets / maxTickets) * 100))}%`,
              }}
              title={`${point.tickets} សំបុត្រ`}
            />
          </div>
        ))}
      </div>

      <div
        className="mt-2 flex justify-around gap-3 px-2 text-[11px] text-muted"
        aria-hidden="true"
      >
        {data.map((point) => (
          <span key={point.day} className="flex-1 text-center font-medium">
            {point.day}
          </span>
        ))}
      </div>
    </DataCard>
  );
}
