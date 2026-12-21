import { QueryClientProvider } from "@tanstack/react-query";
import { App as AntdApp, ConfigProvider } from "antd";
import { BrowserRouter } from "react-router-dom";

import { AuthProvider } from "./context/AuthContext";
import { queryClient } from "./lib/queryClient";
import { AppRoutes } from "./routes/AppRoutes";

const App = () => (
  <ConfigProvider>
    <AntdApp>
      <QueryClientProvider client={queryClient}>
        <AuthProvider>
          <BrowserRouter>
            <AppRoutes />
          </BrowserRouter>
        </AuthProvider>
      </QueryClientProvider>
    </AntdApp>
  </ConfigProvider>
);

export { App };
