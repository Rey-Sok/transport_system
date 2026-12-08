import type { LucideIcon } from "lucide-react";

interface DashboardPanelProps {
  title: string;
  description?: string;
  icon: LucideIcon;
  action?: React.ReactNode;
  children: React.ReactNode;
}

export default function DashboardPanel({
  title,
  description,
  icon: Icon,
  action,
  children,
}: DashboardPanelProps) {
  return (
    <section className="min-w-0 overflow-hidden rounded-2xl border border-line bg-white shadow-sm transition-colors duration-200">
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-line px-5 py-4 sm:px-6">
        <div className="flex items-center gap-3">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-surface text-muted transition-colors duration-200">
            <Icon className="h-5 w-5" />
          </div>
          <div>
            <h3 className="text-sm font-bold text-ink">{title}</h3>
            {description && <p className="mt-0.5 text-xs text-muted">{description}</p>}
          </div>
        </div>
        {action}
      </div>
      <div className="p-5 sm:p-6">{children}</div>
    </section>
  );
}
