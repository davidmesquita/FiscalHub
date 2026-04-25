require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/sign_up" do
    let(:params) do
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

    it "creates the tenant admin and returns a JWT" do
      post "/api/v1/auth/sign_up", params: params

      expect(response).to have_http_status(:created)
      expect(response.parsed_body["token"]).to be_present
      expect(response.parsed_body.dig("company", "slug")).to eq("fiscalhub")
      expect(response.parsed_body.dig("user", "role")).to eq("admin")
    end
  end

  describe "POST /api/v1/auth/sign_in" do
    let!(:user) { create(:user, email: "admin@fiscalhub.test", password: "Password!123", password_confirmation: "Password!123") }

    it "authenticates and returns a JWT" do
      post "/api/v1/auth/sign_in", params: { email: user.email, password: "Password!123" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["token"]).to be_present
      expect(response.parsed_body.dig("user", "email")).to eq(user.email)
    end
  end
end