/**
 * TEMPORARY MOCK DATA for building the dashboard UI.
 * Delete this file and load real data from `src/services` once the backend is ready.
 */
import type { DashboardStat, TopRoute, TripRow, WeeklyPoint } from "@/types/dashboard";

export const MOCK_STATS: DashboardStat[] = [
  { id: "passengers", label: "អ្នកដំណើរសរុប", value: "12,480", note: "+12.4% ធៀបខែមុន", tone: "positive" },
  { id: "bookings", label: "ការកក់សរុប", value: "3,892", note: "+8.1% ធៀបខែមុន", tone: "positive" },
  { id: "trips", label: "ដំណើរថ្ងៃនេះ", value: "48", note: "38 កំពុងដំណើរការ", tone: "neutral" },
  { id: "buses", label: "យានជំនិះ", value: "32", note: "ក្នុងចំណោម 45  គ្រឿង", tone: "neutral" },
  { id: "occupancy", label: "អត្រាកក់កៅអី", value: "78%", note: "1,120 / 1,436 កៅអី", tone: "neutral" },
  { id: "revenue", label: "ចំណូលសរុប", value: "$48,920", note: "+15.2% ធៀបខែមុន", tone: "positive" },
];

export const WEEKLY_MAX = { revenue: 10000, tickets: 500 };

export const MOCK_WEEKLY: WeeklyPoint[] = [
  { day: "ច័ន្ទ", revenue: 6200, tickets: 225 },
  { day: "អង្គារ", revenue: 8400, tickets: 310 },
  { day: "ពុធ", revenue: 4300, tickets: 165 },
  { day: "ព្រហស្បតិ៍", revenue: 9800, tickets: 350 },
];

export const MOCK_TOP_ROUTES: TopRoute[] = [
  { id: "r1", name: "ភ្នំពេញ → សៀមរាប", tickets: 1420, revenue: 18460, occupancy: 94 },
  { id: "r2", name: "ភ្នំពេញ → ព្រះសីហនុ", tickets: 980, revenue: 12740, occupancy: 88 },
  { id: "r3", name: "ភ្នំពេញ → បាត់ដំបង", tickets: 750, revenue: 9000, occupancy: 82 },
  { id: "r4", name: "ភ្នំពេញ → កំពត", tickets: 490, revenue: 5880, occupancy: 79 },
];

const ROUTES = [
  "ភ្នំពេញ → បាត់ដំបង",
  "ភ្នំពេញ → សៀមរាប",
  "ភ្នំពេញ → ព្រះសីហនុ",
  "ភ្នំពេញ → កំពត",
];
const BUS_TYPES = ["Standard Bus", "VIP Van", "Sleeper Bus"];
const TIMES = ["06:30 ព្រឹក", "08:00 ព្រឹក", "10:30 ព្រឹក", "01:00 រសៀល", "03:30 រសៀល"];

/** 48 rows so that pagination (10 per page) has 5 pages, like the Figma. */
export const MOCK_TRIPS: TripRow[] = Array.from({ length: 48 }, (_, i) => ({
  id: `#TRP-${89212 - i}`,
  route: ROUTES[i % ROUTES.length],
  busType: BUS_TYPES[i % BUS_TYPES.length],
  dateLabel: "ថ្ងៃនេះ",
  timeLabel: TIMES[i % TIMES.length],
  passengers: 30 - ((i * 7) % 14),
  status: i % 4 < 2 ? "departed" : "waiting",
}));
