import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { createItem, deleteItem, listItems, updateItem } from "../lib/itemsApi";
import { queryKeys } from "../lib/queryKeys";
import type { ItemCreateRaw, ItemPatchRaw } from "../types/items";

export const useItems = (search: string) =>
  useQuery({
    queryKey: queryKeys.items.list(search),
    queryFn: () => listItems(search),
  });

const useInvalidateItems = () => {
  const queryClient = useQueryClient();
  return () => queryClient.invalidateQueries({ queryKey: queryKeys.items.all });
};

export const useCreateItem = () => {
  const invalidate = useInvalidateItems();
  return useMutation({
    mutationFn: (body: ItemCreateRaw) => createItem(body),
    onSuccess: invalidate,
  });
};

interface UpdateItemVariables {
  id: number;
  body: ItemPatchRaw;
}

export const useUpdateItem = () => {
  const invalidate = useInvalidateItems();
  return useMutation({
    mutationFn: ({ id, body }: UpdateItemVariables) => updateItem(id, body),
    onSuccess: invalidate,
  });
};

export const useDeleteItem = () => {
  const invalidate = useInvalidateItems();
  return useMutation({
    mutationFn: (id: number) => deleteItem(id),
    onSuccess: invalidate,
  });
};
