import type { LucideIcon } from "lucide-react";

interface PageTopBarProps {
  icon: LucideIcon;
  title: string;
  description?: string;
  actions?: React.ReactNode;
}

/**
 * Clean, human-crafted page header bar placed at the top of each sidebar page body.
 */
export default function PageTopBar({
  icon: Icon,
  title,
  description,
  actions,
}: PageTopBarProps) {
  return (
    <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
      <div className="flex min-w-0 items-center gap-3.5">
        <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl border border-accent/20 bg-accent/10 text-accent">
          <Icon className="h-5 w-5" aria-hidden="true" />
        </span>
        <div className="min-w-0">
          <h2 className="truncate text-lg font-bold tracking-tight text-ink sm:text-xl">
            {title}
          </h2>
          {description && (
            <p className="mt-0.5 truncate text-xs text-muted">{description}</p>
          )}
        </div>
      </div>

      {actions && (
        <div className="flex flex-wrap items-center gap-2.5 sm:shrink-0">
          {actions}
        </div>
      )}
    </div>
  );
}
