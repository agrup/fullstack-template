import { Navigate, Outlet, useLocation } from "react-router-dom";
import { Spin } from "antd";

import { useAuth } from "../hooks/useAuth";
import { PATHS } from "./paths";

/** Renders the child routes only for a signed-in user; otherwise sends them to the login screen. */
const ProtectedRoute = () => {
  const { user, loading } = useAuth();
  const location = useLocation();

  if (loading) return <Spin fullscreen />;
  if (!user) return <Navigate to={PATHS.login} replace state={{ from: location.pathname }} />;
  return <Outlet />;
};

export { ProtectedRoute };
