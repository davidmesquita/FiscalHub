import { useState, useRef } from "react";
import { useQuery } from "@tanstack/react-query";
import api from "../lib/api";
import type { Invoice, PaginatedResponse } from "../types";
import styles from "./InvoicesPage.module.css";

type StatusFilter = "" | "pending" | "valid" | "irregular";

const STATUS_LABELS: Record<string, string> = {
  pending: "Pendente",
  valid: "Válida",
  irregular: "Irregular",
};

const STATUS_COLORS: Record<string, string> = {
  pending: styles.statusPending,
  valid: styles.statusValid,
  irregular: styles.statusIrregular,
};

export default function InvoicesPage() {
  const [status, setStatus] = useState<StatusFilter>("");
  const [page, setPage] = useState(1);
  const [uploading, setUploading] = useState(false);
  const [uploadError, setUploadError] = useState<string | null>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);

  const { data, isLoading, refetch } = useQuery({
    queryKey: ["invoices", status, page],
    queryFn: async () => {
      const params: Record<string, string | number> = { page, per_page: 20 };
      if (status) params.status = status;
      const res = await api.get<PaginatedResponse<Invoice>>("/invoices", { params });
      return res.data;
    },
  });

  async function handleXmlUpload(file: File) {
    setUploading(true);
    setUploadError(null);
    const form = new FormData();
    form.append("xml_file", file);
    try {
      await api.post("/invoices/import_xml", form, {
        headers: { "Content-Type": "multipart/form-data" },
      });
      refetch();
    } catch (err: unknown) {
      const msg =
        (err as { response?: { data?: { error?: string } } })?.response?.data
          ?.error ?? "Falha ao importar XML.";
      setUploadError(msg);
    } finally {
      setUploading(false);
    }
  }

  const invoices = data?.data ?? [];
  const meta = data?.meta;

  return (
    <div>
      <div className={styles.topBar}>
        <h1 className={styles.pageTitle}>Notas Fiscais</h1>

        <div className={styles.actions}>
          <select
            value={status}
            onChange={(e) => {
              setStatus(e.target.value as StatusFilter);
              setPage(1);
            }}
            className={styles.select}
          >
            <option value="">Todos os status</option>
            <option value="pending">Pendente</option>
            <option value="valid">Válida</option>
            <option value="irregular">Irregular</option>
          </select>

          <input
            ref={fileInputRef}
            type="file"
            accept=".xml,application/xml,text/xml"
            hidden
            onChange={(e) => {
              const file = e.target.files?.[0];
              if (file) handleXmlUpload(file);
              e.target.value = "";
            }}
          />
          <button
            className={styles.importBtn}
            disabled={uploading}
            onClick={() => fileInputRef.current?.click()}
          >
            {uploading ? "Importando…" : "Importar XML"}
          </button>
        </div>
      </div>

      {uploadError && (
        <div className={styles.errorBanner}>{uploadError}</div>
      )}

      <div className={styles.tableWrapper}>
        {isLoading ? (
          <p className={styles.loading}>Carregando…</p>
        ) : invoices.length === 0 ? (
          <p className={styles.empty}>Nenhuma nota fiscal encontrada.</p>
        ) : (
          <table className={styles.table}>
            <thead>
              <tr>
                <th>Número</th>
                <th>Emitente</th>
                <th>CFOP</th>
                <th>Emissão</th>
                <th>Valor</th>
                <th>Risco</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              {invoices.map((inv) => (
                <tr key={inv.id}>
                  <td className={styles.mono}>{inv.number}</td>
                  <td>{inv.issuer_name}</td>
                  <td className={styles.mono}>{inv.cfop}</td>
                  <td>{new Date(inv.issued_on).toLocaleDateString("pt-BR")}</td>
                  <td className={styles.amount}>
                    {Number(inv.total_amount).toLocaleString("pt-BR", {
                      style: "currency",
                      currency: "BRL",
                    })}
                  </td>
                  <td className={styles.amount}>
                    {Number(inv.risk_amount).toLocaleString("pt-BR", {
                      style: "currency",
                      currency: "BRL",
                    })}
                  </td>
                  <td>
                    <span
                      className={`${styles.badge} ${STATUS_COLORS[inv.status] ?? ""}`}
                    >
                      {STATUS_LABELS[inv.status] ?? inv.status}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>

      {meta && meta.total_pages > 1 && (
        <div className={styles.pagination}>
          <button
            disabled={page <= 1}
            onClick={() => setPage((p) => p - 1)}
            className={styles.pageBtn}
          >
            ← Anterior
          </button>
          <span className={styles.pageInfo}>
            {page} / {meta.total_pages}
          </span>
          <button
            disabled={page >= meta.total_pages}
            onClick={() => setPage((p) => p + 1)}
            className={styles.pageBtn}
          >
            Próxima →
          </button>
        </div>
      )}
    </div>
  );
}
