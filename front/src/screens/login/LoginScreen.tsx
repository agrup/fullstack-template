import { useState } from "react";
import { Alert, Button, Card, Form, Input, Space, Typography } from "antd";
import { createUserWithEmailAndPassword, signInWithEmailAndPassword } from "firebase/auth";
import { Navigate } from "react-router-dom";

import { useAuth } from "../../hooks/useAuth";
import { toErrorMessage } from "../../lib/errors";
import { auth } from "../../lib/firebase";
import { PATHS } from "../../routes/paths";

interface Credentials {
  email: string;
  password: string;
}

type Mode = "signIn" | "signUp";

const wrapperStyle = { display: "flex", justifyContent: "center", alignItems: "center", minHeight: "100vh" };
const cardStyle = { width: 360 };
const alertStyle = { marginBottom: 16 };

const LoginScreen = () => {
  const { user } = useAuth();
  const [form] = Form.useForm<Credentials>();
  const [submitting, setSubmitting] = useState<Mode | null>(null);
  const [error, setError] = useState<string | null>(null);

  if (user) return <Navigate to={PATHS.items} replace />;

  const submit = async (mode: Mode) => {
    setError(null);
    try {
      const { email, password } = await form.validateFields();
      setSubmitting(mode);
      const action = mode === "signIn" ? signInWithEmailAndPassword : createUserWithEmailAndPassword;
      await action(auth, email, password);
      // AuthContext picks the new user up and the <Navigate> above redirects.
    } catch (e: unknown) {
      // antd's validation rejection is not an Error and is already shown under each field.
      if (e instanceof Error) setError(toErrorMessage(e));
    } finally {
      setSubmitting(null);
    }
  };

  // `submit` handles its own errors; the catch only keeps the promise from floating.
  const handleSignIn = () => {
    submit("signIn").catch(() => {});
  };
  const handleSignUp = () => {
    submit("signUp").catch(() => {});
  };

  return (
    <div style={wrapperStyle}>
      <Card style={cardStyle}>
        <Typography.Title level={3}>My App</Typography.Title>
        {error && <Alert type="error" message={error} showIcon style={alertStyle} />}
        <Form form={form} layout="vertical" onFinish={handleSignIn}>
          <Form.Item label="Email" name="email" rules={[{ required: true, type: "email" }]}>
            <Input autoComplete="email" />
          </Form.Item>
          <Form.Item label="Password" name="password" rules={[{ required: true, min: 6 }]}>
            <Input.Password autoComplete="current-password" />
          </Form.Item>
          <Space>
            <Button type="primary" htmlType="submit" loading={submitting === "signIn"}>
              Sign in
            </Button>
            <Button onClick={handleSignUp} loading={submitting === "signUp"}>
              Create account
            </Button>
          </Space>
        </Form>
      </Card>
    </div>
  );
};

export { LoginScreen };
