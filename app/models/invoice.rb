class Invoice < ApplicationRecord
  STATUSES = %w[pending valid irregular].freeze

  belongs_to :company
  belongs_to :created_by, class_name: "User", inverse_of: :created_invoices

  scope :for_period, ->(from_date, to_date) { where(issued_on: from_date..to_date) }
  scope :with_status, ->(status) { where(status: status) }

  validates :cfop, :issued_on, :issuer_document, :issuer_name, :number, :status, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :number, uniqueness: { scope: :company_id }
  validates :total_amount, numericality: { greater_than: 0 }
  validates :risk_amount, numericality: { greater_than_or_equal_to: 0 }

  after_create_commit :enqueue_fiscal_validation

  def valid_status?
    status == "valid"
  end

  def irregular_status?
    status == "irregular"
  end

  private

  def enqueue_fiscal_validation
    FiscalValidationJob.set(wait: 3.seconds).perform_later(id)
  end
end