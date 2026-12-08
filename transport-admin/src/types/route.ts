export type RouteStatus = "active" | "inactive" | "seasonal";

export interface Route {
  id: string;
  origin: string;
  destination: string;
  distance: string;     // "314 គីឡូម៉ែត្រ"
  duration: string;     // "5-6 ម៉ោង"
  departureTime: string;
  arrivalTime: string;
  price: number;
  busId?: string;
  driverId?: string;
  status: RouteStatus;
  dailyTrips: number;
  occupancy: number;    // percent
}
