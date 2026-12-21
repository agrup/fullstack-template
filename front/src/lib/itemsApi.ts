import { apiClient } from "./apiClient";
import type { ItemCreateRaw, ItemPatchRaw, ItemRaw } from "../types/items";

// Thin controller over `/api/v1/items`: one function per endpoint, no UI logic.
const ITEMS_PATH = "/api/v1/items";

export const listItems = async (search?: string): Promise<ItemRaw[]> => {
  const params = search ? { search } : undefined;
  const { data } = await apiClient.get<ItemRaw[]>(ITEMS_PATH, { params });
  return data;
};

export const createItem = async (body: ItemCreateRaw): Promise<ItemRaw> => {
  const { data } = await apiClient.post<ItemRaw>(ITEMS_PATH, body);
  return data;
};

export const updateItem = async (id: number, body: ItemPatchRaw): Promise<ItemRaw> => {
  const { data } = await apiClient.patch<ItemRaw>(`${ITEMS_PATH}/${id}`, body);
  return data;
};

export const deleteItem = async (id: number): Promise<void> => {
  await apiClient.delete(`${ITEMS_PATH}/${id}`);
};
