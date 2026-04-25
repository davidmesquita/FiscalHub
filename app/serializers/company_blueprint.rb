class CompanyBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :legal_name, :cnpj, :slug, :active
end