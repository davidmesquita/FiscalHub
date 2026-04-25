class Company < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :invoices, dependent: :destroy
  has_many :monthly_reports, dependent: :destroy

  validates :cnpj, :legal_name, :name, :slug, presence: true
  validates :cnpj, :slug, uniqueness: true
end