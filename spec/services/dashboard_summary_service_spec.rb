require "rails_helper"

RSpec.describe DashboardSummaryService do
  let(:company) { create(:company) }
  let(:user)    { create(:user, company: company) }

  subject(:result) { described_class.new(company).call }

  context "with no invoices" do
    it "returns zero kpis" do
      expect(result[:kpis][:total_invoices]).to eq(0)
      expect(result[:kpis][:compliance_rate]).to eq(0.0)
      expect(result[:kpis][:total_amount]).to eq(0.0)
    end

    it "returns empty collections" do
      expect(result[:status_distribution]).to be_empty
      expect(result[:monthly_trend]).to be_empty
      expect(result[:top_irregular_issuers]).to be_empty
    end
  end

  context "with invoices in multiple statuses" do
    before do
      create(:invoice, company: company, created_by: user, status: "valid",
             total_amount: 1000, risk_amount: 0, issued_on: Date.current)
      create(:invoice, company: company, created_by: user, status: "valid",
             total_amount: 2000, risk_amount: 0, issued_on: Date.current)
      create(:invoice, company: company, created_by: user, status: "irregular",
             total_amount: 500, risk_amount: 500, issued_on: Date.current,
             issuer_name: "Fornecedor Ruim")
      create(:invoice, company: company, created_by: user, status: "pending",
             total_amount: 300, risk_amount: 0, issued_on: Date.current)
    end

    it "calculates compliance_rate correctly" do
      expect(result[:kpis][:compliance_rate]).to eq(50.0) # 2 valid out of 4
    end

    it "sums total_amount" do
      expect(result[:kpis][:total_amount]).to eq(3800.0)
    end

    it "includes all three statuses in distribution" do
      statuses = result[:status_distribution].map { |d| d[:status] }
      expect(statuses).to match_array(%w[valid irregular pending])
    end

    it "includes monthly trend for current month" do
      expect(result[:monthly_trend].size).to be >= 1
      current = result[:monthly_trend].last
      expect(current[:total]).to eq(4)
    end

    it "lists top irregular issuers" do
      expect(result[:top_irregular_issuers].first).to include(
        issuer_name: "Fornecedor Ruim",
        irregular_count: 1
      )
    end
  end
end
