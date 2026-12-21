import { useState } from "react";
import { App as AntdApp, Button, Input, Popconfirm, Space, Table, Typography } from "antd";
import type { TableColumnsType } from "antd";

import { useCreateItem, useDeleteItem, useItems, useUpdateItem } from "../../hooks/useItems";
import { toErrorMessage } from "../../lib/errors";
import type { ItemCreateRaw, ItemRaw } from "../../types/items";
import { ItemFormModal } from "./ItemFormModal";
import type { ItemFormValues } from "./ItemFormModal";

const fullWidth = { width: "100%" };
const toolbarStyle = { width: "100%", justifyContent: "space-between" };
const titleStyle = { margin: 0 };
const searchStyle = { width: 240 };

const formatDate = (iso: string): string => new Date(iso).toLocaleString();

/** An empty description is sent as `null` so the API clears it. */
const toBody = (values: ItemFormValues): ItemCreateRaw => ({
  name: values.name.trim(),
  description: values.description?.trim() || null,
});

const ItemsScreen = () => {
  const { message } = AntdApp.useApp();
  const [search, setSearch] = useState("");
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<ItemRaw | null>(null);

  const itemsQuery = useItems(search);
  const createMutation = useCreateItem();
  const updateMutation = useUpdateItem();
  const deleteMutation = useDeleteItem();

  const openCreate = () => {
    setEditing(null);
    setModalOpen(true);
  };
  const openEdit = (item: ItemRaw) => {
    setEditing(item);
    setModalOpen(true);
  };
  const closeModal = () => {
    setModalOpen(false);
  };

  const onError = (error: unknown) => {
    message.error(toErrorMessage(error));
  };

  const handleSubmit = (values: ItemFormValues) => {
    const body = toBody(values);
    const onSuccess = () => {
      message.success(editing ? "Item updated" : "Item created");
      closeModal();
    };
    if (editing) {
      updateMutation.mutate({ id: editing.id, body }, { onSuccess, onError });
    } else {
      createMutation.mutate(body, { onSuccess, onError });
    }
  };

  const handleDelete = (item: ItemRaw) => {
    deleteMutation.mutate(item.id, {
      onSuccess: () => {
        message.success("Item deleted");
      },
      onError,
    });
  };

  const renderActions = (_: unknown, item: ItemRaw) => (
    <Space>
      <Button
        size="small"
        onClick={() => {
          openEdit(item);
        }}
      >
        Edit
      </Button>
      <Popconfirm
        title="Delete this item?"
        okText="Delete"
        onConfirm={() => {
          handleDelete(item);
        }}
      >
        <Button size="small" danger>
          Delete
        </Button>
      </Popconfirm>
    </Space>
  );

  const columns: TableColumnsType<ItemRaw> = [
    { title: "Name", dataIndex: "name", key: "name" },
    { title: "Description", dataIndex: "description", key: "description", render: (value: string | null) => value ?? "—" },
    { title: "Updated", dataIndex: "updated_at", key: "updated_at", render: formatDate },
    { title: "Actions", key: "actions", render: renderActions },
  ];

  const saving = createMutation.isPending || updateMutation.isPending;
  const loadError = itemsQuery.error ? toErrorMessage(itemsQuery.error) : null;

  return (
    <Space direction="vertical" size="middle" style={fullWidth}>
      <Space style={toolbarStyle}>
        <Typography.Title level={3} style={titleStyle}>
          Items
        </Typography.Title>
        <Space>
          <Input.Search placeholder="Search" allowClear onSearch={setSearch} style={searchStyle} />
          <Button type="primary" onClick={openCreate}>
            New item
          </Button>
        </Space>
      </Space>
      {loadError && <Typography.Text type="danger">{loadError}</Typography.Text>}
      <Table<ItemRaw>
        rowKey="id"
        columns={columns}
        dataSource={itemsQuery.data ?? []}
        loading={itemsQuery.isLoading}
        pagination={{ pageSize: 20 }}
      />
      <ItemFormModal open={modalOpen} item={editing} saving={saving} onSubmit={handleSubmit} onCancel={closeModal} />
    </Space>
  );
};

export { ItemsScreen };
