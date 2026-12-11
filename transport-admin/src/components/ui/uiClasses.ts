/**
 * Shared Tailwind utility class presets for consistent controls across all admin pages.
 */
export const ui = {
  page: "mx-auto max-w-[1600px] space-y-5 pb-8",
  input:
    "w-full rounded-xl border border-line bg-white px-3.5 py-2 text-sm text-ink outline-none transition focus:border-accent focus:ring-2 focus:ring-accent/15",
  searchInput:
    "w-full rounded-xl border border-line bg-white py-2 pl-9 pr-3.5 text-sm text-ink outline-none transition focus:border-accent focus:ring-2 focus:ring-accent/15",
  select:
    "rounded-xl border border-line bg-white px-3 py-2 text-sm text-ink outline-none transition focus:border-accent focus:ring-2 focus:ring-accent/15",
  primaryBtn:
    "inline-flex items-center justify-center gap-2 rounded-xl bg-accent px-4 py-2.5 text-xs font-bold text-white shadow-sm transition hover:bg-accent-dark disabled:cursor-not-allowed disabled:opacity-50 sm:text-sm",
  secondaryBtn:
    "inline-flex items-center justify-center gap-2 rounded-xl border border-line bg-white px-3.5 py-2.5 text-xs font-semibold text-ink shadow-sm transition hover:border-accent/40 hover:bg-surface disabled:cursor-not-allowed disabled:opacity-50 sm:text-sm",
  pillGroup: "inline-flex flex-wrap items-center gap-1 rounded-xl bg-surface p-1",
  pillActive: "rounded-lg bg-accent px-3 py-1.5 text-xs font-semibold text-white shadow-sm",
  pillIdle: "rounded-lg px-3 py-1.5 text-xs font-medium text-muted transition hover:text-ink",
  th: "px-5 py-3 text-[11px] font-semibold uppercase tracking-wider text-muted",
  td: "px-5 py-3.5",
  tr: "border-b border-line last:border-0 transition-colors hover:bg-surface/50",
  iconBtn:
    "rounded-lg p-1.5 text-muted transition-colors hover:bg-surface hover:text-ink",
  dangerIconBtn:
    "rounded-lg p-1.5 text-muted transition-colors hover:bg-red-50 hover:text-red-600",
  label: "mb-1.5 block text-xs font-semibold text-muted",
} as const;
