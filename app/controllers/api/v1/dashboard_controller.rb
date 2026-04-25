module Api
  module V1
    class DashboardController < BaseController
      def summary
        summary = DashboardSummaryService.new(current_user.company).call
        render json: { data: summary }
      end
    end
  end
end
