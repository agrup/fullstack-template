// Every query key in one place, so invalidations match the queries they mean to refresh.
export const queryKeys = {
  items: {
    all: ["items"] as const,
    list: (search: string) => ["items", "list", search] as const,
  },
};
