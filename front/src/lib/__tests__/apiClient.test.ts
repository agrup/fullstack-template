import { AxiosHeaders } from "axios";
import type { InternalAxiosRequestConfig } from "axios";
import { beforeEach, describe, expect, it, vi } from "vitest";

import { apiClient, attachIdToken } from "../apiClient";
import { auth } from "../firebase";

// A stand-in for `auth`: the test decides who `currentUser` is.
vi.mock("../firebase", () => ({ auth: { currentUser: null } }));

type MutableAuth = { currentUser: { getIdToken: () => Promise<string> } | null };
const mockAuth = auth as unknown as MutableAuth;

const emptyConfig = (): InternalAxiosRequestConfig => ({ headers: new AxiosHeaders() });

describe("apiClient", () => {
  beforeEach(() => {
    mockAuth.currentUser = null;
  });

  it("adds the Firebase ID token as a bearer token", async () => {
    mockAuth.currentUser = { getIdToken: vi.fn().mockResolvedValue("id-token-123") };

    const config = await attachIdToken(emptyConfig());

    expect(config.headers.get("Authorization")).toBe("Bearer id-token-123");
  });

  it("sends no Authorization header when nobody is signed in", async () => {
    const config = await attachIdToken(emptyConfig());

    expect(config.headers.has("Authorization")).toBe(false);
  });

  it("runs the interceptor on real requests", async () => {
    mockAuth.currentUser = { getIdToken: vi.fn().mockResolvedValue("live-token") };
    let sentHeaders: AxiosHeaders | undefined;
    // A custom adapter stands in for the network and records what would have been sent.
    const adapter = vi.fn(async (config: InternalAxiosRequestConfig) => {
      sentHeaders = config.headers;
      return { data: [], status: 200, statusText: "OK", headers: {}, config };
    });

    await apiClient.get("/api/v1/items", { adapter });

    expect(adapter).toHaveBeenCalledOnce();
    expect(sentHeaders?.get("Authorization")).toBe("Bearer live-token");
  });
});
