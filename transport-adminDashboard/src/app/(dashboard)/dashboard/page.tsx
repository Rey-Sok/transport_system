import { Banknote, Bus, CalendarDays, Download, Armchair, SlidersHorizontal, Ticket, Users } from "lucide-react";
import StatCard from "@/components/dashboard/StatCard";
import TopRoutes from "@/components/dashboard/TopRoutes";
import TripsTable from "@/components/dashboard/TripsTable";
import WeeklyChart from "@/components/dashboard/WeeklyChart";
import PageHeader from "@/components/ui/PageHeader";
import { MOCK_STATS, MOCK_TOP_ROUTES, MOCK_TRIPS, MOCK_WEEKLY } from "@/lib/mock/dashboard";

const STAT_STYLE: Record<string, { icon: typeof Users; className: string }> = {
  passengers: { icon: Users, className: "bg-orange-50 text-accent" },
  bookings: { icon: Ticket, className: "bg-slate-100 text-ink" },
  trips: { icon: CalendarDays, className: "bg-emerald-50 text-emerald-600" },
  buses: { icon: Bus, className: "bg-blue-50 text-blue-600" },
  occupancy: { icon: Armchair, className: "bg-orange-50 text-accent" },
  revenue: { icon: Banknote, className: "bg-emerald-50 text-emerald-600" },
};

export default function DashboardPage() {
  return (
    <div className="space-y-6">
      <PageHeader
        title="ផ្ទាំងគ្រប់គ្រង និងទិដ្ឋភាពទូទៅ"
        description="គ្រប់គ្រងទិន្នន័យប្រតិបត្តិការ អ្នកដំណើរ និងចំណូលប្រចាំថ្ងៃ និងតាមដានប្រូប្រែចំពោះក្រុមហ៊ុនតាមពេលវេលាពិតប្រាកដ"
        actions={
          <div className="flex gap-2">
            <button
              type="button"
              className="inline-flex items-center gap-2 rounded-lg border border-line bg-white px-4 py-2 text-sm font-medium text-ink hover:bg-surface transition-colors"
            >
              <Download className="h-4 w-4" aria-hidden="true" />
              ទាញយករបាយការណ៍
            </button>
            <button
              type="button"
              className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors"
            >
              <SlidersHorizontal className="h-4 w-4" aria-hidden="true" />
              តម្រងទិន្នន័យ
            </button>
          </div>
        }
      />

      <div className="grid grid-cols-2 gap-4 md:grid-cols-3 xl:grid-cols-6">
        {MOCK_STATS.map((stat) => {
          const style = STAT_STYLE[stat.id];
          return <StatCard key={stat.id} stat={stat} icon={style.icon} iconClassName={style.className} />;
        })}
      </div>

      <div className="grid gap-4 xl:grid-cols-[3fr_2fr]">
        <WeeklyChart data={MOCK_WEEKLY} />
        <TopRoutes routes={MOCK_TOP_ROUTES} />
      </div>

      <TripsTable trips={MOCK_TRIPS} />
    </div>
  );
}
