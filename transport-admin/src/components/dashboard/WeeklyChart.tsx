import type { WeeklyPoint } from "@/types/dashboard";

interface WeeklyChartProps {
  data: WeeklyPoint[];
}

export default function WeeklyChart({ data }: WeeklyChartProps) {
  const maxRevenue = Math.max(100, ...data.map((d) => d.revenue));
  const maxTickets = Math.max(10, ...data.map((d) => d.tickets));

  return (
    <section className="rounded-xl border border-line bg-white p-5 shadow-sm transition-colors duration-200">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <h2 className="font-bold text-base">ស្ថិតិនៃការកក់សំបុត្រ និងចំណូលប្រចាំសប្តាហ៍</h2>
          <p className="mt-0.5 text-xs text-muted">
            ${maxRevenue.toLocaleString("en-US")} / {maxTickets} សំបុត្រ
          </p>
        </div>
        <ul className="flex gap-5 text-xs text-muted">
          <li className="flex items-center gap-1.5">
            <span className="h-3 w-3 rounded-sm bg-ink transition-colors duration-200 dark:bg-sky-400" />
            ចំណូល ($)
          </li>
          <li className="flex items-center gap-1.5">
            <span className="h-3 w-3 rounded-sm bg-accent" />
            សំបុត្រ
          </li>
        </ul>
      </div>

      <div
        role="img"
        aria-label={`Weekly revenue and tickets: ${data
          .map((d) => `${d.day} $${d.revenue}, ${d.tickets} tickets`)
          .join("; ")}`}
        className="mt-6 flex h-56 items-end justify-around gap-2 border-b border-line px-2"
      >
        {data.map((point) => (
          <div key={point.day} className="flex h-full flex-1 items-end justify-center gap-2">
            <div
              className="w-6 max-w-[40%] rounded-t-md bg-ink transition-all hover:opacity-80 dark:bg-sky-400 sm:w-10"
              style={{ height: `${Math.min(100, (point.revenue / maxRevenue) * 100)}%` }}
              title={`$${point.revenue.toLocaleString("en-US")}`}
            />
            <div
              className="w-6 max-w-[40%] rounded-t-md bg-accent transition-all hover:opacity-80 sm:w-10"
              style={{ height: `${Math.min(100, (point.tickets / maxTickets) * 100)}%` }}
              title={`${point.tickets} សំបុត្រ`}
            />
          </div>
        ))}
      </div>
      <div className="flex justify-around gap-2 px-2 pt-2 text-xs text-muted" aria-hidden="true">
        {data.map((point) => (
          <span key={point.day} className="flex-1 text-center font-medium">
            {point.day}
          </span>
        ))}
      </div>

      <p className="mt-4 text-xs text-muted">
        វិធីសាស្ត្រគណនាលើទិន្នន័យបន្ទាប់ 30 ថ្ងៃ →
      </p>
    </section>
  );
}
