import { BarChart2, TrendingUp, DollarSign, Users, Download } from "lucide-react";
import PageHeader from "@/components/ui/PageHeader";

const MONTHLY_DATA = [
  { month: "មករា", revenue: 32400, bookings: 2140, passengers: 8900 },
  { month: "កុម្ភៈ", revenue: 28900, bookings: 1890, passengers: 7800 },
  { month: "មីនា", revenue: 35600, bookings: 2340, passengers: 9500 },
  { month: "មេសា", revenue: 31200, bookings: 2050, passengers: 8300 },
  { month: "ឧសភា", revenue: 38900, bookings: 2560, passengers: 10200 },
  { month: "មិថុនា", revenue: 42100, bookings: 2780, passengers: 11000 },
  { month: "កក្កដា", revenue: 44500, bookings: 2920, passengers: 11600 },
  { month: "សីហា", revenue: 46200, bookings: 3040, passengers: 12100 },
  { month: "កញ្ញា", revenue: 41800, bookings: 2750, passengers: 10900 },
  { month: "តុលា", revenue: 43600, bookings: 2870, passengers: 11400 },
  { month: "វិច្ឆិកា", revenue: 48920, bookings: 3892, passengers: 12480 },
];

const TOP_ROUTES = [
  { route: "ភ្នំពេញ → សៀមរាប", revenue: 18460, trips: 1420, occupancy: 94 },
  { route: "ភ្នំពេញ → ព្រះសីហនុ", revenue: 12740, trips: 980, occupancy: 88 },
  { route: "ភ្នំពេញ → បាត់ដំបង", revenue: 9000, trips: 750, occupancy: 82 },
  { route: "ភ្នំពេញ → កំពត", revenue: 5880, trips: 490, occupancy: 79 },
  { route: "ភ្នំពេញ → តាកែវ", revenue: 2840, trips: 420, occupancy: 91 },
];

const MAX_REVENUE = 48920;

export default function ReportsPage() {
  const totalRevenue = MONTHLY_DATA.reduce((s, d) => s + d.revenue, 0);
  const totalBookings = MONTHLY_DATA.reduce((s, d) => s + d.bookings, 0);
  const totalPassengers = MONTHLY_DATA.reduce((s, d) => s + d.passengers, 0);

  return (
    <div className="space-y-6">
      <PageHeader
        title="របាយការណ៍ & វិភាគ"
        description="ទិន្នន័យស្ថិតិ ចំណូល និងការវិភាគប្រតិបត្តិការប្រចាំខែ"
        actions={
          <button type="button" className="inline-flex items-center gap-2 rounded-lg border border-line bg-white px-4 py-2 text-sm font-medium hover:bg-surface transition-colors">
            <Download className="h-4 w-4" /> ទាញយករបាយការណ៍
          </button>
        }
      />

      {/* Summary cards */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {[
          { label: "ចំណូលប្រចាំឆ្នាំ", value: `$${totalRevenue.toLocaleString()}`, note: "+18.4% ធៀបឆ្នាំមុន", positive: true, icon: DollarSign, cls: "bg-emerald-50 text-emerald-600" },
          { label: "ការកក់ប្រចាំឆ្នាំ", value: totalBookings.toLocaleString(), note: "+12.1% ធៀបឆ្នាំមុន", positive: true, icon: BarChart2, cls: "bg-blue-50 text-blue-600" },
          { label: "អ្នកដំណើរប្រចាំឆ្នាំ", value: totalPassengers.toLocaleString(), note: "+9.8% ធៀបឆ្នាំមុន", positive: true, icon: Users, cls: "bg-orange-50 text-accent" },
          { label: "ការកើនឡើងប្រចាំខែ", value: "+8.3%", note: "ធៀបខែ តុលា 2026", positive: true, icon: TrendingUp, cls: "bg-purple-50 text-purple-600" },
        ].map((c) => (
          <div key={c.label} className="rounded-xl border border-line bg-white p-4 shadow-sm">
            <div className="flex items-start justify-between gap-2">
              <p className="text-xs text-muted">{c.label}</p>
              <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${c.cls}`}>
                <c.icon className="h-4 w-4" />
              </span>
            </div>
            <p className="mt-3 text-2xl font-bold">{c.value}</p>
            <p className={`mt-1 text-xs font-medium ${c.positive ? "text-emerald-600" : "text-muted"}`}>{c.note}</p>
          </div>
        ))}
      </div>

      <div className="grid gap-4 xl:grid-cols-[3fr_2fr]">
        {/* Monthly Revenue Chart */}
        <section className="rounded-xl border border-line bg-white p-5 shadow-sm">
          <div className="flex items-start justify-between mb-6">
            <div>
              <h2 className="font-bold text-base">ចំណូលប្រចាំខែ</h2>
              <p className="mt-0.5 text-xs text-muted">ឆ្នាំ 2026 — ជាដុល្លារ</p>
            </div>
            <ul className="flex gap-4 text-xs text-muted">
              <li className="flex items-center gap-1.5"><span className="h-3 w-3 rounded-sm bg-ink" />ចំណូល</li>
            </ul>
          </div>
          <div className="flex h-48 items-end justify-around gap-1 border-b border-line">
            {MONTHLY_DATA.map((d) => (
              <div key={d.month} className="flex h-full flex-1 flex-col items-center justify-end gap-1">
                <span className="text-[9px] font-semibold text-muted">${Math.round(d.revenue/1000)}k</span>
                <div
                  className="w-full max-w-[32px] rounded-t-md bg-ink hover:opacity-80 transition-opacity"
                  style={{ height: `${(d.revenue / MAX_REVENUE) * 100}%` }}
                  title={`$${d.revenue.toLocaleString()}`}
                />
              </div>
            ))}
          </div>
          <div className="flex justify-around gap-1 pt-2 text-[10px] text-muted">
            {MONTHLY_DATA.map((d) => (
              <span key={d.month} className="flex-1 text-center">{d.month}</span>
            ))}
          </div>
        </section>

        {/* Top Routes */}
        <section className="rounded-xl border border-line bg-white p-5 shadow-sm">
          <h2 className="font-bold text-base mb-1">ផ្លូវវិ៍ពេញនិយម</h2>
          <p className="text-xs text-muted mb-4">ចំណូលខ្ពស់ជាងគេ</p>
          <ol className="divide-y divide-line">
            {TOP_ROUTES.map((r, i) => (
              <li key={r.route} className="flex items-center gap-3 py-3">
                <span className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full text-xs font-bold ${i === 0 ? "bg-accent text-white" : "bg-surface text-muted"}`}>
                  {i + 1}
                </span>
                <div className="min-w-0 flex-1">
                  <p className="truncate text-sm font-semibold">{r.route}</p>
                  <p className="text-xs text-muted">{r.trips.toLocaleString()} ដំណើរ · {r.occupancy}%</p>
                </div>
                <p className="text-sm font-bold shrink-0">${r.revenue.toLocaleString()}</p>
              </li>
            ))}
          </ol>
        </section>
      </div>

      {/* Monthly breakdown table */}
      <section className="rounded-xl border border-line bg-white shadow-sm">
        <div className="border-b border-line p-4">
          <h2 className="font-bold">ទិន្នន័យប្រចាំខែ</h2>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">ខែ</th>
                <th className="px-4 py-3 font-semibold">ចំណូល</th>
                <th className="px-4 py-3 font-semibold">ការកក់</th>
                <th className="px-4 py-3 font-semibold">អ្នកដំណើរ</th>
                <th className="px-4 py-3 font-semibold">ការកើនឡើង</th>
              </tr>
            </thead>
            <tbody>
              {MONTHLY_DATA.map((d, i) => {
                const prev = MONTHLY_DATA[i - 1];
                const growth = prev ? (((d.revenue - prev.revenue) / prev.revenue) * 100).toFixed(1) : null;
                return (
                  <tr key={d.month} className="border-b border-line last:border-0 hover:bg-surface/50">
                    <td className="px-4 py-3 font-semibold">{d.month}</td>
                    <td className="px-4 py-3 font-bold text-accent">${d.revenue.toLocaleString()}</td>
                    <td className="px-4 py-3">{d.bookings.toLocaleString()}</td>
                    <td className="px-4 py-3">{d.passengers.toLocaleString()}</td>
                    <td className={`px-4 py-3 text-xs font-semibold ${growth === null ? "text-muted" : parseFloat(growth) >= 0 ? "text-emerald-600" : "text-red-500"}`}>
                      {growth === null ? "—" : `${parseFloat(growth) >= 0 ? "+" : ""}${growth}%`}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}
