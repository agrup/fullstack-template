import { useEffect } from "react";
import { Form, Input, Modal } from "antd";

import type { ItemRaw } from "../../types/items";

export interface ItemFormValues {
  name: string;
  description?: string;
}

interface ItemFormModalProps {
  open: boolean;
  /** The item being edited; `null` creates a new one. */
  item: ItemRaw | null;
  saving: boolean;
  onSubmit: (values: ItemFormValues) => void;
  onCancel: () => void;
}

const ItemFormModal = ({ open, item, saving, onSubmit, onCancel }: ItemFormModalProps) => {
  const [form] = Form.useForm<ItemFormValues>();

  useEffect(() => {
    if (open) form.setFieldsValue({ name: item?.name ?? "", description: item?.description ?? "" });
  }, [open, item, form]);

  const title = item ? "Edit item" : "New item";

  return (
    <Modal
      open={open}
      title={title}
      okText="Save"
      confirmLoading={saving}
      onOk={form.submit}
      onCancel={onCancel}
      forceRender
    >
      <Form form={form} layout="vertical" onFinish={onSubmit}>
        <Form.Item label="Name" name="name" rules={[{ required: true, whitespace: true, max: 120 }]}>
          <Input />
        </Form.Item>
        <Form.Item label="Description" name="description">
          <Input.TextArea rows={3} />
        </Form.Item>
      </Form>
    </Modal>
  );
};

export { ItemFormModal };
