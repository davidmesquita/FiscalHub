module Api
  module V1
    class MonthlyReportsController < BaseController
      def index
        reports = current_user.company.monthly_reports.order(reference_month: :desc)
        render json: {
          data: reports.map { |r| serialize_report(r) }
        }
      end

      def create
        reference_month = Date.parse(params.require(:reference_month))
        report = current_user.company.monthly_reports.create!(
          requested_by:    current_user,
          reference_month: reference_month.beginning_of_month,
          status:          "queued"
        )
        MonthlyReportJob.perform_later(report.id)
        render json: { data: serialize_report(report) }, status: :accepted
      rescue ActionController::ParameterMissing, Date::Error => e
        render json: { error: e.message }, status: :unprocessable_entity
      rescue ActiveRecord::RecordNotUnique
        render json: { error: "Relatório para este mês já existe." }, status: :conflict
      end

      private

      def serialize_report(report)
        {
          id:               report.id,
          reference_month:  report.reference_month,
          status:           report.status,
          total_invoices:   report.total_invoices,
          compliant_invoices: report.compliant_invoices,
          total_amount:     report.total_amount,
          risk_amount:      report.risk_amount,
          generated_at:     report.generated_at,
          delivered_at:     report.delivered_at
        }
      end
    end
  end
end
