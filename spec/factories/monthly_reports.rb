FactoryBot.define do
  factory :monthly_report do
    association :company
    requested_by { association(:user, company: company) }
    reference_month { Date.current.beginning_of_month }
    status { "queued" }
    total_invoices { 0 }
    compliant_invoices { 0 }
    total_amount { 0 }
    risk_amount { 0 }
  end
end