"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import {
  Search,
  RefreshCw,
  CheckCircle,
  Clock,
  DollarSign,
  Ticket,
  ChevronLeft,
  ChevronRight,
  CheckSquare,
  XCircle,
  AlertCircle,
  Loader2,
  Eye,
  Plus,
  X,
  QrCode,
  ShieldCheck,
} from "lucide-react";
import { cn } from "@/lib/utils";
import PageHero from "@/components/ui/PageHero";
import { cancelBooking, checkInBooking, createBooking, getBookingById, getBookings } from "@/services/bookings";
import { getTrips, getTripSeats, holdTripSeats, releaseTripSeatHolds } from "@/services/trips";
import { getRouteStations } from "@/services/routes";
import { generatePaymentQR, getPaymentStatus, verifyPayment } from "@/services/payments";
import { getApiErrorMessage } from "@/services/api";
import { formatDateTime, getInitials } from "@/lib/format";
import { useToast } from "@/components/ui/ToastProvider";
import type {
  ApiBooking,
  ApiBookingDetails,
  ApiBookingStatus,
  ApiPaymentQRResult,
  ApiPaymentResult,
  ApiStation,
  ApiTrip,
  ApiTripSeat,
} from "@/types/api";

const PAGE_SIZE = 10;

const STATUS_LABEL: Record<ApiBookingStatus, string> = {
  confirmed: "បានបញ្ជាក់",
  pending: "កំពុងរង់ចាំ",
  cancelled: "បានបោះបង់",
  completed: "បានបញ្ចប់",
  expired: "ផុតកំណត់",
};

const STATUS_CLASS: Record<ApiBookingStatus, string> = {
  confirmed: "bg-emerald-50 text-emerald-700",
  pending: "bg-amber-50 text-amber-700",
  cancelled: "bg-red-50 text-red-600",
  completed: "bg-blue-50 text-blue-700",
  expired: "bg-slate-100 text-muted",
};

const TABS: Array<{ value: "all" | ApiBookingStatus; label: string }> = [
  { value: "all", label: "ទាំងអស់" },
  { value: "confirmed", label: "បានបញ្ជាក់" },
  { value: "pending", label: "កំពុងរង់ចាំ" },
  { value: "completed", label: "បានបញ្ចប់" },
  { value: "cancelled", label: "បានបោះបង់" },
];

export default function BookingsPage() {
  const { toast } = useToast();
  const [bookings, setBookings] = useState<ApiBooking[]>([]);
  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(1);
  const [page, setPage] = useState(1);
  const [activeTab, setActiveTab] = useState<"all" | ApiBookingStatus>("all");
  const [query, setQuery] = useState("");
  const [dateFilter, setDateFilter] = useState("");
  const [tripFilter, setTripFilter] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [actionBusy, setActionBusy] = useState<number | null>(null);

  // Detail modal
  const [detail, setDetail] = useState<ApiBookingDetails | null>(null);
  const [detailLoading, setDetailLoading] = useState(false);

  // Create Booking modal
  const [showCreate, setShowCreate] = useState(false);
  const [trips, setTrips] = useState<ApiTrip[]>([]);
  const [selectedTripId, setSelectedTripId] = useState("");
  const [tripSeats, setTripSeats] = useState<ApiTripSeat[]>([]);
  const [routeStations, setRouteStations] = useState<ApiStation[]>([]);
  const [boardingStopId, setBoardingStopId] = useState("");
  const [dropoffStopId, setDropoffStopId] = useState("");
  const [selectedSeatIds, setSelectedSeatIds] = useState<number[]>([]);
  const [holdMsg, setHoldMsg] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState("");

  // Payment / KHQR modal
  const [showPaymentModal, setShowPaymentModal] = useState(false);
  const [qrResult, setQrResult] = useState<ApiPaymentQRResult | null>(null);
  const [paymentResult, setPaymentResult] = useState<ApiPaymentResult | null>(null);
  const [tranIdInput, setTranIdInput] = useState("");
  const [paymentLoading, setPaymentLoading] = useState(false);
  const [paymentError, setPaymentError] = useState("");

  const loadBookings = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const res = await getBookings({
        page,
        per_page: PAGE_SIZE,
        status: activeTab === "all" ? undefined : activeTab,
        booking_code: query.trim() || undefined,
        date: dateFilter || undefined,
        trip_id: tripFilter ? Number(tripFilter) : undefined,
      });
      setBookings(res.data);
      setTotal(res.meta?.total ?? res.data.length);
      setTotalPages(Math.max(1, res.meta?.total_pages ?? 1));
    } catch (err) {
      setError(getApiErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, [page, activeTab, query, dateFilter, tripFilter]);

  useEffect(() => {
    loadBookings();
  }, [loadBookings]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return bookings;
    return bookings.filter(
      (b) =>
        b.booking_code.toLowerCase().includes(q) ||
        b.passenger_name.toLowerCase().includes(q) ||
        b.passenger_phone.includes(q)
    );
  }, [bookings, query]);

  async function handleCheckIn(b: ApiBooking) {
    setActionBusy(b.booking_id);
    setError("");
    try {
      await checkInBooking(b.booking_code);
      toast.success(`Check-in ការកក់ ${b.booking_code} ដោយជោគជ័យ`);
      await loadBookings();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    } finally {
      setActionBusy(null);
    }
  }

  async function handleCancel(b: ApiBooking) {
    const reason = window.prompt("សូមបញ្ចូលមូលហេតុនៃការបោះបង់:", "Admin cancelled");
    if (!reason) return;
    setActionBusy(b.booking_id);
    setError("");
    try {
      await cancelBooking(b.booking_id, reason);
      toast.success(`បានបោះបង់ការកក់ ${b.booking_code}`);
      await loadBookings();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setError(msg);
      toast.error(msg);
    } finally {
      setActionBusy(null);
    }
  }

  async function openDetail(id: number) {
    setDetailLoading(true);
    setDetail(null);
    try {
      setDetail(await getBookingById(id));
    } catch (err) {
      setError(getApiErrorMessage(err));
    } finally {
      setDetailLoading(false);
    }
  }

  async function loadTripContext(trip: ApiTrip) {
    const [seats, stations] = await Promise.all([
      getTripSeats(trip.trip_id),
      getRouteStations(trip.route_id).catch(() => [] as ApiStation[]),
    ]);
    setTripSeats(seats);
    setRouteStations(stations);
    setBoardingStopId("");
    setDropoffStopId("");
  }

  async function openCreateModal() {
    setShowCreate(true);
    setFormError("");
    setHoldMsg("");
    setSelectedSeatIds([]);
    try {
      const res = await getTrips({ page: 1, per_page: 50, status: "scheduled" });
      setTrips(res.data);
      if (res.data[0]) {
        setSelectedTripId(String(res.data[0].trip_id));
        await loadTripContext(res.data[0]);
      }
    } catch (err) {
      setFormError(getApiErrorMessage(err));
    }
  }

  async function handleTripChange(idStr: string) {
    setSelectedTripId(idStr);
    setSelectedSeatIds([]);
    setHoldMsg("");
    const trip = trips.find((t) => String(t.trip_id) === idStr);
    if (!trip) return;
    try {
      await loadTripContext(trip);
    } catch (err) {
      setFormError(getApiErrorMessage(err));
    }
  }

  function toggleSeat(seatId: number) {
    setSelectedSeatIds((prev) => (prev.includes(seatId) ? prev.filter((id) => id !== seatId) : [...prev, seatId]));
  }

  async function handleHoldSeats() {
    if (!selectedTripId || selectedSeatIds.length === 0) return;
    setFormError("");
    setHoldMsg("");
    try {
      const res = await holdTripSeats(Number(selectedTripId), selectedSeatIds);
      const msg = `បានរក្សាទុក ${res.seat_ids.length} កៅអីរហូតដល់ ${formatDateTime(res.expires_at).time}`;
      setHoldMsg(msg);
      toast.success(msg);
      setTripSeats(await getTripSeats(Number(selectedTripId)));
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setFormError(msg);
      toast.error(msg);
    }
  }

  async function handleReleaseSeats() {
    if (!selectedTripId) return;
    setFormError("");
    setHoldMsg("");
    try {
      await releaseTripSeatHolds(Number(selectedTripId));
      const msg = "បានដោះលែងកៅអីដែលបានរក្សាទុក";
      setHoldMsg(msg);
      toast.info(msg);
      setTripSeats(await getTripSeats(Number(selectedTripId)));
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setFormError(msg);
      toast.error(msg);
    }
  }

  async function handleCreateBooking(e: React.FormEvent) {
    e.preventDefault();
    if (!selectedTripId || selectedSeatIds.length === 0) {
      const msg = "សូមជ្រើសរើសជើងដំណើរ និងកៅអីយ៉ាងតិច ១";
      setFormError(msg);
      toast.warning(msg);
      return;
    }
    setSubmitting(true);
    setFormError("");
    try {
      await createBooking({
        trip_id: Number(selectedTripId),
        seat_ids: selectedSeatIds,
        boarding_stop_id: boardingStopId ? Number(boardingStopId) : undefined,
        dropoff_stop_id: dropoffStopId ? Number(dropoffStopId) : undefined,
      });
      setShowCreate(false);
      toast.success("បង្កើតការកក់សំបុត្រដោយជោគជ័យ");
      await loadBookings();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setFormError(msg);
      toast.error(msg);
    } finally {
      setSubmitting(false);
    }
  }

  async function handleGenerateQR(bookingId: number) {
    setShowPaymentModal(true);
    setQrResult(null);
    setPaymentResult(null);
    setPaymentError("");
    setPaymentLoading(true);
    try {
      const res = await generatePaymentQR(bookingId);
      setQrResult(res);
      setPaymentResult(res.payment);
      setTranIdInput(res.payment.transaction_ref);
      toast.success("បានបង្កើត ABA KHQR ដោយជោគជ័យ");
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setPaymentError(msg);
      toast.error(msg);
    } finally {
      setPaymentLoading(false);
    }
  }

  async function handleCheckPayment() {
    if (!tranIdInput.trim()) return;
    setPaymentError("");
    setPaymentLoading(true);
    try {
      const res = await getPaymentStatus(tranIdInput.trim());
      setPaymentResult(res);
      toast.info(`ស្ថានភាពប្រតិបត្តិការ: ${res.payment_status}`);
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setPaymentError(msg);
      toast.error(msg);
    } finally {
      setPaymentLoading(false);
    }
  }

  async function handleVerifyPayment() {
    if (!tranIdInput.trim()) return;
    setPaymentError("");
    setPaymentLoading(true);
    try {
      const res = await verifyPayment(tranIdInput.trim());
      setPaymentResult(res);
      toast.success(`ផ្ទៀងផ្ទាត់ការទូទាត់: ${res.payment_status}`);
      await loadBookings();
    } catch (err) {
      const msg = getApiErrorMessage(err);
      setPaymentError(msg);
      toast.error(msg);
    } finally {
      setPaymentLoading(false);
    }
  }

  const statCards = useMemo(() => {
    const confirmed = bookings.filter((b) => b.booking_status === "confirmed").length;
    const pending = bookings.filter((b) => b.booking_status === "pending").length;
    const revenue = bookings
      .filter((b) => b.booking_status !== "cancelled" && b.booking_status !== "expired")
      .reduce((s, b) => s + (b.total_amount || 0), 0);
    return [
      { label: "ការកក់សរុប", value: total.toLocaleString(), note: "ទិន្នន័យសរុប", positive: true, icon: Ticket, cls: "bg-slate-100 text-ink" },
      { label: "បានបញ្ជាក់ (ទំព័រនេះ)", value: confirmed.toLocaleString(), note: "សំបុត្របានបញ្ជាក់", positive: true, icon: CheckCircle, cls: "bg-emerald-50 text-emerald-600" },
      { label: "កំពុងរង់ចាំ (ទំព័រនេះ)", value: pending.toLocaleString(), note: "រង់ចាំការទូទាត់", positive: false, icon: Clock, cls: "bg-amber-50 text-amber-600" },
      { label: "ចំណូល (ទំព័រនេះ)", value: `$${revenue.toLocaleString()}`, note: "តម្លៃសរុប", positive: true, icon: DollarSign, cls: "bg-emerald-50 text-emerald-600" },
    ];
  }, [bookings, total]);

  const confirmedHero = bookings.filter((b) => b.booking_status === "confirmed").length;
  const revenueHero = bookings
    .filter((b) => b.booking_status !== "cancelled" && b.booking_status !== "expired")
    .reduce((s, b) => s + (b.total_amount || 0), 0);

  return (
    <div className="mx-auto max-w-[1600px] space-y-6 pb-8">
      <PageHero
        badge="BOOKINGS & ABA KHQR"
        badgeIcon={Ticket}
        title="ការគ្រប់គ្រងការកក់សំបុត្រ"
        description="តាមដានការកក់សំបុត្រ Check-in អ្នកដំណើរ និងផ្ទៀងផ្ទាត់ការទូទាត់ ABA KHQR តាមពេលវេលាពិតប្រាកដ។"
        actions={
          <>
            <button
              type="button"
              onClick={openCreateModal}
              className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
            >
              <Plus className="h-4 w-4" /> បន្ថែមការកក់
            </button>
            <button
              type="button"
              onClick={() => {
                setQrResult(null);
                setPaymentResult(null);
                setPaymentError("");
                setTranIdInput("");
                setShowPaymentModal(true);
              }}
              className="inline-flex items-center gap-2 rounded-xl border border-white/20 bg-white/10 px-4 py-3 text-sm font-semibold text-white transition hover:bg-white/20"
            >
              <QrCode className="h-4 w-4" /> ផ្ទៀងផ្ទាត់ KHQR
            </button>
            <button
              type="button"
              onClick={loadBookings}
              disabled={loading}
              className="inline-flex items-center gap-2 rounded-xl border border-white/20 bg-white/10 px-4 py-3 text-sm font-semibold text-white transition hover:bg-white/20 disabled:opacity-50"
            >
              <RefreshCw className={`h-4 w-4 ${loading ? "animate-spin" : ""}`} /> ផ្ទុកឡើងវិញ
            </button>
          </>
        }
        metrics={[
          { label: "ការកក់សរុប", value: total.toLocaleString(), sublabel: "ក្នុងប្រព័ន្ធ", icon: Ticket, tone: "blue" },
          { label: "ចំណូល (ទំព័រនេះ)", value: `$${revenueHero.toLocaleString()}`, sublabel: `${confirmedHero} បានបញ្ជាក់`, icon: DollarSign, tone: "emerald" },
        ]}
      />

      {error && (
        <div className="flex items-center justify-between gap-3 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <div className="flex items-center gap-2">
            <AlertCircle className="h-4 w-4 shrink-0" />
            <span>{error}</span>
          </div>
          <button type="button" onClick={loadBookings} className="rounded-md bg-white px-3 py-1 text-xs font-semibold border border-red-200">
            ព្យាយាមម្តងទៀត
          </button>
        </div>
      )}

      {/* Stat cards */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {statCards.map((c) => (
          <div key={c.label} className="rounded-xl border border-line bg-white p-4 shadow-sm">
            <div className="flex items-start justify-between gap-2">
              <p className="text-xs text-muted">{c.label}</p>
              <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${c.cls}`}>
                <c.icon className="h-4 w-4" />
              </span>
            </div>
            <p className="mt-3 text-2xl font-bold">{c.value}</p>
            <p className={`mt-1 text-xs font-medium ${c.positive ? "text-emerald-600" : "text-muted"}`}>{c.note}</p>
          </div>
        ))}
      </div>

      {/* Table card */}
      <section className="rounded-xl border border-line bg-white shadow-sm">
        <div className="flex flex-wrap items-center gap-3 border-b border-line p-4">
          <div className="relative min-w-52 flex-1 max-w-xs">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted" />
            <input
              type="search"
              value={query}
              onChange={(e) => {
                setQuery(e.target.value);
                setPage(1);
              }}
              placeholder="ស្វែងរកលេខកូដកក់ ឬឈ្មោះ..."
              className="w-full rounded-lg border border-line py-2 pl-9 pr-3 text-sm focus:outline-2 focus:outline-accent"
            />
          </div>
          <input
            type="date"
            value={dateFilter}
            onChange={(e) => {
              setDateFilter(e.target.value);
              setPage(1);
            }}
            aria-label="Filter by departure date"
            className="rounded-lg border border-line px-3 py-2 text-sm"
          />
          <input
            type="number"
            min={1}
            value={tripFilter}
            onChange={(e) => {
              setTripFilter(e.target.value);
              setPage(1);
            }}
            placeholder="Trip ID"
            className="w-24 rounded-lg border border-line px-3 py-2 text-sm"
          />
          <div className="flex flex-wrap gap-1">
            {TABS.map((t) => (
              <button
                key={t.value}
                type="button"
                onClick={() => {
                  setActiveTab(t.value);
                  setPage(1);
                }}
                className={cn(
                  "rounded-lg px-3 py-2 text-sm transition-colors",
                  activeTab === t.value ? "bg-ink font-semibold text-white" : "bg-surface text-muted hover:bg-line"
                )}
              >
                {t.label}
              </button>
            ))}
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[820px] text-left text-sm">
            <thead className="border-b border-line bg-surface text-xs text-muted">
              <tr>
                <th className="px-4 py-3 font-semibold">លេខកូដកក់</th>
                <th className="px-4 py-3 font-semibold">អ្នកដំណើរ</th>
                <th className="px-4 py-3 font-semibold">លេខជើង</th>
                <th className="px-4 py-3 font-semibold">កាលបរិច្ឆេទ</th>
                <th className="px-4 py-3 font-semibold">ថ្លៃ</th>
                <th className="px-4 py-3 font-semibold">ស្ថានភាព</th>
                <th className="px-4 py-3 font-semibold">សកម្មភាព</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan={7} className="px-4 py-12 text-center text-muted">
                    <span className="inline-flex items-center gap-2">
                      <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងទាញយកទិន្នន័យ...
                    </span>
                  </td>
                </tr>
              ) : filtered.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-4 py-10 text-center text-muted">
                    រកមិនឃើញការកក់ណាមួយទេ
                  </td>
                </tr>
              ) : (
                filtered.map((b) => {
                  const { date, time } = formatDateTime(b.booking_date);
                  const busy = actionBusy === b.booking_id;
                  return (
                    <tr key={b.booking_id} className="border-b border-line last:border-0 hover:bg-surface/50 transition-colors">
                      <td className="px-4 py-3 font-mono text-xs font-semibold">{b.booking_code}</td>
                      <td className="px-4 py-3">
                        <div className="flex items-center gap-2">
                          <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-ink text-xs font-bold text-white">
                            {getInitials(b.passenger_name)}
                          </span>
                          <div>
                            <p className="font-semibold text-sm">{b.passenger_name}</p>
                            <p className="text-xs text-muted">{b.passenger_phone}</p>
                          </div>
                        </div>
                      </td>
                      <td className="px-4 py-3 font-medium">Trip #{b.trip_id}</td>
                      <td className="px-4 py-3">
                        <p className="text-sm">{date}</p>
                        <p className="text-xs text-muted">{time}</p>
                      </td>
                      <td className="px-4 py-3 font-bold text-accent">${b.total_amount}</td>
                      <td className="px-4 py-3">
                        <span className={cn("inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold", STATUS_CLASS[b.booking_status] || "bg-slate-100 text-muted")}>
                          <span className="h-1.5 w-1.5 rounded-full bg-current" />
                          {STATUS_LABEL[b.booking_status] || b.booking_status}
                        </span>
                      </td>
                      <td className="px-4 py-3">
                        <div className="flex items-center gap-1">
                          <button
                            type="button"
                            onClick={() => openDetail(b.booking_id)}
                            title="មើលលម្អិត"
                            className="rounded-md p-1.5 text-muted hover:bg-surface hover:text-ink"
                          >
                            <Eye className="h-4 w-4" />
                          </button>
                          {b.booking_status === "pending" && (
                            <button
                              type="button"
                              onClick={() => handleGenerateQR(b.booking_id)}
                              title="ABA KHQR"
                              className="inline-flex items-center gap-1 rounded-md border border-blue-200 bg-blue-50 px-2 py-1 text-xs font-medium text-blue-700 hover:bg-blue-100"
                            >
                              <QrCode className="h-3.5 w-3.5" /> QR
                            </button>
                          )}
                          {b.booking_status === "confirmed" && (
                            <button
                              type="button"
                              disabled={busy}
                              onClick={() => handleCheckIn(b)}
                              className="inline-flex items-center gap-1 rounded-md border border-emerald-200 bg-emerald-50 px-2.5 py-1 text-xs font-medium text-emerald-700 hover:bg-emerald-100 disabled:opacity-50"
                            >
                              <CheckSquare className="h-3.5 w-3.5" /> Check-in
                            </button>
                          )}
                          {(b.booking_status === "pending" || b.booking_status === "confirmed") && (
                            <button
                              type="button"
                              disabled={busy}
                              onClick={() => handleCancel(b)}
                              className="inline-flex items-center gap-1 rounded-md border border-red-200 bg-red-50 px-2.5 py-1 text-xs font-medium text-red-600 hover:bg-red-100 disabled:opacity-50"
                            >
                              <XCircle className="h-3.5 w-3.5" /> បោះបង់
                            </button>
                          )}
                        </div>
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        <div className="flex flex-wrap items-center justify-between gap-3 p-4 text-xs text-muted">
          <p>
            ទំព័រ {page} នៃ {totalPages} · សរុប {total} លទ្ធផល
          </p>
          <nav className="flex items-center gap-1">
            <button
              type="button"
              onClick={() => setPage((p) => Math.max(1, p - 1))}
              disabled={page <= 1}
              className="rounded-md border border-line p-1.5 disabled:opacity-40"
            >
              <ChevronLeft className="h-4 w-4" />
            </button>
            <button
              type="button"
              onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
              disabled={page >= totalPages}
              className="rounded-md border border-line p-1.5 disabled:opacity-40"
            >
              <ChevronRight className="h-4 w-4" />
            </button>
          </nav>
        </div>
      </section>

      {/* Booking Detail Modal */}
      {(detail || detailLoading) && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">ព័ត៌មានលម្អិតការកក់</h2>
              <button type="button" onClick={() => setDetail(null)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>
            {detailLoading ? (
              <div className="flex items-center justify-center py-10 text-xs text-muted gap-2">
                <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងទាញយក...
              </div>
            ) : detail && (
              <div className="space-y-4 text-sm">
                <div className="rounded-lg bg-surface p-3 space-y-1.5 text-xs">
                  <div className="flex justify-between"><span className="text-muted">លេខកូដ:</span><span className="font-mono font-bold">{detail.booking.booking_code}</span></div>
                  <div className="flex justify-between"><span className="text-muted">អ្នកដំណើរ:</span><span className="font-semibold">{detail.booking.passenger_name}</span></div>
                  <div className="flex justify-between"><span className="text-muted">ទូរស័ព្ទ:</span><span>{detail.booking.passenger_phone}</span></div>
                  <div className="flex justify-between"><span className="text-muted">សរុបទឹកប្រាក់:</span><span className="font-bold text-accent">${detail.booking.total_amount}</span></div>
                </div>
                <div>
                  <p className="mb-2 text-xs font-bold text-muted">កៅអីដែលបានកក់ ({detail.seats.length})</p>
                  <div className="space-y-1.5">
                    {detail.seats.map((s) => (
                      <div key={s.trip_seat_id} className="flex items-center justify-between rounded-lg border border-line px-3 py-2 text-xs">
                        <span className="font-semibold">កៅអី {s.seat_number}</span>
                        <span>${s.price} {s.checked_in_at ? "✅ Checked-in" : ""}</span>
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* Create Booking Modal */}
      {showCreate && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">បន្ថែមការកក់ថ្មី</h2>
              <button type="button" onClick={() => setShowCreate(false)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>
            {formError && (
              <div className="mb-3 flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-xs text-red-700">
                <AlertCircle className="h-4 w-4 shrink-0" />
                <span>{formError}</span>
              </div>
            )}
            {holdMsg && (
              <div className="mb-3 rounded-lg border border-emerald-200 bg-emerald-50 p-3 text-xs text-emerald-700">
                {holdMsg}
              </div>
            )}
            <form onSubmit={handleCreateBooking} className="space-y-4">
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">ជ្រើសរើសជើងដំណើរ</label>
                <select value={selectedTripId} onChange={(e) => handleTripChange(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                  {trips.map((t) => (
                    <option key={t.trip_id} value={t.trip_id}>
                      #TRP-{t.trip_id} · Route #{t.route_id} ({formatDateTime(t.departure_datetime).date}) · ${t.final_price}
                    </option>
                  ))}
                </select>
              </div>
              {routeStations.length > 0 && (
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="mb-1 block text-xs font-semibold text-muted">ស្ថានីយ៍ឡើងឡាន</label>
                    <select value={boardingStopId} onChange={(e) => setBoardingStopId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                      <option value="">លំនាំដើម</option>
                      {routeStations.map((st) => (
                        <option key={st.station_id} value={st.station_id}>
                          {st.stop_name}
                        </option>
                      ))}
                    </select>
                  </div>
                  <div>
                    <label className="mb-1 block text-xs font-semibold text-muted">ស្ថានីយ៍ចុះឡាន</label>
                    <select value={dropoffStopId} onChange={(e) => setDropoffStopId(e.target.value)} className="w-full rounded-lg border border-line px-3 py-2 text-sm">
                      <option value="">លំនាំដើម</option>
                      {routeStations.map((st) => (
                        <option key={st.station_id} value={st.station_id}>
                          {st.stop_name}
                        </option>
                      ))}
                    </select>
                  </div>
                </div>
              )}
              <div>
                <div className="mb-2 flex items-center justify-between">
                  <label className="text-xs font-semibold text-muted">ជ្រើសរើសកៅអីទំនេរ ({selectedSeatIds.length} បានជ្រើស)</label>
                  <div className="flex gap-2">
                    <button type="button" onClick={handleHoldSeats} disabled={selectedSeatIds.length === 0} className="text-xs font-semibold text-amber-600 hover:underline disabled:opacity-40">
                      រក្សាទុក (Hold)
                    </button>
                    <button type="button" onClick={handleReleaseSeats} className="text-xs font-semibold text-muted hover:underline">
                      ដោះលែង
                    </button>
                  </div>
                </div>
                <div className="grid grid-cols-4 gap-2 max-h-48 overflow-y-auto p-1">
                  {tripSeats.map((s) => {
                    const available = s.status === "available";
                    const picked = selectedSeatIds.includes(s.seat_id);
                    return (
                      <button
                        key={s.trip_seat_id}
                        type="button"
                        disabled={!available}
                        onClick={() => toggleSeat(s.seat_id)}
                        className={cn(
                          "rounded-lg border px-2 py-2 text-xs font-semibold transition-colors",
                          picked
                            ? "border-accent bg-accent text-white"
                            : available
                              ? "border-emerald-300 bg-emerald-50 text-emerald-800 hover:bg-emerald-100"
                              : "border-line bg-slate-100 text-muted opacity-50 cursor-not-allowed"
                        )}
                      >
                        {s.seat_number}
                      </button>
                    );
                  })}
                </div>
              </div>
              <div className="flex justify-end gap-2 pt-2">
                <button type="button" onClick={() => setShowCreate(false)} className="rounded-lg border border-line px-4 py-2 text-sm font-medium">បោះបង់</button>
                <button type="submit" disabled={submitting} className="inline-flex items-center gap-2 rounded-lg bg-accent px-4 py-2 text-sm font-semibold text-white disabled:opacity-60">
                  {submitting && <Loader2 className="h-4 w-4 animate-spin" />}
                  បង្កើតការកក់
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* ABA KHQR & Payment Status/Verify Modal */}
      {showPaymentModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
          <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
            <div className="mb-4 flex items-center justify-between">
              <h2 className="text-lg font-bold text-ink">ការទូទាត់ ABA KHQR</h2>
              <button type="button" onClick={() => setShowPaymentModal(false)} className="rounded-md p-1 hover:bg-surface">
                <X className="h-5 w-5" />
              </button>
            </div>

            {paymentError && (
              <div className="mb-3 flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-xs text-red-700">
                <AlertCircle className="h-4 w-4 shrink-0" />
                <span>{paymentError}</span>
              </div>
            )}

            {paymentLoading && !qrResult && !paymentResult && (
              <div className="flex items-center justify-center py-8 text-xs text-muted gap-2">
                <Loader2 className="h-4 w-4 animate-spin text-accent" /> កំពុងដំណើរការ...
              </div>
            )}

            {qrResult?.qr_image && (
              <div className="mb-4 flex flex-col items-center rounded-xl border border-line bg-surface p-4">
                <img src={qrResult.qr_image} alt="ABA KHQR" className="h-48 w-48 rounded-lg bg-white p-2" />
                {qrResult.abapay_deeplink && (
                  <a href={qrResult.abapay_deeplink} target="_blank" rel="noreferrer" className="mt-2 text-xs font-semibold text-accent hover:underline">
                    បើកក្នុង ABA Mobile
                  </a>
                )}
              </div>
            )}

            <div className="space-y-3">
              <div>
                <label className="mb-1 block text-xs font-semibold text-muted">លេខប្រតិបត្តិការ (Transaction ID)</label>
                <div className="flex gap-2">
                  <input
                    value={tranIdInput}
                    onChange={(e) => setTranIdInput(e.target.value)}
                    placeholder="5E6D56A5F251286D03C1"
                    className="flex-1 rounded-lg border border-line px-3 py-2 font-mono text-xs"
                  />
                  <button
                    type="button"
                    disabled={paymentLoading || !tranIdInput.trim()}
                    onClick={handleCheckPayment}
                    className="rounded-lg border border-line px-3 py-2 text-xs font-semibold hover:bg-surface disabled:opacity-50"
                  >
                    ពិនិត្យ
                  </button>
                </div>
              </div>

              {paymentResult && (
                <div className="rounded-xl border border-line bg-surface p-3 text-xs space-y-1">
                  <div className="flex justify-between"><span className="text-muted">Transaction Ref:</span><span className="font-mono font-semibold">{paymentResult.transaction_ref}</span></div>
                  <div className="flex justify-between"><span className="text-muted">ចំនួនទឹកប្រាក់:</span><span className="font-bold">{paymentResult.amount} {paymentResult.currency}</span></div>
                  <div className="flex justify-between"><span className="text-muted">ស្ថានភាព:</span><span className="font-bold text-accent">{paymentResult.payment_status}</span></div>
                </div>
              )}

              <div className="flex justify-end gap-2 pt-2">
                <button type="button" onClick={() => setShowPaymentModal(false)} className="rounded-lg border border-line px-4 py-2 text-xs font-medium">បិទ</button>
                <button
                  type="button"
                  disabled={paymentLoading || !tranIdInput.trim()}
                  onClick={handleVerifyPayment}
                  className="inline-flex items-center gap-1.5 rounded-lg bg-emerald-600 px-4 py-2 text-xs font-semibold text-white hover:bg-emerald-700 disabled:opacity-50"
                >
                  <ShieldCheck className="h-4 w-4" /> ផ្ទៀងផ្ទាត់ជាមួយ ABA
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
