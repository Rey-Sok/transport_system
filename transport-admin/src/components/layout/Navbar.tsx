"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { Menu, Bell, Moon, Sun } from "lucide-react";
import { getPageMeta } from "@/constants/navigation";
import { useTheme } from "@/components/ui/ThemeProvider";
import type { StaffUser } from "@/types/api";

interface NavbarProps {
  onMenuClick: () => void;
  user?: StaffUser | null;
}

export default function Navbar({ onMenuClick, user }: NavbarProps) {
  const pathname = usePathname();
  const { theme, toggleTheme } = useTheme();
  const pageMeta = getPageMeta(pathname);

  const fullName =
    user && (user.first_name || user.last_name)
      ? `${user.first_name ?? ""} ${user.last_name ?? ""}`.trim()
      : "Admin CamRide";
  const roleLabel = user?.role ? user.role.toUpperCase() : "Super Admin";
  const initials =
    user && (user.first_name || user.last_name)
      ? `${user.first_name?.[0] ?? ""}${user.last_name?.[0] ?? ""}`.toUpperCase() || "AD"
      : "AD";

  return (
    <header className="sticky top-0 z-20 flex min-h-16 items-center justify-between gap-4 border-b border-line bg-white px-4 py-2.5 sm:px-6">
      <div className="flex min-w-0 items-center gap-3">
        <button
          onClick={onMenuClick}
          className="rounded-md p-2 text-muted hover:bg-surface lg:hidden"
          aria-label="Open menu"
        >
          <Menu className="h-5 w-5" />
        </button>
        <div className="min-w-0">
          <h1 className="truncate text-base font-bold text-ink sm:text-lg">
            {pageMeta.title}
          </h1>
          <p className="hidden truncate text-xs text-muted sm:block">
            {pageMeta.description}
          </p>
        </div>
      </div>

      <div className="flex shrink-0 items-center gap-2 sm:gap-4">
        {/* Dark / Light mode toggle */}
        <button
          type="button"
          onClick={toggleTheme}
          title={theme === "dark" ? "ប្តូរទៅផ្ទាំងភ្លឺ (Light Mode)" : "ប្តូរទៅផ្ទាំងងងឹត (Dark Mode)"}
          aria-label={theme === "dark" ? "Switch to light mode" : "Switch to dark mode"}
          className="rounded-lg border border-line p-2 text-muted hover:bg-surface hover:text-ink transition-colors"
        >
          {theme === "dark" ? <Sun className="h-4 w-4 text-amber-400" /> : <Moon className="h-4 w-4" />}
        </button>
        {/* Notification bell */}
        <Link
          href="/notifications"
          className="relative rounded-md p-2 text-muted hover:bg-surface transition-colors"
          aria-label="Notifications"
        >
          <Bell className="h-5 w-5" />
          <span className="absolute right-1 top-1 flex h-4 w-4 items-center justify-center rounded-full bg-accent text-[9px] font-bold text-white">
            3
          </span>
        </Link>
        {/* User info */}
        <Link href="/profile" className="flex items-center gap-3 hover:opacity-90 transition-opacity">
          <div className="hidden text-right leading-tight sm:block">
            <p className="text-sm font-semibold text-ink">{fullName}</p>
            <p className="text-xs text-muted">{roleLabel}</p>
          </div>
          <div className="flex h-9 w-9 items-center justify-center rounded-full bg-ink text-white text-sm font-bold select-none">
            {initials}
          </div>
        </Link>
      </div>
    </header>
  );
}
