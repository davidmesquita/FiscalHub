// Custom Cypress commands

// cy.login(email, password) — logs in via UI and stores the token
Cypress.Commands.add("login", (email, password) => {
  cy.visit("/login");
  cy.get('input[type="email"]').type(email);
  cy.get('input[type="password"]').type(password);
  cy.get('button[type="submit"]').click();
  cy.url().should("include", "/dashboard");
});

// cy.apiLogin(email, password) — logs in via API and sets token in localStorage
Cypress.Commands.add("apiLogin", (email, password) => {
  cy.request("POST", "/api/v1/auth/sign_in", { email, password }).then((res) => {
    window.localStorage.setItem("token", res.body.token);
    window.localStorage.setItem("auth_user", JSON.stringify(res.body.user));
    window.localStorage.setItem("auth_company", JSON.stringify(res.body.company));
  });
});
