import type { Booking } from "@/types/booking";

const ROUTES = [
  "ភ្នំពេញ → សៀមរាប",
  "ភ្នំពេញ → ព្រះសីហនុ",
  "ភ្នំពេញ → បាត់ដំបង",
  "ភ្នំពេញ → កំពត",
];
const BUS_TYPES = ["Standard Bus", "VIP Van", "Sleeper Bus"];
const TIMES = ["06:30 ព្រឹក", "08:00 ព្រឹក", "10:30 ព្រឹក", "01:00 រសៀល", "03:30 រសៀល"];
const STATUSES: Array<Booking["status"]> = ["confirmed", "pending", "cancelled"];

const PASSENGERS = [
  { name: "ចាន់ លីន", phone: "+855 98 765 432", initials: "CL", color: "bg-blue-500" },
  { name: "សុខ ដារ", phone: "+855 12 345 678", initials: "SD", color: "bg-purple-500" },
  { name: "ទេព វណ្ណ", phone: "+855 16 998 877", initials: "TV", color: "bg-emerald-500" },
  { name: "គង់ ពិសី", phone: "+855 77 123 456", initials: "KP", color: "bg-rose-500" },
  { name: "ហេង សំរិទ្ធ", phone: "+855 85 654 321", initials: "HR", color: "bg-amber-500" },
];

export const MOCK_BOOKINGS: Booking[] = Array.from({ length: 50 }, (_, i) => {
  const p = PASSENGERS[i % PASSENGERS.length];
  return {
    id: `#BK-${20481 - i}`,
    passengerId: `#PAX-${10493 + (i % 20)}`,
    passengerName: p.name,
    passengerPhone: p.phone,
    passengerInitials: p.initials,
    avatarColor: p.color,
    route: ROUTES[i % ROUTES.length],
    busType: BUS_TYPES[i % BUS_TYPES.length],
    seatNumber: `${String.fromCharCode(65 + (i % 5))}${(i % 10) + 1}`,
    travelDate: "19 វិច្ឆិកា 2026",
    travelTime: TIMES[i % TIMES.length],
    amount: [15, 18, 12, 10][i % 4],
    status: STATUSES[i % 3],
    bookedAt: "18 វិច្ឆិកា 2026 10:30 ព្រឹក",
  };
});

export const BOOKING_STATS = {
  total: 3892,
  confirmed: 2847,
  confirmedPercent: 73.1,
  pending: 612,
  pendingPercent: 15.7,
  cancelled: 433,
  cancelledPercent: 11.1,
  revenue: 48920,
};
