require "csv"
require "fileutils"

class ReportGeneratorService
  def initialize(monthly_report)
    @monthly_report = monthly_report
  end

  def call
    monthly_report.update!(status: "processing")

    FileUtils.mkdir_p(report_directory)
    csv_path = File.join(report_directory, file_name)

    CSV.open(csv_path, "w") do |csv|
      csv << %w[numero status emitente valor_total valor_em_risco cfop data_emissao]

      invoices.find_each do |invoice|
        csv << [
          invoice.number,
          invoice.status,
          invoice.issuer_name,
          invoice.total_amount,
          invoice.risk_amount,
          invoice.cfop,
          invoice.issued_on
        ]
      end
    end

    monthly_report.update!(
      status: "delivered",
      total_invoices: invoices.count,
      compliant_invoices: invoices.with_status("valid").count,
      total_amount: invoices.sum(:total_amount),
      risk_amount: invoices.sum(:risk_amount),
      report_file_path: csv_path,
      generated_at: Time.current,
      delivered_at: Time.current
    )

    monthly_report
  rescue StandardError
    monthly_report.update!(status: "failed")
    raise
  end

  private

  attr_reader :monthly_report

  def invoices
    @invoices ||= monthly_report.company.invoices.where(issued_on: period_range).order(:issued_on, :id)
  end

  def period_range
    monthly_report.reference_month.beginning_of_month..monthly_report.reference_month.end_of_month
  end

  def report_directory
    Rails.root.join("tmp", "reports", monthly_report.company.slug)
  end

  def file_name
    "monthly-report-#{monthly_report.reference_month.strftime('%Y-%m')}-#{monthly_report.id}.csv"
  end
end