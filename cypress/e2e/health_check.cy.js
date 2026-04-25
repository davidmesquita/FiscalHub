describe("FiscalHub health check", () => {
  it("responds successfully on the Rails health endpoint", () => {
    cy.request("/up").then((response) => {
      expect(response.status).to.eq(200);
    });
  });
});