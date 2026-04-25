class InvoicePolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    same_company?
  end

  def create?
    same_company? && (user.admin? || user.auditor?)
  end

  def update?
    same_company? && (user.admin? || user.auditor?)
  end

  def destroy?
    same_company? && user.admin?
  end

  class Scope < Scope
    def resolve
      scope.where(company_id: user.company_id)
    end
  end

  private

  def same_company?
    return true unless record.respond_to?(:company_id)

    record.company_id == user.company_id
  end
end