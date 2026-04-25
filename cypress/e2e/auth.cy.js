describe("Login flow", () => {
  const email    = `cypress_${Date.now()}@fiscalhub.test`;
  const password = "Password!123";

  before(() => {
    // Seed: cria empresa + usuário admin via API
    cy.request("POST", "/api/v1/auth/sign_up", {
      company: {
        name:       "Cypress Corp",
        legal_name: "Cypress Corp LTDA",
        cnpj:       `${Date.now()}`.slice(0, 14).padEnd(14, "0"),
        slug:       `cypress-${Date.now()}`
      },
      user: {
        name:                  "Cypress Admin",
        email,
        password,
        password_confirmation: password
      }
    });
  });

  it("redirects unauthenticated users to /login", () => {
    cy.visit("/dashboard");
    cy.url().should("include", "/login");
  });

  it("shows error on wrong credentials", () => {
    cy.visit("/login");
    cy.get('input[type="email"]').type(email);
    cy.get('input[type="password"]').type("wrongpassword");
    cy.get('button[type="submit"]').click();
    cy.contains("E-mail ou senha incorretos").should("be.visible");
  });

  it("logs in successfully and lands on dashboard", () => {
    cy.login(email, password);
    cy.contains("Dashboard").should("be.visible");
    cy.contains("FiscalHub").should("be.visible");
  });

  it("logs out and returns to login", () => {
    cy.login(email, password);
    cy.contains("Sair").click();
    cy.url().should("include", "/login");
  });
});
