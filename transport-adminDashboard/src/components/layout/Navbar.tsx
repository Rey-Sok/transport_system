"use client";

import { Menu, Bell } from "lucide-react";

interface NavbarProps {
  onMenuClick: () => void;
}

export default function Navbar({ onMenuClick }: NavbarProps) {
  return (
    <header className="sticky top-0 z-20 flex h-16 items-center justify-between gap-3 border-b border-line bg-white px-4 sm:px-6">
      <button
        onClick={onMenuClick}
        className="rounded-md p-2 text-muted hover:bg-surface lg:hidden"
        aria-label="Open menu"
      >
        <Menu className="h-5 w-5" />
      </button>
      <div className="flex-1" />
      <div className="flex items-center gap-4">
        {/* Notification bell */}
        <button type="button" className="relative rounded-md p-2 text-muted hover:bg-surface transition-colors" aria-label="Notifications">
          <Bell className="h-5 w-5" />
          <span className="absolute right-1 top-1 flex h-4 w-4 items-center justify-center rounded-full bg-accent text-[9px] font-bold text-white">
            3
          </span>
        </button>
        {/* User info */}
        <div className="flex items-center gap-3">
          <div className="text-right leading-tight">
            <p className="text-sm font-semibold text-ink">Admin CamRide</p>
            <p className="text-xs text-muted">Super Admin</p>
          </div>
          <div className="flex h-9 w-9 items-center justify-center rounded-full bg-ink text-white text-sm font-bold select-none">
            AD
          </div>
        </div>
      </div>
    </header>
  );
}
