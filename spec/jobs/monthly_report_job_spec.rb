require "rails_helper"

RSpec.describe MonthlyReportJob, type: :job do
  describe "#perform" do
    let(:monthly_report) { create(:monthly_report) }

    it "generates the report and sends the mailer" do
      allow(ReportGeneratorService).to receive(:new).and_call_original

      expect do
        described_class.perform_now(monthly_report.id)
      end.to have_enqueued_mail(MonthlyReportMailer, :summary_email)

      expect(ReportGeneratorService).to have_received(:new).with(monthly_report)
    end
  end
end