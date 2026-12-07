/**
 * Paths relative to NEXT_PUBLIC_API_BASE_URL (https://transport-api-rnn3.onrender.com/api/v1).
 */
export const ENDPOINTS = {
  // Auth
  login: "/login",
  logout: "/logout",
  refresh: "/refresh",
  me: "/me",
  changePassword: "/change-password",
  forgotPassword: "/forgot-password",
  verifyResetOtp: "/verify-reset-otp",
  resetPassword: "/reset-password",

  // Core modules
  locations: "/locations",
  stations: "/stations",
  routes: "/routes",
  vehicles: "/vehicles",
  vehicleTypes: "/vehicle-types",
  drivers: "/drivers",
  staff: "/staff",
  trips: "/trips",
  bookings: "/bookings",
  bookingCheckIn: "/bookings/check-in",
  passengers: "/passengers",
  passenger: "/passenger",
  roles: "/roles",
  permissions: "/permissions",
  paymentMethods: "/payment-methods",
  payments: "/payments",
  paymentsGenQr: "/payments/gen_qr",
} as const;
