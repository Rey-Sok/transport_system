export interface ApiMeta {
  page: number;
  per_page: number;
  total: number;
  total_pages: number;
}

export interface ApiErrorInfo {
  code?: string;
  message?: string;
}

export interface ApiResponse<T> {
  success: boolean;
  data: T;
  meta?: ApiMeta;
  error?: ApiErrorInfo;
  message?: string;
}

export type AccountStatus = "active" | "inactive" | "suspended";
export type Gender = "MALE" | "FEMALE" | "OTHER";

export interface AuthTokenPair {
  access_token: string;
  refresh_token: string;
  expires_in: number;
  token_type: string;
}

export interface StaffUser {
  staff_id?: number;
  passenger_id?: number;
  first_name?: string;
  last_name?: string;
  email?: string;
  phone_number?: string;
  role?: string;
  role_id?: number;
  status?: AccountStatus;
  driver_status?: string;
  license_number?: string;
  license_expiry?: string;
  rating_avg?: number;
  profile_image?: string;
  gender?: string;
  birthday?: string;
  nationality?: string;
  created_at?: string;
  last_login_at?: string;
}

export interface ApiLocation {
  location_id: number;
  name: string;
  name_km?: string;
  address?: string;
  latitude?: number;
  longitude?: number;
}

export interface ApiRoute {
  route_id: number;
  origin_id: number;
  destination_id: number;
  distance_km: number;
  estimated_duration_minutes: number;
  status: string;
}

export type VehicleClass = "normal" | "vip";
export type VehicleStatus = "available" | "on_trip" | "maintenance" | "retired";

export interface ApiVehicle {
  vehicle_id: number;
  vehicle_type_id: number;
  license_plate: string;
  seat_capacity: number;
  vehicle_class: VehicleClass;
  status: VehicleStatus;
  facilities?: string[];
  image?: string;
  created_at?: string;
}

export interface ApiVehicleType {
  vehicle_type_id: number;
  type_name: string;
  description?: string;
}

export interface ApiStaffView {
  staff_id: number;
  first_name: string;
  last_name: string;
  email: string;
  phone_number: string;
  role: string;
  role_id: number;
  status: AccountStatus;
  driver_status?: string;
  license_number?: string;
  license_expiry?: string;
  rating_avg?: number;
  birthday?: string;
  created_at?: string;
  updated_at?: string;
  last_login_at?: string;
}

export type ApiTripStatus = "scheduled" | "boarding" | "ongoing" | "completed" | "cancelled";

export interface ApiTrip {
  trip_id: number;
  route_id: number;
  vehicle_id: number;
  driver_id: number;
  departure_datetime: string;
  arrival_datetime?: string;
  ticket_price: number;
  discount_percent?: number;
  final_price: number;
  status: ApiTripStatus;
  created_at?: string;
}

export type ApiBookingStatus = "pending" | "confirmed" | "cancelled" | "completed" | "expired";

export interface ApiBooking {
  booking_id: number;
  booking_code: string;
  trip_id: number;
  passenger_id?: number;
  passenger_name: string;
  passenger_phone: string;
  booking_status: ApiBookingStatus;
  total_amount: number;
  booking_date: string;
  boarding_stop_id?: number;
  dropoff_stop_id?: number;
  cancel_reason?: string;
  cancelled_at?: string;
  expires_at?: string;
  qr_code?: string;
  staff_id?: number;
}

export interface ApiPassenger {
  passenger_id: number;
  first_name: string;
  last_name: string;
  email: string;
  phone_number: string;
  gender?: Gender | string;
  birthday?: string;
  nationality?: string;
  status: AccountStatus;
  auth_provider?: string;
  profile_image?: string;
  created_at?: string;
  updated_at?: string;
  last_login_at?: string;
}

export interface ApiRouteStop {
  station_id: number;
  location_id: number;
  route_id?: number;
  stop_name: string;
  stop_order?: number;
  address?: string;
  arrival_offset_minutes?: number;
  latitude?: number;
  longitude?: number;
  google_place_id?: string;
}

export type ApiStation = ApiRouteStop;

export type PaymentStatus = "PENDING" | "PAID" | "FAILED" | "EXPIRED" | "REFUNDED";

export interface ApiPaymentResult {
  transaction_ref: string;
  amount: string;
  currency: string;
  payment_status: PaymentStatus;
  paid_at?: string | null;
}

export interface ApiPaymentQRResult {
  abapay_deeplink: string;
  qr_image: string;
  qr_string?: string;
  payment: ApiPaymentResult;
}

export interface ApiVehicleSeat {
  seat_id: number;
  vehicle_id: number;
  seat_number: string;
  seat_row: number;
  seat_column: number;
}

export interface ApiTripSeat {
  trip_seat_id: number;
  seat_id: number;
  seat_number: string;
  seat_row: number;
  seat_column: number;
  status: string;
}

export interface ApiBookingSeatDetail {
  trip_seat_id: number;
  seat_id: number;
  seat_number: string;
  price: number;
  is_active: boolean;
  checked_in_at?: string;
}

export interface ApiBookingDetails {
  booking: ApiBooking;
  seats: ApiBookingSeatDetail[];
}

export interface ApiDriverDetails {
  driver: ApiStaffView;
  trips: ApiTrip[];
  trip_meta?: ApiMeta;
}

export interface ApiRole {
  role_id: number;
  role_name: string;
  description?: string;
}

export interface ApiPermission {
  permission_id: number;
  permission_name: string;
  module: string;
  action: string;
}

export interface ApiPaymentMethod {
  payment_method_id: number;
  code: string;
  name: string;
  is_active: boolean;
}
