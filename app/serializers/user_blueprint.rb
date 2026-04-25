class UserBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :email, :role, :company_id
end