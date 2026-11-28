import axios, { AxiosError } from "axios";

const baseURL = process.env.NEXT_PUBLIC_API_BASE_URL;

if (!baseURL && process.env.NODE_ENV !== "production") {
  console.warn(
    "NEXT_PUBLIC_API_BASE_URL is not set. Copy .env.example to .env.local and set it."
  );
}

/** Shared Axios instance. Every service call should go through this. */
export const api = axios.create({
  baseURL,
  timeout: 15000,
  headers: { "Content-Type": "application/json" },
});

// Auth is NOT implemented yet. When the backend defines how login works
// (cookie session or token), attach it here in a request interceptor.

api.interceptors.response.use(
  (response) => response,
  (error: AxiosError) => Promise.reject(error)
);
