"use client";

import { useState } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { X, LogOut, UserCircle } from "lucide-react";
import { NAV_GROUPS } from "@/constants/navigation";
import { cn } from "@/lib/utils";
import { logout } from "@/services/auth";
import { useToast } from "@/components/ui/ToastProvider";
import ConfirmModal from "@/components/ui/ConfirmModal";

interface SidebarProps {
  open: boolean;
  onClose: () => void;
}

export default function Sidebar({ open, onClose }: SidebarProps) {
  const pathname = usePathname();
  const router = useRouter();
  const { toast } = useToast();
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [loggingOut, setLoggingOut] = useState(false);

  async function handleConfirmLogout() {
    setLoggingOut(true);
    try {
      await logout();
      toast.info("បានចាកចេញពីប្រព័ន្ធ");
      setConfirmOpen(false);
      onClose();
      router.replace("/login");
    } finally {
      setLoggingOut(false);
    }
  }

  return (
    <>
      {/* Dark overlay behind the sidebar on mobile */}
      <div
        onClick={onClose}
        className={cn(
          "fixed inset-0 z-30 bg-black/40 lg:hidden",
          open ? "block" : "hidden"
        )}
        aria-hidden="true"
      />

      <aside
        className={cn(
          "fixed inset-y-0 left-0 z-40 flex w-64 flex-col bg-ink text-white transition-transform lg:translate-x-0",
          open ? "translate-x-0" : "-translate-x-full"
        )}
      >
        {/* Logo */}
        <div className="flex h-16 items-center justify-between px-5 border-b border-white/10">
          <div className="flex items-center gap-3">
            <img
              src="/logo.jpg"
              alt="CamRide logo"
              className="h-9 w-9 shrink-0 rounded-lg object-cover ring-1 ring-white/15"
            />
            <div className="leading-tight">
              <p className="font-bold text-base">CamRide</p>
              <p className="text-xs text-white/50">គ្រប់គ្រងការធ្វើដំណើរ</p>
            </div>
          </div>
          <button onClick={onClose} className="lg:hidden rounded-md p-1 hover:bg-ink-soft" aria-label="Close menu">
            <X className="h-5 w-5" />
          </button>
        </div>

        {/* Nav groups */}
        <nav className="flex-1 overflow-y-auto px-3 py-4 space-y-5">
          {NAV_GROUPS.map((group) => (
            <div key={group.groupLabel}>
              <p className="mb-2 px-3 text-[10px] font-semibold uppercase tracking-widest text-white/40">
                {group.groupLabel}
              </p>
              <div className="space-y-0.5">
                {group.items.map(({ label, href, icon: Icon }) => {
                  const active = pathname === href || pathname.startsWith(`${href}/`);
                  return (
                    <Link
                      key={href}
                      href={href}
                      onClick={onClose}
                      className={cn(
                        "flex items-center gap-3 rounded-lg px-3 py-2.5 text-sm transition-colors",
                        active
                          ? "bg-accent font-semibold text-white"
                          : "text-white/70 hover:bg-ink-soft hover:text-white"
                      )}
                    >
                      <Icon className="h-4 w-4 shrink-0" />
                      {label}
                    </Link>
                  );
                })}
              </div>
            </div>
          ))}
        </nav>

        {/* Bottom: Profile + Logout */}
        <div className="border-t border-white/10 px-3 py-3 space-y-0.5">
          <Link
            href="/profile"
            onClick={onClose}
            className="flex items-center gap-3 rounded-lg px-3 py-2.5 text-sm text-white/70 hover:bg-ink-soft hover:text-white transition-colors"
          >
            <UserCircle className="h-4 w-4 shrink-0" />
            ព័ត៌មានផ្ទាល់ខ្លួន
          </Link>
          <button
            type="button"
            onClick={() => setConfirmOpen(true)}
            className="flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-sm text-accent hover:bg-accent/10 transition-colors"
          >
            <LogOut className="h-4 w-4 shrink-0" />
            ចាកចេញ
          </button>
        </div>
      </aside>

      <ConfirmModal
        open={confirmOpen}
        icon={LogOut}
        variant="danger"
        title="បញ្ជាក់ការចាកចេញ"
        description="តើអ្នកប្រាកដថាចង់ចាកចេញពីប្រព័ន្ធមែនទេ? អ្នកនឹងត្រូវចូលប្រព័ន្ធម្តងទៀតដើម្បីបន្តការងារ។"
        confirmLabel="ចាកចេញ"
        cancelLabel="បោះបង់"
        loading={loggingOut}
        onConfirm={handleConfirmLogout}
        onCancel={() => setConfirmOpen(false)}
      />
    </>
  );
}
