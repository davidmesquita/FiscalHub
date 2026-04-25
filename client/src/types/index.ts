export interface Company {
  id: number;
  name: string;
  legal_name: string;
  cnpj: string;
  slug: string;
  active: boolean;
}

export interface User {
  id: number;
  name: string;
  email: string;
  role: "admin" | "auditor" | "viewer";
  company_id: number;
}

export interface Invoice {
  id: number;
  company_id: number;
  number: string;
  issuer_name: string;
  issuer_document: string;
  total_amount: string;
  risk_amount: string;
  cfop: string;
  issued_on: string;
  status: "pending" | "valid" | "irregular";
  access_key: string | null;
  validation_message: string | null;
  validated_at: string | null;
  created_at: string;
}

export interface PaginatedResponse<T> {
  data: T[];
  meta: {
    current_page: number;
    total_pages: number;
    total_count: number;
  };
}

export interface AuthResponse {
  token: string;
  user: User;
  company: Company;
}
