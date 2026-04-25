FactoryBot.define do
  factory :company do
    sequence(:name) { |n| "FiscalHub #{n}" }
    sequence(:legal_name) { |n| "FiscalHub Tecnologia #{n} LTDA" }
    sequence(:cnpj) { |n| format("%014d", n) }
    sequence(:slug) { |n| "fiscalhub-#{n}" }
    active { true }
  end
end