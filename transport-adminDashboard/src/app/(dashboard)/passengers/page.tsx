import { Users, UserCheck, UserX, UserPlus, Download, Plus, SlidersHorizontal } from "lucide-react";
import PageHeader from "@/components/ui/PageHeader";
import PassengerTable from "@/components/passengers/PassengerTable";
import { MOCK_PASSENGERS, PASSENGER_STATS } from "@/lib/mock/passengers";

const statCards = [
  {
    label: "អ្នកដំណើរសរុប",
    value: PASSENGER_STATS.total.toLocaleString("en-US"),
    note: "+14.2% ធៀបខែមុន",
    tone: "positive" as const,
    icon: Users,
    iconClass: "bg-orange-50 text-accent",
  },
  {
    label: "អសកម្ម / សកម្ម",
    value: PASSENGER_STATS.active.toLocaleString("en-US"),
    note: `${PASSENGER_STATS.activePercent}% អ្នកដំណើរសកម្ម`,
    tone: "positive" as const,
    icon: UserCheck,
    iconClass: "bg-emerald-50 text-emerald-600",
  },
  {
    label: "អសកម្ម / ត្រូវ",
    value: PASSENGER_STATS.inactive.toLocaleString("en-US"),
    note: `${PASSENGER_STATS.inactivePercent}% ចំណែកសរុប`,
    tone: "neutral" as const,
    icon: UserX,
    iconClass: "bg-orange-50 text-orange-500",
  },
  {
    label: "ចុះឈ្មោះថ្ងៃនេះ",
    value: PASSENGER_STATS.newToday.toLocaleString("en-US"),
    note: "+8.5% ធៀបខែមុន",
    tone: "positive" as const,
    icon: UserPlus,
    iconClass: "bg-blue-50 text-blue-600",
  },
];

export default function PassengersPage() {
  return (
    <div className="space-y-6">
      <PageHeader
        title="ការគ្រប់គ្រងអ្នកដំណើរ"
        description="គ្រប់គ្រង និងតាមដានព័ត៌មានអ្នកដំណើរ ប្រវត្តិការធ្វើដំណើរ និងស្ថានភាពគណនី"
        actions={
          <div className="flex flex-wrap gap-2">
            <button type="button" className="inline-flex items-center gap-2 rounded-lg border border-line bg-white px-4 py-2 text-sm font-medium hover:bg-surface transition-colors">
              <Download className="h-4 w-4" />
              ទាំងជ្រុងទ្រង់
            </button>
            <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-emerald-600 px-4 py-2 text-sm font-semibold text-white hover:bg-emerald-700 transition-colors">
              <Plus className="h-4 w-4" />
              បន្ថែមអ្នកដំណើរ
            </button>
            <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
              <SlidersHorizontal className="h-4 w-4" />
              តម្រងទិន្នន័យ
            </button>
          </div>
        }
      />

      {/* Stat cards */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {statCards.map((card) => (
          <div key={card.label} className="rounded-xl border border-line bg-white p-4 shadow-sm">
            <div className="flex items-start justify-between gap-2">
              <p className="text-xs text-muted">{card.label}</p>
              <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${card.iconClass}`}>
                <card.icon className="h-4 w-4" />
              </span>
            </div>
            <p className="mt-3 text-2xl font-bold">{card.value}</p>
            <p className={`mt-1 text-xs font-medium ${card.tone === "positive" ? "text-emerald-600" : "text-muted"}`}>
              {card.note}
            </p>
          </div>
        ))}
      </div>

      <PassengerTable passengers={MOCK_PASSENGERS} />
    </div>
  );
}
