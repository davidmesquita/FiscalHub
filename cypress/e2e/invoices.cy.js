describe("Invoices flow", () => {
  const email    = `inv_${Date.now()}@fiscalhub.test`;
  const password = "Password!123";

  before(() => {
    cy.request("POST", "/api/v1/auth/sign_up", {
      company: {
        name:       "Invoice Corp",
        legal_name: "Invoice Corp LTDA",
        cnpj:       `${Date.now()}`.slice(0, 14).padEnd(14, "0"),
        slug:       `invoice-${Date.now()}`
      },
      user: {
        name:                  "Invoice Admin",
        email,
        password,
        password_confirmation: password
      }
    });
  });

  beforeEach(() => {
    cy.apiLogin(email, password);
    cy.visit("/invoices");
  });

  it("shows empty state when no invoices exist", () => {
    cy.contains("Nenhuma nota fiscal encontrada").should("be.visible");
  });

  it("filters by status dropdown without crashing", () => {
    cy.get("select").select("Válida");
    cy.contains("Nenhuma nota fiscal encontrada").should("be.visible");
  });

  it("shows the import XML button", () => {
    cy.contains("Importar XML").should("be.visible");
  });
});
