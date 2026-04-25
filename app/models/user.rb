class User < ApplicationRecord
  include Devise::JWT::RevocationStrategies::JTIMatcher

  devise :database_authenticatable,
         :recoverable,
         :rememberable,
         :trackable,
         :validatable,
         :jwt_authenticatable,
         jwt_revocation_strategy: self

  enum :role, { admin: 0, auditor: 1, viewer: 2 }, default: :admin

  belongs_to :company
  has_many :created_invoices, class_name: "Invoice", foreign_key: :created_by_id, inverse_of: :created_by
  has_many :requested_reports, class_name: "MonthlyReport", foreign_key: :requested_by_id, inverse_of: :requested_by

  validates :name, presence: true
  before_validation :ensure_jti

  private

  def ensure_jti
    self.jti ||= SecureRandom.uuid
  end
end