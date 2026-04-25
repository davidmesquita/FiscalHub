class MonthlyReportJob < ApplicationJob
  queue_as :mailers

  def perform(monthly_report_id)
    monthly_report = MonthlyReport.find(monthly_report_id)
    generated_report = ReportGeneratorService.new(monthly_report).call

    MonthlyReportMailer.summary_email(generated_report).deliver_later
  end
end