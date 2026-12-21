import { Button, Layout, Space, Typography } from "antd";
import { Outlet } from "react-router-dom";

import { useAuth } from "../../hooks/useAuth";

const { Header, Content } = Layout;

const layoutStyle = { minHeight: "100vh" };
const headerStyle = { display: "flex", alignItems: "center", justifyContent: "space-between" };
const titleStyle = { color: "#fff", margin: 0 };
const emailStyle = { color: "rgba(255, 255, 255, 0.85)" };
const contentStyle = { padding: 24 };

const AppLayout = () => {
  const { user, signOut } = useAuth();

  const handleSignOut = () => {
    signOut().catch(() => {
      // Firebase sign-out only fails offline; nothing useful to show the user.
    });
  };

  return (
    <Layout style={layoutStyle}>
      <Header style={headerStyle}>
        <Typography.Title level={4} style={titleStyle}>
          My App
        </Typography.Title>
        <Space>
          <Typography.Text style={emailStyle}>{user?.email}</Typography.Text>
          <Button onClick={handleSignOut}>Sign out</Button>
        </Space>
      </Header>
      <Content style={contentStyle}>
        <Outlet />
      </Content>
    </Layout>
  );
};

export { AppLayout };
