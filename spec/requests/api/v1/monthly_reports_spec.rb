require "rails_helper"

RSpec.describe "Api::V1::MonthlyReports", type: :request do
  let(:company) { create(:company) }
  let(:user)    { create(:user, company: company, role: :admin) }
  let(:token)   { Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first }
  let(:headers) { { "Authorization" => "Bearer #{token}", "Content-Type" => "application/json" } }

  describe "POST /api/v1/monthly_reports" do
    it "creates a report and enqueues the job" do
      expect {
        post "/api/v1/monthly_reports",
             params: { reference_month: "2026-03-01" }.to_json,
             headers: headers
      }.to have_enqueued_job(MonthlyReportJob)

      expect(response).to have_http_status(:accepted)
      expect(response.parsed_body.dig("data", "status")).to eq("queued")
    end

    it "returns 409 when report for the month already exists" do
      create(:monthly_report, company: company, requested_by: user,
             reference_month: Date.new(2026, 2, 1))

      post "/api/v1/monthly_reports",
           params: { reference_month: "2026-02-01" }.to_json,
           headers: headers

      expect(response).to have_http_status(:conflict)
    end

    it "returns 422 without reference_month" do
      post "/api/v1/monthly_reports", params: {}.to_json, headers: headers
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /api/v1/monthly_reports" do
    before { create(:monthly_report, company: company, requested_by: user) }

    it "lists reports for the current tenant" do
      get "/api/v1/monthly_reports", headers: headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["data"].size).to eq(1)
    end
  end
end
