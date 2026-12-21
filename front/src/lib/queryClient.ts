import { QueryClient } from "@tanstack/react-query";

/**
 * The single TanStack Query client for the whole app. Keep it a module singleton, never created
 * inside a render: `useQuery` binds to the client it saw first, so a re-created client makes
 * invalidations miss the queries they target.
 */
export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      refetchOnWindowFocus: false,
      retry: 1,
    },
  },
});
