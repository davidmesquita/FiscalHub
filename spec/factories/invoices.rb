FactoryBot.define do
  factory :invoice do
    association :company
    created_by { association(:user, company: company) }
    sequence(:number) { |n| "NF-#{1000 + n}" }
    issuer_name { "Fornecedor ABC" }
    issuer_document { "12345678000190" }
    total_amount { 1500.25 }
    risk_amount { 0 }
    cfop { "5102" }
    issued_on { Date.current }
    status { "pending" }
    access_key { SecureRandom.hex(22) }
    xml_payload { "<NFe><infNFe><ide><cNF>123</cNF></ide></infNFe></NFe>" }
    metadata { {} }
  end
end