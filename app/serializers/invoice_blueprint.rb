class InvoiceBlueprint < Blueprinter::Base
  identifier :id

  fields :company_id,
         :created_by_id,
         :number,
         :issuer_name,
         :issuer_document,
         :total_amount,
         :risk_amount,
         :cfop,
         :issued_on,
         :status,
         :access_key,
         :validation_message,
         :validated_at,
         :created_at,
         :updated_at
end