require "rails_helper"

RSpec.describe ReportGeneratorService do
  describe "#call" do
    let(:company) { create(:company, slug: "acme") }
    let(:requested_by) { create(:user, company: company) }
    let(:monthly_report) { create(:monthly_report, company: company, requested_by: requested_by, reference_month: Date.new(2026, 4, 1)) }

    before do
      create(:invoice, company: company, created_by: requested_by, status: "valid", total_amount: 1000, risk_amount: 0, issued_on: Date.new(2026, 4, 10))
      create(:invoice, company: company, created_by: requested_by, status: "irregular", total_amount: 500, risk_amount: 500, issued_on: Date.new(2026, 4, 18), number: "NF-2026-2", access_key: "#{'2' * 44}")
      create(:invoice, company: company, created_by: requested_by, status: "pending", total_amount: 700, risk_amount: 70, issued_on: Date.new(2026, 4, 22), number: "NF-2026-3", access_key: "#{'3' * 44}")
      create(:invoice, status: "valid", issued_on: Date.new(2026, 4, 15))
    end

    it "builds a CSV report, persists the aggregates and marks it as delivered" do
      result = described_class.new(monthly_report).call

      expect(result.status).to eq("delivered")
      expect(result.total_invoices).to eq(3)
      expect(result.compliant_invoices).to eq(1)
      expect(result.total_amount.to_d).to eq(2200.to_d)
      expect(result.risk_amount.to_d).to eq(570.to_d)
      expect(result.report_file_path).to be_present
      expect(File.exist?(result.report_file_path)).to be(true)
      expect(File.read(result.report_file_path)).to include("numero,status,emitente,valor_total,valor_em_risco,cfop,data_emissao")
      expect(File.read(result.report_file_path)).to include("NF-2026-2,irregular")
      expect(result.generated_at).to be_present
      expect(result.delivered_at).to be_present
    end
  end
end