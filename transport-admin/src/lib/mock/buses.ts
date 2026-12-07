import type { Bus } from "@/types/bus";

export const MOCK_BUSES: Bus[] = [
  { id: "BUS-001", plateNumber: "2A-1234", model: "Yutong ZK6122H9", type: "Standard Bus", capacity: 45, status: "active", driverName: "ហេង សំរិទ្ធ", currentRoute: "ភ្នំពេញ → សៀមរាប", lastService: "1 វិច្ឆិកា 2026", mileage: "142,560 គីឡូ", year: 2020 },
  { id: "BUS-002", plateNumber: "2B-5678", model: "King Long XMQ6900", type: "VIP Van", capacity: 16, status: "active", driverName: "ណុប ចន្ទ", currentRoute: "ភ្នំពេញ → ព្រះសីហនុ", lastService: "15 តុលា 2026", mileage: "98,340 គីឡូ", year: 2021 },
  { id: "BUS-003", plateNumber: "2C-9012", model: "Higer KLQ6109G", type: "Sleeper Bus", capacity: 36, status: "active", driverName: "វ៉ន ភ័ក្ត", currentRoute: "ភ្នំពេញ → ក្រចេះ", lastService: "20 តុលា 2026", mileage: "215,890 គីឡូ", year: 2019 },
  { id: "BUS-004", plateNumber: "2D-3456", model: "Yutong ZK6122H9", type: "Standard Bus", capacity: 45, status: "maintenance", driverName: "—", currentRoute: "—", lastService: "5 វិច្ឆិកា 2026", mileage: "178,230 គីឡូ", year: 2020 },
  { id: "BUS-005", plateNumber: "2E-7890", model: "Toyota Hiace", type: "Mini Bus", capacity: 12, status: "active", driverName: "ប្រាក់ ហ៊ុន", currentRoute: "ភ្នំពេញ → តាកែវ", lastService: "10 វិច្ឆិកា 2026", mileage: "67,120 គីឡូ", year: 2022 },
  { id: "BUS-006", plateNumber: "2F-2345", model: "King Long XMQ6900", type: "VIP Van", capacity: 16, status: "active", driverName: "ដែន ណារ៉ូ", currentRoute: "ភ្នំពេញ → កំពត", lastService: "8 វិច្ឆិកា 2026", mileage: "54,780 គីឡូ", year: 2023 },
  { id: "BUS-007", plateNumber: "2G-6789", model: "Higer KLQ6109G", type: "Sleeper Bus", capacity: 36, status: "active", driverName: "ភីរ៉ូ សំអាង", currentRoute: "ភ្នំពេញ → ស្ទឹងត្រែង", lastService: "12 វិច្ឆិកា 2026", mileage: "301,450 គីឡូ", year: 2018 },
  { id: "BUS-008", plateNumber: "2H-0123", model: "Yutong ZK6122H9", type: "Standard Bus", capacity: 45, status: "active", driverName: "មាស រ​ត្ន", currentRoute: "ភ្នំពេញ → បាត់ដំបង", lastService: "3 វិច្ឆិកា 2026", mileage: "126,540 គីឡូ", year: 2021 },
  { id: "BUS-009", plateNumber: "2I-4567", model: "Toyota Hiace", type: "Mini Bus", capacity: 12, status: "inactive", driverName: "—", currentRoute: "—", lastService: "15 មិថុនា 2026", mileage: "89,670 គីឡូ", year: 2020 },
  { id: "BUS-010", plateNumber: "2J-8901", model: "Yutong ZK6122H9", type: "Standard Bus", capacity: 45, status: "active", driverName: "អ៊ូ តារ៉ា", currentRoute: "ភ្នំពេញ → ព្រៃវែង", lastService: "6 វិច្ឆិកា 2026", mileage: "193,280 គីឡូ", year: 2019 },
  { id: "BUS-011", plateNumber: "2K-2345", model: "King Long XMQ6900", type: "VIP Van", capacity: 16, status: "maintenance", driverName: "—", currentRoute: "—", lastService: "18 វិច្ឆិកា 2026", mileage: "72,100 គីឡូ", year: 2022 },
  { id: "BUS-012", plateNumber: "2L-6789", model: "Higer KLQ6109G", type: "Standard Bus", capacity: 45, status: "active", driverName: "ប៉ែន វុទ្ធ", currentRoute: "ភ្នំពេញ → ពោធិ៍សាត់", lastService: "14 វិច្ឆិកា 2026", mileage: "158,920 គីឡូ", year: 2020 },
];

export const BUS_STATS = {
  total: 32,
  active: 27,
  maintenance: 3,
  inactive: 2,
  totalCapacity: 1436,
};
