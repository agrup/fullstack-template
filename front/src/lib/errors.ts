import { isAxiosError } from "axios";

/** A message fit for the UI from anything thrown by axios, Firebase or our own code. */
export const toErrorMessage = (error: unknown): string => {
  if (isAxiosError<{ detail?: unknown }>(error)) {
    const detail = error.response?.data?.detail;
    if (typeof detail === "string") return detail;
    return error.message;
  }
  if (error instanceof Error) return error.message;
  return "Something went wrong.";
};
