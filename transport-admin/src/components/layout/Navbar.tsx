"use client";

import { useMemo, useState } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { Menu, Bell, Moon, Sun, Search, Calendar } from "lucide-react";
import { NAV_ITEMS, getPageMeta } from "@/constants/navigation";
import { useTheme } from "@/components/ui/ThemeProvider";
import type { StaffUser } from "@/types/api";

interface NavbarProps {
  onMenuClick: () => void;
  user?: StaffUser | null;
}

export default function Navbar({ onMenuClick, user }: NavbarProps) {
  const pathname = usePathname();
  const router = useRouter();
  const { theme, toggleTheme } = useTheme();
  const pageMeta = getPageMeta(pathname);
  const [navQuery, setNavQuery] = useState("");
  const [searchFocused, setSearchFocused] = useState(false);

  const todayLabel = useMemo(() => {
    try {
      return new Date().toLocaleDateString("km-KH", {
        weekday: "short",
        year: "numeric",
        month: "short",
        day: "numeric",
      });
    } catch {
      return "";
    }
  }, []);

  const navMatches = useMemo(() => {
    const q = navQuery.trim().toLowerCase();
    if (!q) return NAV_ITEMS.slice(0, 6);
    return NAV_ITEMS.filter(
      (item) =>
        item.label.toLowerCase().includes(q) ||
        item.href.toLowerCase().includes(q)
    );
  }, [navQuery]);

  const fullName =
    user && (user.first_name || user.last_name)
      ? `${user.first_name ?? ""} ${user.last_name ?? ""}`.trim()
      : "Admin CamRide";
  const roleLabel = user?.role ? user.role.toUpperCase() : "Super Admin";
  const initials =
    user && (user.first_name || user.last_name)
      ? `${user.first_name?.[0] ?? ""}${user.last_name?.[0] ?? ""}`.toUpperCase() ||
        "AD"
      : "AD";

  return (
    <header className="sticky top-0 z-20 flex h-16 items-center justify-between gap-4 border-b border-line bg-white px-4 sm:px-6">
      <div className="flex min-w-0 items-center gap-3">
        <button
          onClick={onMenuClick}
          className="rounded-lg p-2 text-muted hover:bg-surface lg:hidden"
          aria-label="Open menu"
        >
          <Menu className="h-5 w-5" />
        </button>
        <div className="min-w-0">
          <h1 className="truncate text-sm font-bold text-ink sm:text-base">
            {pageMeta.title}
          </h1>
          {todayLabel && (
            <p className="hidden items-center gap-1.5 text-[11px] text-muted sm:flex">
              <Calendar className="h-3 w-3" />
              {todayLabel}
            </p>
          )}
        </div>
      </div>

      {/* Quick page jump search matching clean SaaS header */}
      <div className="relative hidden w-72 md:block">
        <Search className="pointer-events-none absolute left-3 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-muted" />
        <input
          type="search"
          value={navQuery}
          onFocus={() => setSearchFocused(true)}
          onBlur={() => setTimeout(() => setSearchFocused(false), 150)}
          onChange={(e) => setNavQuery(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === "Enter" && navMatches[0]) {
              router.push(navMatches[0].href);
              setNavQuery("");
              setSearchFocused(false);
            }
          }}
          placeholder="ស្វែងរកទំព័រក្នុងប្រព័ន្ធ..."
          className="w-full rounded-xl border border-line bg-surface/60 py-1.5 pl-8 pr-3 text-xs text-ink outline-none transition focus:border-accent focus:bg-white"
        />
        {searchFocused && navMatches.length > 0 && (
          <div className="absolute left-0 right-0 top-full mt-1.5 overflow-hidden rounded-xl border border-line bg-white py-1 shadow-xl">
            {navMatches.map((item) => {
              const Icon = item.icon;
              return (
                <button
                  key={item.href}
                  type="button"
                  onMouseDown={() => {
                    router.push(item.href);
                    setNavQuery("");
                    setSearchFocused(false);
                  }}
                  className="flex w-full items-center gap-2.5 px-3 py-2 text-left text-xs font-medium text-ink transition hover:bg-surface"
                >
                  <Icon className="h-3.5 w-3.5 text-accent" />
                  <span className="flex-1 truncate">{item.label}</span>
                  <span className="font-mono text-[10px] text-muted">
                    {item.href}
                  </span>
                </button>
              );
            })}
          </div>
        )}
      </div>

      <div className="flex shrink-0 items-center gap-2 sm:gap-3">
        <button
          type="button"
          onClick={toggleTheme}
          title={
            theme === "dark"
              ? "ប្តូរទៅផ្ទាំងភ្លឺ (Light Mode)"
              : "ប្តូរទៅផ្ទាំងងងឹត (Dark Mode)"
          }
          aria-label={
            theme === "dark" ? "Switch to light mode" : "Switch to dark mode"
          }
          className="rounded-xl border border-line p-2 text-muted transition-colors hover:bg-surface hover:text-ink"
        >
          {theme === "dark" ? (
            <Sun className="h-4 w-4 text-amber-400" />
          ) : (
            <Moon className="h-4 w-4" />
          )}
        </button>

        <Link
          href="/notifications"
          className="relative rounded-xl border border-line p-2 text-muted transition-colors hover:bg-surface hover:text-ink"
          aria-label="Notifications"
        >
          <Bell className="h-4 w-4" />
          <span className="absolute -right-1 -top-1 flex h-4 w-4 items-center justify-center rounded-full bg-accent text-[9px] font-bold text-white">
            3
          </span>
        </Link>

        <Link
          href="/profile"
          className="flex items-center gap-2.5 rounded-xl border border-line py-1 pl-1.5 pr-2.5 transition hover:border-accent/40 hover:bg-surface/60"
        >
          <div className="flex h-7 w-7 items-center justify-center rounded-lg bg-ink text-xs font-bold text-white select-none">
            {initials}
          </div>
          <div className="hidden text-left leading-tight sm:block">
            <p className="text-xs font-semibold text-ink">{fullName}</p>
            <p className="text-[10px] text-muted">{roleLabel}</p>
          </div>
        </Link>
      </div>
    </header>
  );
}
