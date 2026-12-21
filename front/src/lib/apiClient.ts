import axios from "axios";
import type { InternalAxiosRequestConfig } from "axios";

import { auth } from "./firebase";

/** Single axios instance for the backend. Every request carries the current user's Firebase ID token. */
export const apiClient = axios.create({
  baseURL: import.meta.env.VITE_API_URL,
  headers: { "Content-Type": "application/json" },
});

/** Adds `Authorization: Bearer <id token>` when a user is signed in. `getIdToken()` refreshes an expired token. */
export const attachIdToken = async (config: InternalAxiosRequestConfig): Promise<InternalAxiosRequestConfig> => {
  const user = auth.currentUser;
  if (user) {
    const token = await user.getIdToken();
    config.headers.set("Authorization", `Bearer ${token}`);
  }
  return config;
};

apiClient.interceptors.request.use(attachIdToken);
