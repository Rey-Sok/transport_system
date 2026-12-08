
"use client";

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from "react";

import {
  AlertCircle,
  AlertTriangle,
  CheckCircle2,
  Info,
  X,
} from "lucide-react";

import type { LucideIcon } from "lucide-react";
import { cn } from "@/lib/utils";

export type ToastVariant =
  | "success"
  | "error"
  | "info"
  | "warning";

export interface ToastItem {
  id: string;
  variant: ToastVariant;
  title?: string;
  message: string;
  duration: number;
}

interface ToastContextValue {
  toast: {
    success: (message: string, title?: string) => void;
    error: (message: string, title?: string) => void;
    info: (message: string, title?: string) => void;
    warning: (message: string, title?: string) => void;
  };
  dismiss: (id: string) => void;
}

const ToastContext =
  createContext<ToastContextValue | null>(null);

const MAX_VISIBLE = 4;

const VARIANT_CONFIG: Record<
  ToastVariant,
  {
    icon: LucideIcon;
    defaultTitle: string;
    iconClass: string;
    iconBg: string;
    accent: string;
    progress: string;
    duration: number;
  }
> = {
  success: {
    icon: CheckCircle2,
    defaultTitle: "ជោគជ័យ",
    iconClass: "text-emerald-600",
    iconBg: "bg-emerald-50",
    accent: "bg-emerald-500",
    progress: "bg-emerald-500",
    duration: 4000,
  },
  error: {
    icon: AlertCircle,
    defaultTitle: "មានបញ្ហា",
    iconClass: "text-red-600",
    iconBg: "bg-red-50",
    accent: "bg-red-500",
    progress: "bg-red-500",
    duration: 6000,
  },
  warning: {
    icon: AlertTriangle,
    defaultTitle: "ការព្រមាន",
    iconClass: "text-amber-600",
    iconBg: "bg-amber-50",
    accent: "bg-amber-500",
    progress: "bg-amber-500",
    duration: 5000,
  },
  info: {
    icon: Info,
    defaultTitle: "ព័ត៌មាន",
    iconClass: "text-blue-600",
    iconBg: "bg-blue-50",
    accent: "bg-blue-500",
    progress: "bg-blue-500",
    duration: 4000,
  },
};

function ToastCard({
  item,
  onDismiss,
}: {
  item: ToastItem;
  onDismiss: (id: string) => void;
}) {
  const config = VARIANT_CONFIG[item.variant];
  const Icon = config.icon;

  const [paused, setPaused] = useState(false);

  useEffect(() => {
    if (paused) return;

    const timer = setTimeout(
      () => onDismiss(item.id),
      item.duration
    );

    return () => clearTimeout(timer);
  }, [paused, item.id, item.duration, onDismiss]);

  return (
    <div
      role={item.variant === "error" ? "alert" : "status"}
      aria-live={item.variant === "error" ? "assertive" : "polite"}
      onMouseEnter={() => setPaused(true)}
      onMouseLeave={() => setPaused(false)}
      className={cn(
        "group relative w-full overflow-hidden",
        "rounded-2xl border border-slate-200/80",
        "bg-white shadow-xl shadow-slate-900/[0.06]",
        "pointer-events-auto",
        "transition-all duration-300",
        "hover:-translate-y-0.5 hover:shadow-2xl"
      )}
    >
      {/* Accent line */}
      <div
        className={cn(
          "absolute left-0 top-0 h-full w-1",
          config.accent
        )}
      />

      <div className="flex items-start gap-3.5 p-4 pl-5">

        {/* Icon */}
        <div
          className={cn(
            "flex h-11 w-11 shrink-0 items-center justify-center",
            "rounded-xl",
            config.iconBg
          )}
        >
          <Icon
            className={cn("h-5 w-5", config.iconClass)}
            strokeWidth={2.2}
          />
        </div>

        {/* Content */}
        <div className="min-w-0 flex-1 pt-0.5">
          <p className="text-sm font-semibold tracking-tight text-slate-900">
            {item.title || config.defaultTitle}
          </p>

          <p className="mt-1 text-[13px] leading-5 text-slate-500 break-words">
            {item.message}
          </p>
        </div>

        {/* Close button */}
        <button
          type="button"
          onClick={() => onDismiss(item.id)}
          aria-label="Close notification"
          className={cn(
            "flex h-7 w-7 shrink-0 items-center justify-center",
            "rounded-lg text-slate-400",
            "transition-colors",
            "hover:bg-slate-100 hover:text-slate-700",
            "focus-visible:outline-none focus-visible:ring-2",
            "focus-visible:ring-slate-400"
          )}
        >
          <X className="h-4 w-4" />
        </button>
      </div>

      {/* Timer progress indicator */}
      <div className="h-[3px] w-full bg-slate-100">
        <div
          className={cn(
            "h-full origin-left",
            config.progress,
            "animate-toast-progress"
          )}
          style={{
            animationDuration: `${item.duration}ms`,
            animationPlayState: paused ? "paused" : "running",
          }}
        />
      </div>
    </div>
  );
}

export function ToastProvider({
  children,
}: {
  children: React.ReactNode;
}) {
  const [items, setItems] = useState<ToastItem[]>([]);

  const dismiss = useCallback((id: string) => {
    setItems((prev) =>
      prev.filter((item) => item.id !== id)
    );
  }, []);

  const push = useCallback(
    (
      variant: ToastVariant,
      message: string,
      title?: string
    ) => {
      const id = crypto.randomUUID();

      const duration =
        VARIANT_CONFIG[variant].duration;

      setItems((prev) => [
        ...prev.slice(-(MAX_VISIBLE - 1)),
        { id, variant, title, message, duration },
      ]);
    },
    []
  );

  const value = useMemo<ToastContextValue>(
    () => ({
      toast: {
        success: (message, title) =>
          push("success", message, title),

        error: (message, title) =>
          push("error", message, title),

        info: (message, title) =>
          push("info", message, title),

        warning: (message, title) =>
          push("warning", message, title),
      },
      dismiss,
    }),
    [push, dismiss]
  );

  return (
    <ToastContext.Provider value={value}>
      {children}

      <div
        className={cn(
          "pointer-events-none fixed right-4 top-4 z-[100]",
          "flex w-[calc(100%-2rem)] max-w-[390px]",
          "flex-col gap-3",
          "sm:right-6 sm:top-6"
        )}
      >
        {items.map((item) => (
          <ToastCard
            key={item.id}
            item={item}
            onDismiss={dismiss}
          />
        ))}
      </div>
    </ToastContext.Provider>
  );
}

export function useToast() {
  const ctx = useContext(ToastContext);

  if (!ctx) {
    throw new Error(
      "useToast must be used within a ToastProvider"
    );
  }

  return ctx;
}
