class FiscalValidationService
  ALLOWED_CFOPS = %w[5102 5405 6102 6108].freeze
  AUTO_APPROVAL_LIMIT = BigDecimal("200000")
  REVIEW_RISK_RATE = BigDecimal("0.10")

  def initialize(invoice)
    @invoice = invoice
  end

  def call
    invoice.update!(validation_attributes)
    invoice
  end

  private

  attr_reader :invoice

  def validation_attributes
    base_attributes.merge(rule_outcome)
  end

  def base_attributes
    {
      validation_requested_at: invoice.validation_requested_at || Time.current,
      validated_at: Time.current
    }
  end

  def rule_outcome
    return irregular_result("XML da NF-e nao informado.") if invoice.xml_payload.blank?
    return irregular_result("Documento do emitente deve conter 14 digitos.") unless issuer_document_valid?
    return irregular_result("CFOP #{invoice.cfop} nao permitido para a simulacao fiscal.") unless allowed_cfop?
    return pending_review_result if manual_review_required?

    valid_result
  end

  def issuer_document_valid?
    invoice.issuer_document.to_s.gsub(/\D/, "").length == 14
  end

  def allowed_cfop?
    ALLOWED_CFOPS.include?(invoice.cfop)
  end

  def manual_review_required?
    invoice.total_amount.to_d > AUTO_APPROVAL_LIMIT
  end

  def valid_result
    {
      status: "valid",
      risk_amount: 0,
      validation_message: "Nota fiscal validada com sucesso."
    }
  end

  def irregular_result(message)
    {
      status: "irregular",
      risk_amount: invoice.total_amount,
      validation_message: message
    }
  end

  def pending_review_result
    {
      status: "pending",
      risk_amount: (invoice.total_amount.to_d * REVIEW_RISK_RATE).round(2),
      validation_message: "Nota direcionada para revisao manual por exceder o limite automatico."
    }
  end
end