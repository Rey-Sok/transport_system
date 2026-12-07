export interface DashboardStat {
  id: string;
  label: string;
  value: string;
  /** Small line under the value, e.g. "+12.4% compared to last month". */
  note: string;
  /** Green = positive trend, muted = neutral info. */
  tone: "positive" | "neutral";
}

export interface WeeklyPoint {
  day: string;
  revenue: number; // USD
  tickets: number;
}

export interface TopRoute {
  id: string;
  name: string;
  tickets: number;
  revenue: number; // USD
  occupancy: number; // percent
}

export type TripStatus = "departed" | "waiting";

export interface TripRow {
  id: string;
  route: string;
  busType: string;
  dateLabel: string;
  timeLabel: string;
  passengers: number;
  status: TripStatus;
}
