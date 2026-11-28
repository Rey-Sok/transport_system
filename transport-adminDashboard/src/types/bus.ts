export type BusStatus = "active" | "maintenance" | "inactive";
export type BusType = "Standard Bus" | "VIP Van" | "Sleeper Bus" | "Mini Bus";

export interface Bus {
  id: string;           // "BUS-001"
  plateNumber: string;  // "2A-1234"
  model: string;
  type: BusType;
  capacity: number;
  status: BusStatus;
  driverName: string;
  currentRoute: string;
  lastService: string;
  mileage: string;
  year: number;
}
