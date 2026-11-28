import type { Route } from "@/types/route";

export const MOCK_ROUTES: Route[] = [
  { id: "RT-001", origin: "ភ្នំពេញ", destination: "សៀមរាប", distance: "314 គីឡូម៉ែត្រ", duration: "5-6 ម៉ោង", departureTime: "06:30 ព្រឹក", arrivalTime: "12:30 រសៀល", price: 15, status: "active", dailyTrips: 6, occupancy: 94 },
  { id: "RT-002", origin: "ភ្នំពេញ", destination: "ព្រះសីហនុ", distance: "230 គីឡូម៉ែត្រ", duration: "4-5 ម៉ោង", departureTime: "07:00 ព្រឹក", arrivalTime: "12:00 ថ្ងៃត្រង់", price: 12, status: "active", dailyTrips: 5, occupancy: 88 },
  { id: "RT-003", origin: "ភ្នំពេញ", destination: "បាត់ដំបង", distance: "291 គីឡូម៉ែត្រ", duration: "4-5 ម៉ោង", departureTime: "07:30 ព្រឹក", arrivalTime: "12:30 រសៀល", price: 12, status: "active", dailyTrips: 4, occupancy: 82 },
  { id: "RT-004", origin: "ភ្នំពេញ", destination: "កំពត", distance: "148 គីឡូម៉ែត្រ", duration: "2-3 ម៉ោង", departureTime: "08:00 ព្រឹក", arrivalTime: "11:00 ព្រឹក", price: 10, status: "active", dailyTrips: 8, occupancy: 79 },
  { id: "RT-005", origin: "ភ្នំពេញ", destination: "ក្រចេះ", distance: "346 គីឡូម៉ែត្រ", duration: "6-7 ម៉ោង", departureTime: "06:00 ព្រឹក", arrivalTime: "13:00 រសៀល", price: 18, status: "active", dailyTrips: 3, occupancy: 71 },
  { id: "RT-006", origin: "ភ្នំពេញ", destination: "ស្ទឹងត្រែង", distance: "487 គីឡូម៉ែត្រ", duration: "8-9 ម៉ោង", departureTime: "05:30 ព្រឹក", arrivalTime: "14:30 រសៀល", price: 22, status: "active", dailyTrips: 2, occupancy: 65 },
  { id: "RT-007", origin: "ភ្នំពេញ", destination: "បន្ទាយមានជ័យ", distance: "395 គីឡូម៉ែត្រ", duration: "6-7 ម៉ោង", departureTime: "06:00 ព្រឹក", arrivalTime: "13:00 រសៀល", price: 20, status: "inactive", dailyTrips: 0, occupancy: 0 },
  { id: "RT-008", origin: "ភ្នំពេញ", destination: "តាកែវ", distance: "78 គីឡូម៉ែត្រ", duration: "1.5-2 ម៉ោង", departureTime: "09:00 ព្រឹក", arrivalTime: "11:00 ព្រឹក", price: 6, status: "active", dailyTrips: 10, occupancy: 91 },
  { id: "RT-009", origin: "ភ្នំពេញ", destination: "ព្រៃវែង", distance: "109 គីឡូម៉ែត្រ", duration: "2-3 ម៉ោង", departureTime: "08:30 ព្រឹក", arrivalTime: "11:30 ព្រឹក", price: 7, status: "seasonal", dailyTrips: 4, occupancy: 60 },
  { id: "RT-010", origin: "ភ្នំពេញ", destination: "ពោធិ៍សាត់", distance: "188 គីឡូម៉ែត្រ", duration: "3-4 ម៉ោង", departureTime: "07:30 ព្រឹក", arrivalTime: "11:30 ព្រឹក", price: 10, status: "active", dailyTrips: 5, occupancy: 77 },
];

export const ROUTE_STATS = {
  total: 10,
  active: 8,
  inactive: 1,
  seasonal: 1,
  totalDailyTrips: 47,
};
