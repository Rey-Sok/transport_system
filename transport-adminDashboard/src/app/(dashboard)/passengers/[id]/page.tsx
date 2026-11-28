import Link from "next/link";
import { ChevronLeft, MessageSquare, Mail, Save, X } from "lucide-react";
import { MOCK_PASSENGERS } from "@/lib/mock/passengers";
import { notFound } from "next/navigation";

interface Props {
  params: Promise<{ id: string }>;
}

export default async function PassengerDetailPage({ params }: Props) {
  const { id } = await params;
  const passenger = MOCK_PASSENGERS.find((p) => p.id.replace("#", "") === id);
  if (!passenger) notFound();

  const initials = passenger.initials;

  return (
    <div className="space-y-6">
      {/* Back + title */}
      <div>
        <Link
          href="/passengers"
          className="inline-flex items-center gap-1.5 text-sm text-muted hover:text-ink transition-colors mb-3"
        >
          <ChevronLeft className="h-4 w-4" />
          ត្រឡប់
        </Link>
        <h1 className="text-2xl font-bold text-ink">ព័ត៌មានលម្អិតអ្នកដំណើរ</h1>
      </div>

      <div className="grid gap-6 lg:grid-cols-[300px_1fr]">
        {/* Left profile card */}
        <div className="space-y-4">
          <div className="rounded-xl border border-line bg-white p-6 text-center shadow-sm">
            <div className="mx-auto flex h-20 w-20 items-center justify-center rounded-full bg-accent text-2xl font-bold text-white">
              {initials}
            </div>
            <h2 className="mt-4 text-lg font-bold text-ink">{passenger.fullName}</h2>
            <p className="text-sm text-muted">{passenger.email}</p>
          </div>

          <div className="rounded-xl border border-line bg-white p-5 shadow-sm">
            <div className="flex items-center justify-between mb-4">
              <h3 className="font-semibold text-sm">សូចនាករសង្ខេប</h3>
              <span className="text-muted text-xs">✎</span>
            </div>
            <div className="grid grid-cols-2 gap-4 text-center">
              <div>
                <p className="text-xs text-muted mb-1">ការធ្វើដំណើរសរុប</p>
                <p className="text-xl font-bold text-ink">{passenger.trips} <span className="text-sm font-normal">ដង</span></p>
              </div>
              <div>
                <p className="text-xs text-muted mb-1">ចំណាយសរុប</p>
                <p className="text-xl font-bold text-accent">${passenger.totalSpend.toFixed(2)}</p>
              </div>
            </div>
            <div className="mt-4 space-y-2 text-xs text-muted border-t border-line pt-4">
              <div className="flex justify-between">
                <span>ការលក់ដំបូងធ្វើដំណើរ:</span>
                <span className="text-ink font-medium">{passenger.firstTrip}</span>
              </div>
              <div className="flex justify-between">
                <span>ព្រូលបន្ថែមមស្ថានភាព:</span>
                <span className="text-ink font-medium">{passenger.lastActive}</span>
              </div>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-3">
            <button type="button" className="flex flex-col items-center gap-1 rounded-xl border border-line bg-white p-3 text-xs text-muted hover:bg-surface transition-colors shadow-sm">
              <MessageSquare className="h-5 w-5" />
              គស
            </button>
            <button type="button" className="flex flex-col items-center gap-1 rounded-xl border border-line bg-white p-3 text-xs text-muted hover:bg-surface transition-colors shadow-sm">
              <Mail className="h-5 w-5" />
              ផ្ញើអ៊ីមែល
            </button>
          </div>
        </div>

        {/* Right detail card */}
        <div className="rounded-xl border border-line bg-white shadow-sm">
          {/* Tabs */}
          <div className="flex border-b border-line">
            <button type="button" className="flex items-center gap-2 border-b-2 border-accent px-5 py-3.5 text-sm font-semibold text-accent">
              <span>👤</span> ព័ត៌មានចាស់ស្ពូ
            </button>
            <button type="button" className="flex items-center gap-2 border-b-2 border-transparent px-5 py-3.5 text-sm text-muted hover:text-ink transition-colors">
              <span>📋</span> ប្រវត្តិការកក់សំបុត្រ
            </button>
          </div>

          <div className="p-6">
            <h3 className="font-bold text-base text-ink">កែប្រែព័ត៌មានអ្នកដំណើរ</h3>
            <p className="mt-1 text-xs text-muted mb-6">ធ្វើបច្ចុប្បន្នភាពព័ត៌មានអ្នកដំណើរ និងព័ត៌មានផ្ទាល់ខ្លួន</p>

            <div className="grid gap-4 sm:grid-cols-2">
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">តាមគ្រួស</label>
                <div className="flex items-center rounded-lg border border-line px-3 py-2.5 text-sm bg-surface/50">
                  <span className="flex-1">{passenger.fullName.split(" ")[0]}</span>
                  <span className="text-muted">👤</span>
                </div>
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">នាមត្រកូល</label>
                <div className="flex items-center rounded-lg border border-line px-3 py-2.5 text-sm bg-surface/50">
                  <span className="flex-1">{passenger.fullName.split(" ")[1] ?? ""}</span>
                  <span className="text-muted">🔤</span>
                </div>
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">លេខទូរស័ព្ទ</label>
                <div className="flex items-center rounded-lg border border-line px-3 py-2.5 text-sm bg-surface/50">
                  <span className="flex-1">{passenger.phone}</span>
                  <span className="text-emerald-500">✓</span>
                </div>
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">អ៊ីម៉ែល</label>
                <div className="flex items-center rounded-lg border border-line px-3 py-2.5 text-sm bg-surface/50">
                  <span className="flex-1">{passenger.email}</span>
                  <span className="text-muted">✉</span>
                </div>
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">ភេទ</label>
                <div className="flex items-center rounded-lg border border-line px-3 py-2.5 text-sm bg-surface/50">
                  <span className="flex-1">{passenger.gender}</span>
                  <span className="text-muted">▾</span>
                </div>
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">ថ្ងៃខែឆ្នាំកំណើត</label>
                <div className="flex items-center rounded-lg border border-line px-3 py-2.5 text-sm bg-surface/50">
                  <span className="flex-1">{passenger.dob}</span>
                  <span className="text-muted">📅</span>
                </div>
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">លេខខ្មែរ</label>
                <div className="rounded-lg border border-line px-3 py-2.5 text-sm bg-surface/50 text-muted">
                  {passenger.nationalId || "......................"}
                </div>
              </div>
              <div>
                <label className="block text-xs font-semibold text-muted mb-1.5">បំបាត់លេខខ្មែរ</label>
                <div className="rounded-lg border border-line px-3 py-2.5 text-sm bg-surface/50 text-muted">
                  {passenger.passport || "......................"}
                </div>
              </div>
              <div className="sm:col-span-2">
                <label className="block text-xs font-semibold text-muted mb-1.5">ស្ថានភាព</label>
                <div className="flex items-center rounded-lg border border-line px-3 py-2.5 text-sm bg-surface/50">
                  <span className={`flex-1 font-semibold ${passenger.status === "active" ? "text-emerald-600" : "text-orange-600"}`}>
                    {passenger.status === "active" ? "សកម្ម" : "អសកម្ម"}
                  </span>
                </div>
              </div>
            </div>

            <div className="mt-6 flex justify-end gap-3">
              <Link href="/passengers" className="inline-flex items-center gap-2 rounded-lg border border-line px-4 py-2 text-sm font-medium hover:bg-surface transition-colors">
                <X className="h-4 w-4" />
                លោះបន
              </Link>
              <button type="button" className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white hover:bg-accent-dark transition-colors">
                <Save className="h-4 w-4" />
                អនុម័តបន្ថែមមូលដ្ឋានព័ត៌មាន
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
