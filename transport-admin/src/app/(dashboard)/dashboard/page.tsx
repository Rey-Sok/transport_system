"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import Link from "next/link";

import {
  Banknote,
  Bus,
  CalendarDays,
  Ticket,
  Users,
  Armchair,
  RefreshCw,
  ArrowUpRight,
  ArrowRight,
  TrendingUp,
  Activity,
  Route,
  ShieldCheck,
  Loader2,
  AlertCircle,
  Clock3,
} from "lucide-react";

import TopRoutes from "@/components/dashboard/TopRoutes";
import TripsTable from "@/components/dashboard/TripsTable";
import WeeklyChart from "@/components/dashboard/WeeklyChart";

import { getApiErrorMessage } from "@/services/api";
import { getBookings } from "@/services/bookings";
import { getLocations } from "@/services/locations";
import { getPassengers } from "@/services/passengers";
import { getRoutes } from "@/services/routes";
import { getTrips } from "@/services/trips";
import { getVehicles, getVehicleTypes } from "@/services/vehicles";

import {
  buildLocationMap,
  formatDateTime,
  formatRouteLabel,
} from "@/lib/format";

import type {
  ApiBooking,
  ApiLocation,
  ApiRoute,
  ApiTrip,
  ApiVehicle,
  ApiVehicleType,
} from "@/types/api";

import type {
  DashboardStat,
  TopRoute,
  TripRow,
  WeeklyPoint,
} from "@/types/dashboard";

const STAT_CONFIG: Record<
  string,
  {
    icon: typeof Users;
    color: string;
    background: string;
    href: string;
  }
> = {
  passengers: {
    icon: Users,
    color: "text-blue-600 dark:text-blue-400",
    background: "bg-blue-50 dark:bg-blue-500/15",
    href: "/passengers",
  },
  bookings: {
    icon: Ticket,
    color: "text-violet-600 dark:text-violet-400",
    background: "bg-violet-50 dark:bg-violet-500/15",
    href: "/bookings",
  },
  trips: {
    icon: CalendarDays,
    color: "text-emerald-600 dark:text-emerald-400",
    background: "bg-emerald-50 dark:bg-emerald-500/15",
    href: "/trips",
  },
  buses: {
    icon: Bus,
    color: "text-orange-600 dark:text-orange-400",
    background: "bg-orange-50 dark:bg-orange-500/15",
    href: "/buses",
  },
  occupancy: {
    icon: Armchair,
    color: "text-cyan-600 dark:text-cyan-400",
    background: "bg-cyan-50 dark:bg-cyan-500/15",
    href: "/buses",
  },
  revenue: {
    icon: Banknote,
    color: "text-green-600 dark:text-green-400",
    background: "bg-green-50 dark:bg-green-500/15",
    href: "/reports",
  },
};

const KHMER_DAYS = [
  "អាទិត្យ",
  "ច័ន្ទ",
  "អង្គារ",
  "ពុធ",
  "ព្រហស្បតិ៍",
  "សុក្រ",
  "សៅរ៍",
];

function StatCard({ stat }: { stat: DashboardStat }) {
  const config = STAT_CONFIG[stat.id];
  const Icon = config.icon;

  return (
    <Link
      href={config.href}
      className="group relative overflow-hidden rounded-2xl border border-line bg-white p-5 shadow-sm transition-all duration-200 hover:-translate-y-1 hover:border-accent/40 hover:shadow-lg dark:hover:shadow-black/30"
    >
      <div className="flex items-start justify-between">
        <div
          className={`flex h-11 w-11 items-center justify-center rounded-xl transition-colors duration-200 ${config.background}`}
        >
          <Icon className={`h-5 w-5 ${config.color}`} />
        </div>

        <ArrowUpRight className="h-4 w-4 text-muted/60 transition-all group-hover:-translate-y-1 group-hover:translate-x-1 group-hover:text-accent" />
      </div>

      <div className="mt-5">
        <p className="text-sm font-medium text-muted">{stat.label}</p>

        <h3 className="mt-2 text-2xl font-bold tracking-tight text-ink">
          {stat.value}
        </h3>

        <p className="mt-2 text-xs text-muted">{stat.note}</p>
      </div>
    </Link>
  );
}

function Panel({
  title,
  description,
  icon: Icon,
  children,
  action,
}: {
  title: string;
  description: string;
  icon: typeof Activity;
  children: React.ReactNode;
  action?: React.ReactNode;
}) {
  return (
    <section className="min-w-0 overflow-hidden rounded-2xl border border-line bg-white shadow-sm transition-colors duration-200">
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-line px-5 py-5 sm:px-6">
        <div className="flex items-center gap-3">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-surface text-muted transition-colors duration-200">
            <Icon className="h-5 w-5" />
          </div>

          <div>
            <h3 className="text-sm font-bold text-ink">{title}</h3>
            <p className="mt-1 text-xs text-muted">{description}</p>
          </div>
        </div>

        {action}
      </div>

      <div className="p-5 sm:p-6">{children}</div>
    </section>
  );
}

export default function DashboardPage() {
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  const [trips, setTrips] = useState<ApiTrip[]>([]);
  const [routes, setRoutes] = useState<ApiRoute[]>([]);
  const [locations, setLocations] = useState<ApiLocation[]>([]);
  const [vehicles, setVehicles] = useState<ApiVehicle[]>([]);
  const [vehicleTypes, setVehicleTypes] = useState<ApiVehicleType[]>([]);
  const [bookings, setBookings] = useState<ApiBooking[]>([]);

  const [totals, setTotals] = useState({
    passengers: 0,
    bookings: 0,
    trips: 0,
    vehicles: 0,
  });

  const loadData = useCallback(async () => {
    setLoading(true);
    setError("");

    const [
      tripsRes,
      routesRes,
      locsRes,
      vehiclesRes,
      vTypesRes,
      bookingsRes,
      passengersRes,
    ] = await Promise.allSettled([
      getTrips({ page: 1, per_page: 50 }),
      getRoutes({ page: 1, per_page: 50 }),
      getLocations(),
      getVehicles({ page: 1, per_page: 100 }),
      getVehicleTypes(),
      getBookings({ page: 1, per_page: 100 }),
      getPassengers({ page: 1, per_page: 1 }),
    ]);

    const errors: string[] = [];

    if (tripsRes.status === "fulfilled") {
      setTrips(tripsRes.value.data);
    } else {
      errors.push(`Trips: ${getApiErrorMessage(tripsRes.reason)}`);
    }

    if (routesRes.status === "fulfilled") {
      setRoutes(routesRes.value.data);
    } else {
      errors.push(`Routes: ${getApiErrorMessage(routesRes.reason)}`);
    }

    if (locsRes.status === "fulfilled") {
      setLocations(locsRes.value);
    } else {
      errors.push(`Locations: ${getApiErrorMessage(locsRes.reason)}`);
    }

    if (vehiclesRes.status === "fulfilled") {
      setVehicles(vehiclesRes.value.data);
    } else {
      errors.push(`Vehicles: ${getApiErrorMessage(vehiclesRes.reason)}`);
    }

    if (vTypesRes.status === "fulfilled") {
      setVehicleTypes(vTypesRes.value);
    }

    if (bookingsRes.status === "fulfilled") {
      setBookings(bookingsRes.value.data);
    } else {
      errors.push(`Bookings: ${getApiErrorMessage(bookingsRes.reason)}`);
    }

    if (passengersRes.status === "rejected") {
      errors.push(`Passengers: ${getApiErrorMessage(passengersRes.reason)}`);
    }

    setTotals({
      passengers:
        passengersRes.status === "fulfilled"
          ? passengersRes.value.meta?.total ?? passengersRes.value.data.length
          : 0,

      bookings:
        bookingsRes.status === "fulfilled"
          ? bookingsRes.value.meta?.total ?? bookingsRes.value.data.length
          : 0,

      trips:
        tripsRes.status === "fulfilled"
          ? tripsRes.value.meta?.total ?? tripsRes.value.data.length
          : 0,

      vehicles:
        vehiclesRes.status === "fulfilled"
          ? vehiclesRes.value.meta?.total ?? vehiclesRes.value.data.length
          : 0,
    });

    setError(errors.join(" · "));
    setLoading(false);
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const locMap = useMemo(() => buildLocationMap(locations), [locations]);

  const routeMap = useMemo(() => {
    const map: Record<number, ApiRoute> = {};
    for (const route of routes) map[route.route_id] = route;
    return map;
  }, [routes]);

  const vehicleMap = useMemo(() => {
    const map: Record<number, ApiVehicle> = {};
    for (const vehicle of vehicles) map[vehicle.vehicle_id] = vehicle;
    return map;
  }, [vehicles]);

  const vTypeMap = useMemo(() => {
    const map: Record<number, string> = {};
    for (const type of vehicleTypes) map[type.vehicle_type_id] = type.type_name;
    return map;
  }, [vehicleTypes]);

  const stats: DashboardStat[] = useMemo(() => {
    const activeVehicles = vehicles.filter(
      (v) => v.status === "available" || v.status === "on_trip"
    ).length;

    const activeTrips = trips.filter(
      (t) => t.status === "ongoing" || t.status === "boarding"
    ).length;

    const totalRevenue = bookings
      .filter(
        (b) =>
          b.booking_status !== "cancelled" && b.booking_status !== "expired"
      )
      .reduce((sum, b) => sum + (b.total_amount || 0), 0);

    const totalSeats = vehicles.reduce(
      (sum, v) => sum + (v.seat_capacity || 0),
      0
    );

    return [
      {
        id: "passengers",
        label: "អ្នកដំណើរសរុប",
        value: totals.passengers.toLocaleString("en-US"),
        note: "គណនីក្នុងប្រព័ន្ធ",
        tone: "positive",
      },
      {
        id: "bookings",
        label: "ការកក់សរុប",
        value: totals.bookings.toLocaleString("en-US"),
        note: `${bookings.filter((b) => b.booking_status === "confirmed").length} បានបញ្ជាក់`,
        tone: "positive",
      },
      {
        id: "trips",
        label: "ដំណើរសរុប",
        value: totals.trips.toLocaleString("en-US"),
        note: `${activeTrips} កំពុងដំណើរការ`,
        tone: "neutral",
      },
      {
        id: "buses",
        label: "យានជំនិះ",
        value: String(activeVehicles),
        note: `ក្នុងចំណោម ${totals.vehicles} គ្រឿង`,
        tone: "neutral",
      },
      {
        id: "occupancy",
        label: "ចំណុះកៅអីសរុប",
        value: totalSeats.toLocaleString("en-US"),
        note: `${vehicles.length} យានជំនិះ`,
        tone: "neutral",
      },
      {
        id: "revenue",
        label: "ចំណូលសរុប",
        value: `$${totalRevenue.toLocaleString("en-US")}`,
        note: "ពីការកក់បច្ចុប្បន្ន",
        tone: "positive",
      },
    ];
  }, [totals, vehicles, trips, bookings]);

  const weeklyData: WeeklyPoint[] = useMemo(() => {
    const byDay: Record<string, { revenue: number; tickets: number }> = {};

    for (const booking of bookings) {
      const date = new Date(booking.booking_date);
      const dayLabel = Number.isNaN(date.getTime())
        ? "ផ្សេងៗ"
        : KHMER_DAYS[date.getDay()];

      if (!byDay[dayLabel]) {
        byDay[dayLabel] = { revenue: 0, tickets: 0 };
      }

      byDay[dayLabel].tickets += 1;

      if (booking.booking_status !== "cancelled") {
        byDay[dayLabel].revenue += booking.total_amount || 0;
      }
    }

    return KHMER_DAYS.slice(1, 5).map((day) => ({
      day,
      revenue: byDay[day]?.revenue ?? 0,
      tickets: byDay[day]?.tickets ?? 0,
    }));
  }, [bookings]);

  const topRoutes: TopRoute[] = useMemo(() => {
    const tripToRoute: Record<number, number> = {};
    for (const trip of trips) tripToRoute[trip.trip_id] = trip.route_id;

    const counts: Record<number, { tickets: number; revenue: number }> = {};
    for (const booking of bookings) {
      const routeId = tripToRoute[booking.trip_id];
      if (!routeId) continue;
      if (!counts[routeId]) counts[routeId] = { tickets: 0, revenue: 0 };
      counts[routeId].tickets += 1;
      counts[routeId].revenue += booking.total_amount || 0;
    }

    return routes.slice(0, 4).map((route) => ({
      id: String(route.route_id),
      name: formatRouteLabel(route, locMap),
      tickets: counts[route.route_id]?.tickets ?? 0,
      revenue: counts[route.route_id]?.revenue ?? 0,
      occupancy: route.status === "active" ? 85 : 0,
    }));
  }, [routes, trips, bookings, locMap]);

  const tripRows: TripRow[] = useMemo(() => {
    return trips.map((trip) => {
      const route = routeMap[trip.route_id];
      const vehicle = vehicleMap[trip.vehicle_id];
      const { date, time } = formatDateTime(trip.departure_datetime);

      const busLabel = vehicle
        ? `${vTypeMap[vehicle.vehicle_type_id] ?? vehicle.vehicle_class.toUpperCase()} (${vehicle.license_plate})`
        : `Vehicle #${trip.vehicle_id}`;

      return {
        id: `#TRP-${trip.trip_id}`,
        route: formatRouteLabel(route, locMap) || `Route #${trip.route_id}`,
        busType: busLabel,
        dateLabel: date,
        timeLabel: time,
        passengers: vehicle?.seat_capacity ?? 0,
        status:
          trip.status === "ongoing" ||
          trip.status === "completed" ||
          trip.status === "boarding"
            ? "departed"
            : "waiting",
      };
    });
  }, [trips, routeMap, vehicleMap, vTypeMap, locMap]);

  const totalRevenue = useMemo(
    () =>
      bookings
        .filter(
          (b) =>
            b.booking_status !== "cancelled" && b.booking_status !== "expired"
        )
        .reduce((sum, b) => sum + (b.total_amount || 0), 0),
    [bookings]
  );

  const activeTrips = trips.filter(
    (t) => t.status === "ongoing" || t.status === "boarding"
  ).length;

  return (
    <div className="mx-auto max-w-[1600px] space-y-7 pb-10">
      {/* Welcome / Overview Hero */}
      <section className="relative overflow-hidden rounded-3xl bg-gradient-to-r from-[#0b192e] via-[#12253f] to-[#1b3a63] p-6 text-white shadow-xl shadow-slate-950/15 dark:border dark:border-white/10 sm:p-8">
        <div className="absolute -right-16 -top-32 h-80 w-80 rounded-full border-[40px] border-white/[0.04]" />
        <div className="absolute -right-8 bottom-[-100px] h-64 w-64 rounded-full bg-accent/15 blur-3xl" />

        <div className="relative z-10 grid gap-8 lg:grid-cols-[1fr_auto] lg:items-center">
          <div className="max-w-2xl">
            <div className="mb-4 inline-flex items-center gap-2 rounded-full border border-white/15 bg-white/10 px-3 py-1.5 text-xs font-semibold text-blue-100">
              <Activity className="h-3.5 w-3.5" />
              TRANSPORT MANAGEMENT SYSTEM
            </div>

            <h2 className="text-2xl font-bold tracking-tight sm:text-3xl">
              សូមស្វាគមន៍មកកាន់ Dashboard
            </h2>

            <p className="mt-3 max-w-xl text-sm leading-7 text-blue-100/80">
              តាមដានប្រតិបត្តិការដឹកជញ្ជូន ការកក់សំបុត្រ
              អ្នកដំណើរ និងចំណូលរបស់អ្នកនៅកន្លែងតែមួយ។
            </p>

            <div className="mt-6 flex flex-wrap gap-3">
              <Link
                href="/trips"
                className="inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-3 text-sm font-bold text-white shadow-lg shadow-accent/25 transition hover:bg-accent-dark"
              >
                គ្រប់គ្រងដំណើរ
                <ArrowRight className="h-4 w-4" />
              </Link>

              <Link
                href="/reports"
                className="inline-flex items-center gap-2 rounded-xl border border-white/20 bg-white/10 px-5 py-3 text-sm font-semibold text-white transition hover:bg-white/20"
              >
                មើលរបាយការណ៍
                <ArrowUpRight className="h-4 w-4" />
              </Link>

              <button
                type="button"
                onClick={loadData}
                disabled={loading}
                className="inline-flex items-center gap-2 rounded-xl border border-white/20 bg-white/10 px-4 py-3 text-sm font-semibold text-white transition hover:bg-white/20 disabled:opacity-50"
              >
                <RefreshCw className={`h-4 w-4 ${loading ? "animate-spin" : ""}`} />
                ផ្ទុកឡើងវិញ
              </button>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-3 sm:min-w-[320px]">
            <div className="rounded-2xl border border-white/10 bg-white/[0.08] p-4 backdrop-blur">
              <div className="flex items-center gap-2 text-blue-200">
                <CalendarDays className="h-4 w-4" />
                <span className="text-xs">ដំណើរការសរុប</span>
              </div>

              <p className="mt-3 text-3xl font-bold">
                {loading ? "—" : totals.trips.toLocaleString("en-US")}
              </p>

              <p className="mt-1 text-xs text-blue-200/70">
                ដំណើរក្នុងប្រព័ន្ធ
              </p>
            </div>

            <div className="rounded-2xl border border-white/10 bg-white/[0.08] p-4 backdrop-blur">
              <div className="flex items-center gap-2 text-emerald-200">
                <TrendingUp className="h-4 w-4" />
                <span className="text-xs">ចំណូលសរុប</span>
              </div>

              <p className="mt-3 text-3xl font-bold">
                {loading ? "—" : `$${totalRevenue.toLocaleString("en-US")}`}
              </p>

              <p className="mt-1 text-xs text-blue-200/70">
                ពីការកក់បច្ចុប្បន្ន
              </p>
            </div>

            <div className="col-span-2 flex items-center justify-between rounded-2xl border border-white/10 bg-white/[0.08] p-4 backdrop-blur">
              <div className="flex items-center gap-3">
                <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-emerald-400/15 text-emerald-300">
                  <Bus className="h-5 w-5" />
                </div>

                <div>
                  <p className="text-sm font-semibold">
                    ស្ថានភាពប្រតិបត្តិការ
                  </p>
                  <p className="mt-1 text-xs text-blue-200/70">
                    ដំណើរការកំពុងដំណើរការ
                  </p>
                </div>
              </div>

              <span className="flex items-center gap-2 rounded-full bg-emerald-400/15 px-3 py-1.5 text-xs font-bold text-emerald-300">
                <span className="h-2 w-2 animate-pulse rounded-full bg-emerald-400" />
                {loading ? "..." : `${activeTrips} ដំណើរ`}
              </span>
            </div>
          </div>
        </div>
      </section>

      {/* Error state */}
      {error && (
        <div
          role="alert"
          className="flex flex-col gap-3 rounded-2xl border border-red-200 bg-red-50 p-4 sm:flex-row sm:items-center sm:justify-between"
        >
          <div className="flex items-start gap-3">
            <AlertCircle className="mt-0.5 h-5 w-5 shrink-0 text-red-600" />
            <div>
              <p className="text-sm font-bold text-red-700">
                មានបញ្ហាក្នុងការទាញយកទិន្នន័យ
              </p>
              <p className="mt-1 text-xs leading-5 text-red-600">{error}</p>
            </div>
          </div>

          <button
            type="button"
            onClick={loadData}
            disabled={loading}
            className="shrink-0 rounded-xl border border-red-200 bg-white px-4 py-2 text-xs font-bold text-red-700 hover:bg-red-100 disabled:opacity-50"
          >
            ព្យាយាមម្ដងទៀត
          </button>
        </div>
      )}

      {/* KPI Section */}
      <section>
        <div className="mb-4 flex items-center justify-between gap-3">
          <div>
            <h3 className="text-base font-bold text-ink">ទិដ្ឋភាពទូទៅ</h3>
            <p className="mt-1 text-xs text-muted">ស្ថិតិសំខាន់ៗនៃប្រព័ន្ធ</p>
          </div>

          <div className="flex items-center gap-2 text-xs text-muted">
            <Clock3 className="h-4 w-4" />
            ទិន្នន័យ API
          </div>
        </div>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 2xl:grid-cols-6">
          {loading && trips.length === 0 ? (
            Array.from({ length: 6 }).map((_, i) => (
              <div
                key={i}
                className="h-40 animate-pulse rounded-2xl border border-line bg-white p-5"
              >
                <div className="h-11 w-11 rounded-xl bg-surface" />
                <div className="mt-6 h-3 w-24 rounded bg-surface" />
                <div className="mt-3 h-7 w-28 rounded bg-surface" />
                <div className="mt-3 h-3 w-32 rounded bg-surface" />
              </div>
            ))
          ) : (
            stats.map((stat) => <StatCard key={stat.id} stat={stat} />)
          )}
        </div>
      </section>

      {/* Analytics */}
      <div className="grid gap-5 xl:grid-cols-[minmax(0,1.65fr)_minmax(350px,1fr)]">
        <Panel
          title="ស្ថិតិចំណូល និងការកក់"
          description="ទិដ្ឋភាពសង្ខេបតាមថ្ងៃ"
          icon={TrendingUp}
          action={
            <Link
              href="/reports"
              className="inline-flex items-center gap-1 text-xs font-semibold text-accent hover:underline"
            >
              របាយការណ៍
              <ArrowUpRight className="h-3.5 w-3.5" />
            </Link>
          }
        >
          <WeeklyChart data={weeklyData} />
        </Panel>

        <Panel
          title="ផ្លូវធ្វើដំណើរពេញនិយម"
          description="ទិន្នន័យតាមផ្លូវធ្វើដំណើរ"
          icon={Route}
          action={
            <Link
              href="/routes"
              className="text-xs font-semibold text-accent hover:underline"
            >
              មើលទាំងអស់
            </Link>
          }
        >
          <TopRoutes routes={topRoutes} />
        </Panel>
      </div>

      {/* Trips */}
      <Panel
        title="ដំណើរធ្វើដំណើរថ្មីៗ"
        description="បញ្ជីដំណើរ និងស្ថានភាពយានជំនិះ"
        icon={Bus}
        action={
          <Link
            href="/trips"
            className="inline-flex items-center gap-1.5 rounded-lg bg-orange-50 px-3 py-2 text-xs font-bold text-accent transition hover:bg-orange-100 dark:hover:bg-orange-500/25"
          >
            គ្រប់គ្រងដំណើរ
            <ArrowRight className="h-3.5 w-3.5" />
          </Link>
        }
      >
        {loading && trips.length === 0 ? (
          <div className="flex items-center justify-center gap-2 py-12 text-sm text-muted">
            <Loader2 className="h-5 w-5 animate-spin text-accent" />
            កំពុងទាញយកទិន្នន័យ...
          </div>
        ) : (
          <TripsTable trips={tripRows} />
        )}
      </Panel>

      {/* Footer */}
      <div className="flex flex-col items-center justify-between gap-3 border-t border-line pt-5 text-xs text-muted sm:flex-row">
        <div className="flex items-center gap-2">
          <ShieldCheck className="h-4 w-4 text-emerald-500" />
          CamRide Transport Management
        </div>

        <p>ប្រព័ន្ធគ្រប់គ្រងប្រតិបត្តិការដឹកជញ្ជូន</p>
      </div>
    </div>
  );
}
