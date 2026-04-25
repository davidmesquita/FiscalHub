require "rails_helper"

RSpec.describe "Api::V1::Dashboard", type: :request do
  let(:company) { create(:company) }
  let(:user)    { create(:user, company: company) }
  let(:token)   { Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  describe "GET /api/v1/dashboard/summary" do
    before do
      create(:invoice, company: company, created_by: user, status: "valid",
             total_amount: 1500, risk_amount: 0)
      create(:invoice, company: company, created_by: user, status: "irregular",
             total_amount: 500, risk_amount: 500)
    end

    it "returns kpis, distribution, trend and top issuers" do
      get "/api/v1/dashboard/summary", headers: headers

      expect(response).to have_http_status(:ok)
      data = response.parsed_body["data"]

      expect(data["kpis"]["total_invoices"]).to eq(2)
      expect(data["kpis"]["compliance_rate"]).to eq(50.0)
      expect(data["status_distribution"]).to be_an(Array)
      expect(data["monthly_trend"]).to be_an(Array)
      expect(data["top_irregular_issuers"]).to be_an(Array)
    end

    it "returns 401 without token" do
      get "/api/v1/dashboard/summary"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
