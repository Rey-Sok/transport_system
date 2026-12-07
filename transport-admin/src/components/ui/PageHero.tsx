import type { LucideIcon } from "lucide-react";
import { Activity } from "lucide-react";

export interface HeroMetric {
  label: string;
  value: string | number;
  sublabel?: string;
  icon: LucideIcon;
  tone?: "blue" | "emerald" | "amber";
}

interface PageHeroProps {
  badge?: string;
  badgeIcon?: LucideIcon;
  title: string;
  description: string;
  actions?: React.ReactNode;
  metrics?: HeroMetric[];
  statusCard?: {
    title: string;
    subtitle: string;
    pill: string;
    icon: LucideIcon;
  };
}

export default function PageHero({
  badge = "CAMRIDE MANAGEMENT",
  badgeIcon: BadgeIcon = Activity,
  title,
  description,
  actions,
  metrics,
  statusCard,
}: PageHeroProps) {
  const hasRight = (metrics && metrics.length > 0) || statusCard;

  return (
    <section className="relative overflow-hidden rounded-3xl bg-gradient-to-r from-[#0b192e] via-[#12253f] to-[#1b3a63] p-6 text-white shadow-xl shadow-slate-950/15 dark:border dark:border-white/10 sm:p-8">
      <div className="pointer-events-none absolute -right-16 -top-32 h-80 w-80 rounded-full border-[40px] border-white/[0.04]" />
      <div className="pointer-events-none absolute -right-8 bottom-[-100px] h-64 w-64 rounded-full bg-accent/15 blur-3xl" />

      <div
        className={`relative z-10 grid gap-8 ${
          hasRight ? "lg:grid-cols-[1fr_auto] lg:items-center" : ""
        }`}
      >
        <div className="max-w-2xl">
          <div className="mb-4 inline-flex items-center gap-2 rounded-full border border-white/15 bg-white/10 px-3 py-1.5 text-xs font-semibold text-blue-100">
            <BadgeIcon className="h-3.5 w-3.5" />
            {badge}
          </div>

          <h2 className="text-2xl font-bold tracking-tight sm:text-3xl">{title}</h2>

          <p className="mt-3 max-w-xl text-sm leading-7 text-blue-100/80">
            {description}
          </p>

          {actions && <div className="mt-6 flex flex-wrap gap-3">{actions}</div>}
        </div>

        {hasRight && (
          <div className="grid grid-cols-2 gap-3 sm:min-w-[320px]">
            {metrics?.map((m) => {
              const Icon = m.icon;
              const toneClass =
                m.tone === "emerald"
                  ? "text-emerald-200"
                  : m.tone === "amber"
                    ? "text-amber-200"
                    : "text-blue-200";
              return (
                <div
                  key={m.label}
                  className="rounded-2xl border border-white/10 bg-white/[0.08] p-4 backdrop-blur"
                >
                  <div className={`flex items-center gap-2 ${toneClass}`}>
                    <Icon className="h-4 w-4" />
                    <span className="text-xs">{m.label}</span>
                  </div>
                  <p className="mt-3 text-2xl font-bold sm:text-3xl">{m.value}</p>
                  {m.sublabel && (
                    <p className="mt-1 text-xs text-blue-200/70">{m.sublabel}</p>
                  )}
                </div>
              );
            })}

            {statusCard && (
              <div className="col-span-2 flex items-center justify-between gap-3 rounded-2xl border border-white/10 bg-white/[0.08] p-4 backdrop-blur">
                <div className="flex items-center gap-3">
                  <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-emerald-400/15 text-emerald-300">
                    <statusCard.icon className="h-5 w-5" />
                  </div>
                  <div>
                    <p className="text-sm font-semibold">{statusCard.title}</p>
                    <p className="mt-0.5 text-xs text-blue-200/70">
                      {statusCard.subtitle}
                    </p>
                  </div>
                </div>
                <span className="flex shrink-0 items-center gap-2 rounded-full bg-emerald-400/15 px-3 py-1.5 text-xs font-bold text-emerald-300">
                  <span className="h-2 w-2 animate-pulse rounded-full bg-emerald-400" />
                  {statusCard.pill}
                </span>
              </div>
            )}
          </div>
        )}
      </div>
    </section>
  );
}
