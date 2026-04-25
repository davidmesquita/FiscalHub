require "rails_helper"

RSpec.describe "Api::V1::Invoices", type: :request do
  let(:company) { create(:company) }
  let(:user) { create(:user, company: company, role: role) }
  let(:role) { :admin }
  let(:token) { Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first }
  let(:headers) do
    {
      "Authorization" => "Bearer #{token}",
      "Content-Type" => "application/json"
    }
  end

  describe "GET /api/v1/invoices" do
    let!(:valid_invoice) { create(:invoice, company: company, created_by: user, status: "valid") }
    let!(:pending_invoice) { create(:invoice, company: company, created_by: user, status: "pending") }
    let!(:other_company_invoice) { create(:invoice, status: "valid") }

    it "returns only the tenant invoices filtered by status" do
      get "/api/v1/invoices", params: { status: "valid" }, headers: headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.fetch("data").size).to eq(1)
      expect(response.parsed_body.dig("data", 0, "id")).to eq(valid_invoice.id)
      expect(response.parsed_body.dig("meta", "current_page")).to eq(1)
      expect(response.parsed_body.dig("meta", "total_count")).to eq(1)
      expect(response.body).not_to include(other_company_invoice.number)
    end
  end

  describe "POST /api/v1/invoices" do
    let(:payload) do
      {
        invoice: {
          number: "NF-5000",
          issuer_name: "Fornecedor XPTO",
          issuer_document: "12345678000190",
          total_amount: 1900.0,
          cfop: "5102",
          issued_on: Date.current,
          xml_payload: "<xml></xml>",
          access_key: "#{'1' * 44}"
        }
      }
    end

    it "creates the invoice for the current tenant and enqueues validation" do
      expect do
        post "/api/v1/invoices", params: payload.to_json, headers: headers
      end.to have_enqueued_job(FiscalValidationJob)

      expect(response).to have_http_status(:created)
      expect(response.parsed_body.dig("data", "status")).to eq("pending")
      expect(response.parsed_body.dig("data", "company_id")).to eq(company.id)
    end
  end

  describe "GET /api/v1/invoices/:id" do
    let!(:invoice) { create(:invoice, company: company, created_by: user) }

    context "when the user is a viewer" do
      let(:role) { :viewer }

      it "allows read access" do
        get "/api/v1/invoices/#{invoice.id}", headers: headers

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body.dig("data", "id")).to eq(invoice.id)
      end
    end
  end

  describe "PATCH /api/v1/invoices/:id" do
    let!(:invoice) { create(:invoice, company: company, created_by: user) }

    it "updates the invoice and returns it" do
      patch "/api/v1/invoices/#{invoice.id}",
            params: { invoice: { issuer_name: "Novo Fornecedor" } }.to_json,
            headers: headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.dig("data", "issuer_name")).to eq("Novo Fornecedor")
    end

    it "returns unprocessable_entity when update is invalid" do
      patch "/api/v1/invoices/#{invoice.id}",
            params: { invoice: { issuer_name: "" } }.to_json,
            headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.parsed_body).to have_key("errors")
    end
  end

  describe "DELETE /api/v1/invoices/:id" do
    let!(:invoice) { create(:invoice, company: company, created_by: user) }

    context "when the user is a viewer" do
      let(:role) { :viewer }

      it "forbids destructive access" do
        delete "/api/v1/invoices/#{invoice.id}", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when the user is an admin" do
      it "destroys the invoice and returns no_content" do
        delete "/api/v1/invoices/#{invoice.id}", headers: headers

        expect(response).to have_http_status(:no_content)
        expect(Invoice.find_by(id: invoice.id)).to be_nil
      end
    end
  end

  describe "authentication" do
    it "returns unauthorized without a token" do
      get "/api/v1/invoices"

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/invoices with invalid params" do
    it "returns unprocessable_entity" do
      post "/api/v1/invoices",
           params: { invoice: { number: "" } }.to_json,
           headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.parsed_body).to have_key("errors")
    end
  end

  describe "GET /api/v1/invoices/:id not found" do
    it "returns not_found for a missing invoice" do
      get "/api/v1/invoices/999999", headers: headers

      expect(response).to have_http_status(:not_found)
    end
  end
end