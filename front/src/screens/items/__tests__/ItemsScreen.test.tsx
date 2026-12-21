import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";

import { createItem, listItems } from "../../../lib/itemsApi";
import { renderWithProviders } from "../../../test/render";
import type { ItemRaw } from "../../../types/items";
import { ItemsScreen } from "../ItemsScreen";

// The API layer is mocked; everything above it (hooks, query cache, table, modal) is real.
vi.mock("../../../lib/itemsApi", () => ({
  listItems: vi.fn(),
  createItem: vi.fn(),
  updateItem: vi.fn(),
  deleteItem: vi.fn(),
}));

const makeItem = (id: number, name: string, description: string | null = null): ItemRaw => ({
  id,
  name,
  description,
  created_at: "2026-01-01T10:00:00Z",
  updated_at: "2026-01-01T10:00:00Z",
});

describe("ItemsScreen", () => {
  beforeEach(() => {
    vi.mocked(listItems).mockResolvedValue([makeItem(1, "First item", "Hello"), makeItem(2, "Second item")]);
  });

  it("lists the items the API returns", async () => {
    renderWithProviders(<ItemsScreen />);

    expect(await screen.findByText("First item")).toBeInTheDocument();
    expect(screen.getByText("Second item")).toBeInTheDocument();
    expect(screen.getByText("Hello")).toBeInTheDocument();
    expect(listItems).toHaveBeenCalledWith("");
  });

  it("creates an item from the modal and refreshes the list", async () => {
    const user = userEvent.setup();
    vi.mocked(createItem).mockResolvedValue(makeItem(3, "Brand new"));
    renderWithProviders(<ItemsScreen />);
    await screen.findByText("First item");

    vi.mocked(listItems).mockResolvedValue([
      makeItem(1, "First item", "Hello"),
      makeItem(2, "Second item"),
      makeItem(3, "Brand new"),
    ]);

    await user.click(screen.getByRole("button", { name: "New item" }));
    const dialog = await screen.findByRole("dialog");
    await user.type(within(dialog).getByLabelText("Name"), "  Brand new  ");
    await user.click(within(dialog).getByRole("button", { name: "Save" }));

    await waitFor(() => {
      expect(createItem).toHaveBeenCalledWith({ name: "Brand new", description: null });
    });
    expect(await screen.findByText("Brand new")).toBeInTheDocument();
    expect(listItems).toHaveBeenCalledTimes(2);
  });

  it("does not call the API when the name is empty", async () => {
    const user = userEvent.setup();
    renderWithProviders(<ItemsScreen />);
    await screen.findByText("First item");

    await user.click(screen.getByRole("button", { name: "New item" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getByRole("button", { name: "Save" }));

    expect(await within(dialog).findByText(/name.*required/i)).toBeInTheDocument();
    expect(createItem).not.toHaveBeenCalled();
  });
});
