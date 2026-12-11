import { cn } from "@/lib/utils";

interface DataCardProps {
  title?: string;
  subtitle?: string;
  headerRight?: React.ReactNode;
  toolbar?: React.ReactNode;
  footer?: React.ReactNode;
  className?: string;
  bodyClassName?: string;
  children: React.ReactNode;
}

/**
 * Clean bordered panel card used for tables, charts, and structured forms.
 */
export default function DataCard({
  title,
  subtitle,
  headerRight,
  toolbar,
  footer,
  className,
  bodyClassName,
  children,
}: DataCardProps) {
  const hasHeader = Boolean(title || subtitle || headerRight);

  return (
    <section
      className={cn(
        "min-w-0 overflow-hidden rounded-2xl border border-line bg-white shadow-sm",
        className
      )}
    >
      {hasHeader && (
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-line px-5 py-4">
          <div className="min-w-0">
            {title && (
              <h3 className="truncate text-sm font-bold text-ink">{title}</h3>
            )}
            {subtitle && (
              <p className="mt-0.5 truncate text-xs text-muted">{subtitle}</p>
            )}
          </div>
          {headerRight && (
            <div className="flex shrink-0 items-center gap-2">{headerRight}</div>
          )}
        </div>
      )}

      {toolbar && (
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-line px-5 py-3.5">
          {toolbar}
        </div>
      )}

      <div className={bodyClassName}>{children}</div>

      {footer && (
        <div className="flex flex-wrap items-center justify-between gap-3 border-t border-line px-5 py-3.5 text-xs text-muted">
          {footer}
        </div>
      )}
    </section>
  );
}
