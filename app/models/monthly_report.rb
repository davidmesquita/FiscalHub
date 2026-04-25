class MonthlyReport < ApplicationRecord
  STATUSES = %w[queued processing delivered failed].freeze

  belongs_to :company
  belongs_to :requested_by, class_name: "User", inverse_of: :requested_reports

  validates :reference_month, :status, presence: true
  validates :status, inclusion: { in: STATUSES }
end