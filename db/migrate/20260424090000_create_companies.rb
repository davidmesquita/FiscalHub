class CreateCompanies < ActiveRecord::Migration[7.1]
  def change
    create_table :companies do |t|
      t.string :name, null: false
      t.string :legal_name, null: false
      t.string :cnpj, null: false
      t.string :slug, null: false
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :companies, :cnpj, unique: true
    add_index :companies, :slug, unique: true
  end
end