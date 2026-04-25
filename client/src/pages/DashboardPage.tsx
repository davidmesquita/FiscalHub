import { useQuery } from "@tanstack/react-query";
import {
  PieChart,
  Pie,
  Cell,
  BarChart,
  Bar,
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  Legend,
} from "recharts";
import api from "../lib/api";
import { useAuth } from "../contexts/AuthContext";
import styles from "./DashboardPage.module.css";

const STATUS_COLORS: Record<string, string> = {
  valid:     "#16a34a",
  pending:   "#d97706",
  irregular: "#dc2626",
};

const STATUS_LABELS: Record<string, string> = {
  valid:     "Válidas",
  pending:   "Pendentes",
  irregular: "Irregulares",
};

interface Kpis {
  total_invoices: number;
  valid_invoices: number;
  compliance_rate: number;
  total_amount: number;
  risk_amount: number;
  risk_rate: number;
}

interface StatusDist { status: string; count: number }
interface MonthTrend { month: string; total: number; valid: number; compliance_pct: number; total_amount: number }
interface TopIssuer  { issuer_name: string; irregular_count: number }

interface SummaryData {
  kpis: Kpis;
  status_distribution: StatusDist[];
  monthly_trend: MonthTrend[];
  top_irregular_issuers: TopIssuer[];
}

export default function DashboardPage() {
  const { company } = useAuth();

  const { data, isLoading } = useQuery({
    queryKey: ["dashboard-summary"],
    queryFn: async () => {
      const res = await api.get<{ data: SummaryData }>("/dashboard/summary");
      return res.data.data;
    },
  });

  if (isLoading) return <p className={styles.loading}>Carregando…</p>;
  if (!data)     return null;

  const { kpis, status_distribution, monthly_trend, top_irregular_issuers } = data;

  const pieData = status_distribution.map((d) => ({
    name:  STATUS_LABELS[d.status] ?? d.status,
    value: d.count,
    color: STATUS_COLORS[d.status] ?? "#94a3b8",
  }));

  const fmt = (v: number) =>
    v.toLocaleString("pt-BR", { style: "currency", currency: "BRL" });

  return (
    <div>
      <h1 className={styles.pageTitle}>Dashboard — {company?.name}</h1>

      {/* KPIs */}
      <div className={styles.kpis}>
        <div className={styles.kpiCard}>
          <span className={styles.kpiLabel}>Total de NFs</span>
          <span className={styles.kpiValue}>{kpis.total_invoices}</span>
        </div>
        <div className={styles.kpiCard}>
          <span className={styles.kpiLabel}>Conformidade</span>
          <span className={`${styles.kpiValue} ${kpis.compliance_rate >= 70 ? styles.good : styles.risk}`}>
            {kpis.compliance_rate}%
          </span>
        </div>
        <div className={styles.kpiCard}>
          <span className={styles.kpiLabel}>Valor Total</span>
          <span className={styles.kpiValue}>{fmt(kpis.total_amount)}</span>
        </div>
        <div className={styles.kpiCard}>
          <span className={styles.kpiLabel}>Valor em Risco</span>
          <span className={`${styles.kpiValue} ${styles.risk}`}>
            {fmt(kpis.risk_amount)}
          </span>
        </div>
        <div className={styles.kpiCard}>
          <span className={styles.kpiLabel}>% em Risco</span>
          <span className={`${styles.kpiValue} ${kpis.risk_rate > 0 ? styles.risk : ""}`}>
            {kpis.risk_rate}%
          </span>
        </div>
      </div>

      {/* Charts row 1 */}
      <div className={styles.charts}>
        <div className={styles.chartCard}>
          <h2 className={styles.chartTitle}>Distribuição por Status</h2>
          {pieData.length === 0 ? (
            <p className={styles.empty}>Sem dados</p>
          ) : (
            <ResponsiveContainer width="100%" height={260}>
              <PieChart>
                <Pie dataKey="value" nameKey="name" data={pieData}
                     cx="50%" cy="50%" outerRadius={90}
                     label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}>
                  {pieData.map((entry, i) => (
                    <Cell key={i} fill={entry.color} />
                  ))}
                </Pie>
                <Tooltip formatter={(v: number) => `${v} NFs`} />
              </PieChart>
            </ResponsiveContainer>
          )}
        </div>

        <div className={styles.chartCard}>
          <h2 className={styles.chartTitle}>% Conformidade por Mês</h2>
          {monthly_trend.length === 0 ? (
            <p className={styles.empty}>Sem dados</p>
          ) : (
            <ResponsiveContainer width="100%" height={260}>
              <LineChart data={monthly_trend}>
                <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                <XAxis dataKey="month" tick={{ fontSize: 11 }} />
                <YAxis domain={[0, 100]} unit="%" tick={{ fontSize: 11 }} />
                <Tooltip formatter={(v: number) => `${v}%`} />
                <Legend />
                <Line type="monotone" dataKey="compliance_pct" name="Conformidade (%)"
                      stroke="#2563eb" strokeWidth={2} dot={{ r: 4 }} />
              </LineChart>
            </ResponsiveContainer>
          )}
        </div>
      </div>

      {/* Charts row 2 */}
      <div className={styles.charts} style={{ marginTop: "1.5rem" }}>
        <div className={styles.chartCard}>
          <h2 className={styles.chartTitle}>Valor Emitido (últimos 6 meses)</h2>
          {monthly_trend.length === 0 ? (
            <p className={styles.empty}>Sem dados</p>
          ) : (
            <ResponsiveContainer width="100%" height={260}>
              <BarChart data={monthly_trend}>
                <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                <XAxis dataKey="month" tick={{ fontSize: 11 }} />
                <YAxis tick={{ fontSize: 11 }}
                       tickFormatter={(v) => `R$${(v / 1000).toFixed(0)}k`} />
                <Tooltip formatter={(v: number) => fmt(v)} labelStyle={{ fontWeight: 600 }} />
                <Legend />
                <Bar dataKey="total_amount" name="Valor (R$)"
                     fill="#2563eb" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          )}
        </div>

        <div className={styles.chartCard}>
          <h2 className={styles.chartTitle}>Top 5 Emitentes Irregulares</h2>
          {top_irregular_issuers.length === 0 ? (
            <p className={styles.empty}>Nenhuma irregularidade</p>
          ) : (
            <ResponsiveContainer width="100%" height={260}>
              <BarChart data={top_irregular_issuers} layout="vertical">
                <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                <XAxis type="number" allowDecimals={false} tick={{ fontSize: 11 }} />
                <YAxis type="category" dataKey="issuer_name" width={130}
                       tick={{ fontSize: 11 }} />
                <Tooltip formatter={(v: number) => `${v} NFs`} />
                <Bar dataKey="irregular_count" name="Irregulares"
                     fill="#dc2626" radius={[0, 4, 4, 0]} />
              </BarChart>
            </ResponsiveContainer>
          )}
        </div>
      </div>
    </div>
  );
}

