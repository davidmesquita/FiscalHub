class FiscalValidationJob < ApplicationJob
  queue_as :default

  def perform(invoice_id)
    invoice = Invoice.find(invoice_id)
    FiscalValidationService.new(invoice).call
  end
end