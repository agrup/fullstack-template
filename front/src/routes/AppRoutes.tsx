import { Navigate, Route, Routes } from "react-router-dom";

import { AppLayout } from "../components/app-layout";
import { ItemsScreen } from "../screens/items";
import { LoginScreen } from "../screens/login";
import { PATHS } from "./paths";
import { ProtectedRoute } from "./ProtectedRoute";

const AppRoutes = () => (
  <Routes>
    <Route path={PATHS.login} element={<LoginScreen />} />
    <Route element={<ProtectedRoute />}>
      <Route element={<AppLayout />}>
        <Route path={PATHS.items} element={<ItemsScreen />} />
      </Route>
    </Route>
    <Route path="*" element={<Navigate to={PATHS.items} replace />} />
  </Routes>
);

export { AppRoutes };
