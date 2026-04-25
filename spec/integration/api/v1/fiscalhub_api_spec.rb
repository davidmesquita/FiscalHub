require "swagger_helper"

RSpec.describe "FiscalHub API", type: :request do
  path "/api/v1/auth/sign_up" do
    post "Cria a empresa e o usuario administrador" do
      tags "Auth"
      consumes "application/json"
      produces "application/json"
      parameter name: :payload, in: :body, schema: { "$ref" => "#/components/schemas/auth_sign_up" }

      response "201", "tenant criado" do
        let(:payload) do
          {
            company: {
              name: "FiscalHub",
              legal_name: "FiscalHub Tecnologia LTDA",
              cnpj: "12345678000190",
              slug: "fiscalhub"
            },
            user: {
              name: "Admin Fiscal",
              email: "admin@fiscalhub.test",
              password: "Password!123",
              password_confirmation: "Password!123"
            }
          }
        end

        run_test!
      end
    end
  end

  path "/api/v1/auth/sign_in" do
    post "Autentica o usuario e retorna JWT" do
      tags "Auth"
      consumes "application/json"
      produces "application/json"
      parameter name: :payload, in: :body, schema: { "$ref" => "#/components/schemas/auth_sign_in" }

      response "200", "login efetuado" do
        let!(:user) { create(:user, email: "login@fiscalhub.test", password: "Password!123", password_confirmation: "Password!123") }
        let(:payload) { { email: user.email, password: "Password!123" } }

        run_test!
      end
    end
  end

  path "/api/v1/invoices" do
    get "Lista notas fiscais do tenant" do
      tags "Invoices"
      produces "application/json"
      security [bearerAuth: []]
      parameter name: :Authorization, in: :header, type: :string, required: true
      parameter name: :status, in: :query, type: :string, required: false

      response "200", "lista retornada" do
        let(:company) { create(:company) }
        let(:user) { create(:user, company: company) }
        let(:Authorization) { "Bearer #{Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first}" }
        let!(:invoice) { create(:invoice, company: company, created_by: user, status: "valid") }
        let(:status) { "valid" }

        run_test!
      end
    end

    post "Cria uma nota fiscal" do
      tags "Invoices"
      consumes "application/json"
      produces "application/json"
      security [bearerAuth: []]
      parameter name: :Authorization, in: :header, type: :string, required: true
      parameter name: :payload, in: :body, schema: { "$ref" => "#/components/schemas/invoice_input" }

      response "201", "nota criada" do
        let(:company) { create(:company) }
        let(:user) { create(:user, company: company) }
        let(:Authorization) { "Bearer #{Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first}" }
        let(:payload) do
          {
            invoice: {
              number: "NF-9000",
              issuer_name: "Fornecedor XPTO",
              issuer_document: "12345678000190",
              total_amount: 999.9,
              cfop: "5102",
              issued_on: Date.current,
              xml_payload: "<xml></xml>",
              access_key: "#{'9' * 44}"
            }
          }
        end

        run_test!
      end
    end
  end
end