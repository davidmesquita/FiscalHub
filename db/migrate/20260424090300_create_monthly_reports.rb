class CreateMonthlyReports < ActiveRecord::Migration[7.1]
  def change
    create_table :monthly_reports do |t|
      t.references :company, null: false, foreign_key: true
      t.references :requested_by, null: false, foreign_key: { to_table: :users }
      t.date :reference_month, null: false
      t.string :status, null: false, default: "queued"
      t.integer :total_invoices, null: false, default: 0
      t.integer :compliant_invoices, null: false, default: 0
      t.decimal :total_amount, null: false, precision: 15, scale: 2, default: 0
      t.decimal :risk_amount, null: false, precision: 15, scale: 2, default: 0
      t.string :report_file_path
      t.datetime :generated_at
      t.datetime :delivered_at

      t.timestamps
    end

    add_index :monthly_reports, [:company_id, :reference_month], unique: true
    add_index :monthly_reports, :status
  end
end