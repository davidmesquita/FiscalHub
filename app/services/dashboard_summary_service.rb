# Aggregates compliance metrics for the company dashboard.
#
# Usage:
#   DashboardSummaryService.new(company).call
#   # => { kpis:, status_distribution:, monthly_trend:, top_irregular_issuers: }
class DashboardSummaryService
  def initialize(company)
    @company = company
  end

  def call
    invoices = @company.invoices

    {
      kpis:                    build_kpis(invoices),
      status_distribution:     status_distribution(invoices),
      monthly_trend:           monthly_trend(invoices),
      top_irregular_issuers:   top_irregular_issuers
    }
  end

  private

  def build_kpis(invoices)
    total_amount = invoices.sum(:total_amount).to_f
    risk_amount  = invoices.sum(:risk_amount).to_f
    valid_count  = invoices.with_status("valid").count
    total        = invoices.count

    {
      total_invoices:    total,
      valid_invoices:    valid_count,
      compliance_rate:   total.positive? ? (valid_count.to_f / total * 100).round(1) : 0.0,
      total_amount:      total_amount.round(2),
      risk_amount:       risk_amount.round(2),
      risk_rate:         total_amount.positive? ? (risk_amount / total_amount * 100).round(1) : 0.0
    }
  end

  def status_distribution(invoices)
    invoices
      .group(:status)
      .count
      .map { |status, count| { status: status, count: count } }
  end

  def monthly_trend(invoices)
    invoices
      .where("issued_on >= ?", 6.months.ago.beginning_of_month)
      .group(Arel.sql("DATE_TRUNC('month', issued_on)"))
      .pluck(
        Arel.sql("TO_CHAR(DATE_TRUNC('month', issued_on), 'YYYY-MM')"),
        Arel.sql("COUNT(*)"),
        Arel.sql("SUM(CASE WHEN status = 'valid' THEN 1 ELSE 0 END)"),
        Arel.sql("SUM(total_amount)")
      )
      .map do |month, total, valid, amount|
        compliance = total.positive? ? (valid.to_f / total * 100).round(1) : 0.0
        {
          month:          month,
          total:          total,
          valid:          valid,
          compliance_pct: compliance,
          total_amount:   amount.to_f.round(2)
        }
      end
      .sort_by { |r| r[:month] }
  end

  def top_irregular_issuers
    @company.invoices
      .with_status("irregular")
      .group(:issuer_name)
      .order(Arel.sql("COUNT(*) DESC"))
      .limit(5)
      .count
      .map { |issuer, count| { issuer_name: issuer, irregular_count: count } }
  end
end
