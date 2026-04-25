describe("Dashboard flow", () => {
  const email    = `dash_${Date.now()}@fiscalhub.test`;
  const password = "Password!123";
  let token = "";

  before(() => {
    cy.request("POST", "/api/v1/auth/sign_up", {
      company: {
        name:       "Dash Corp",
        legal_name: "Dash Corp LTDA",
        cnpj:       `${Date.now()}`.slice(0, 14).padEnd(14, "0"),
        slug:       `dash-${Date.now()}`
      },
      user: {
        name:                  "Dash Admin",
        email,
        password,
        password_confirmation: password
      }
    }).then((res) => {
      token = res.body.token;
    });
  });

  beforeEach(() => {
    cy.apiLogin(email, password);
    cy.visit("/dashboard");
  });

  it("shows KPI cards", () => {
    cy.contains("Total de NFs").should("be.visible");
    cy.contains("Valor Total").should("be.visible");
    cy.contains("Valor em Risco").should("be.visible");
  });

  it("shows the distribution chart section", () => {
    cy.contains("Distribuição por Status").should("be.visible");
  });

  it("shows the monthly bar chart section", () => {
    cy.contains("Valor Emitido").should("be.visible");
  });

  it("navigation links work between pages", () => {
    cy.contains("Notas Fiscais").click();
    cy.url().should("include", "/invoices");
    cy.contains("Dashboard").click();
    cy.url().should("include", "/dashboard");
  });
});
