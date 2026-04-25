class CreateInvoices < ActiveRecord::Migration[7.1]
  def change
    create_table :invoices do |t|
      t.references :company, null: false, foreign_key: true
      t.references :created_by, null: false, foreign_key: { to_table: :users }
      t.string :number, null: false
      t.string :issuer_name, null: false
      t.string :issuer_document, null: false
      t.decimal :total_amount, null: false, precision: 15, scale: 2
      t.decimal :risk_amount, null: false, precision: 15, scale: 2, default: 0
      t.string :cfop, null: false
      t.date :issued_on, null: false
      t.string :status, null: false, default: "pending"
      t.string :access_key
      t.text :xml_payload
      t.jsonb :metadata, null: false, default: {}
      t.text :validation_message
      t.datetime :validation_requested_at
      t.datetime :validated_at

      t.timestamps
    end

    add_index :invoices, [:company_id, :number], unique: true
    add_index :invoices, :status
    add_index :invoices, :issued_on
    add_index :invoices, :access_key, unique: true
  end
end