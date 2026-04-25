require "rails_helper"

RSpec.describe Invoice, type: :model do
  subject(:invoice) { build(:invoice) }

  describe "associations" do
    it { is_expected.to belong_to(:company) }
    it { is_expected.to belong_to(:created_by).class_name("User") }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:number) }
    it { is_expected.to validate_presence_of(:issuer_name) }
    it { is_expected.to validate_presence_of(:issuer_document) }
    it { is_expected.to validate_presence_of(:cfop) }
    it { is_expected.to validate_presence_of(:issued_on) }
    it { is_expected.to validate_inclusion_of(:status).in_array(%w[pending valid irregular]) }
    it { is_expected.to validate_numericality_of(:total_amount).is_greater_than(0) }
    it { is_expected.to validate_numericality_of(:risk_amount).is_greater_than_or_equal_to(0) }
  end

  describe "callbacks" do
    it "enqueues fiscal validation after creation" do
      expect do
        create(:invoice)
      end.to have_enqueued_job(FiscalValidationJob)
    end
  end
end