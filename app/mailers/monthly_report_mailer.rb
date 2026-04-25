class MonthlyReportMailer < ApplicationMailer
  def summary_email(monthly_report)
    @monthly_report = monthly_report
    attachments[attachment_name] = File.read(monthly_report.report_file_path) if monthly_report.report_file_path.present?

    mail(
      to: monthly_report.requested_by.email,
      subject: "FiscalHub | Relatorio mensal #{monthly_report.reference_month.strftime('%m/%Y')}"
    )
  end

  private

  def attachment_name
    File.basename(@monthly_report.report_file_path)
  end
end