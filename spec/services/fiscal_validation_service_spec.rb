require "rails_helper"

RSpec.describe FiscalValidationService do
  describe "#call" do
    subject(:service_call) { described_class.new(invoice).call }

    let(:invoice) { create(:invoice, **invoice_attributes) }
    let(:invoice_attributes) { {} }

    context "when the invoice matches the fiscal rules" do
      it "marks the invoice as valid with zero risk" do
        result = service_call

        expect(result.status).to eq("valid")
        expect(result.risk_amount.to_d).to eq(0.to_d)
        expect(result.validation_message).to eq("Nota fiscal validada com sucesso.")
        expect(result.validated_at).to be_present
      end
    end

    context "when the CFOP is outside the allowed list" do
      let(:invoice_attributes) { { cfop: "7999" } }

      it "marks the invoice as irregular and calculates the full amount at risk" do
        result = service_call

        expect(result.status).to eq("irregular")
        expect(result.risk_amount.to_d).to eq(invoice.total_amount)
        expect(result.validation_message).to eq("CFOP 7999 nao permitido para a simulacao fiscal.")
      end
    end

    context "when the issuer document is malformed" do
      let(:invoice_attributes) { { issuer_document: "123" } }

      it "marks the invoice as irregular with a descriptive message" do
        result = service_call

        expect(result.status).to eq("irregular")
        expect(result.validation_message).to eq("Documento do emitente deve conter 14 digitos.")
      end
    end

    context "when the amount exceeds the review threshold" do
      let(:invoice_attributes) { { total_amount: 250_000.50 } }

      it "keeps the invoice pending manual review and flags partial risk" do
        result = service_call

        expect(result.status).to eq("pending")
        expect(result.risk_amount.to_d).to eq(25_000.05.to_d)
        expect(result.validation_message).to eq("Nota direcionada para revisao manual por exceder o limite automatico.")
      end
    end

    context "when the XML payload is missing" do
      let(:invoice_attributes) { { xml_payload: nil } }

      it "marks the invoice as irregular" do
        result = service_call

        expect(result.status).to eq("irregular")
        expect(result.validation_message).to eq("XML da NF-e nao informado.")
      end
    end
  end
end