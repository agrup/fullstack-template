import { useEffect, useState } from "react";
import { onAuthStateChanged, signOut as firebaseSignOut } from "firebase/auth";
import type { User } from "firebase/auth";
import type { ReactNode } from "react";

import { auth } from "../lib/firebase";
import { queryClient } from "../lib/queryClient";
import { AuthContext } from "./auth-context";

interface AuthProviderProps {
  children: ReactNode;
}

const AuthProvider = ({ children }: AuthProviderProps) => {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(
    () =>
      onAuthStateChanged(auth, (nextUser) => {
        setUser(nextUser);
        setLoading(false);
      }),
    [],
  );

  const signOut = async () => {
    await firebaseSignOut(auth);
    // Cached data belongs to the previous user.
    queryClient.clear();
  };

  return <AuthContext.Provider value={{ user, loading, signOut }}>{children}</AuthContext.Provider>;
};

export { AuthProvider };
