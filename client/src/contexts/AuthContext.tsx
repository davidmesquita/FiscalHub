import React, { createContext, useContext, useState, useCallback } from "react";
import type { User, Company } from "../types";
import api from "../lib/api";

interface AuthState {
  token: string | null;
  user: User | null;
  company: Company | null;
}

interface AuthContextValue extends AuthState {
  login: (email: string, password: string) => Promise<void>;
  logout: () => void;
  isAuthenticated: boolean;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<AuthState>(() => {
    const token = localStorage.getItem("token");
    const raw = localStorage.getItem("auth_user");
    const rawCompany = localStorage.getItem("auth_company");
    return {
      token,
      user: raw ? (JSON.parse(raw) as User) : null,
      company: rawCompany ? (JSON.parse(rawCompany) as Company) : null,
    };
  });

  const login = useCallback(async (email: string, password: string) => {
    const { data } = await api.post<{ token: string; user: User; company: Company }>(
      "/auth/sign_in",
      { email, password }
    );
    localStorage.setItem("token", data.token);
    localStorage.setItem("auth_user", JSON.stringify(data.user));
    localStorage.setItem("auth_company", JSON.stringify(data.company));
    setState({ token: data.token, user: data.user, company: data.company });
  }, []);

  const logout = useCallback(() => {
    localStorage.removeItem("token");
    localStorage.removeItem("auth_user");
    localStorage.removeItem("auth_company");
    setState({ token: null, user: null, company: null });
  }, []);

  return (
    <AuthContext.Provider
      value={{ ...state, login, logout, isAuthenticated: !!state.token }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used within AuthProvider");
  return ctx;
}
