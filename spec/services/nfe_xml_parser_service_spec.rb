require "rails_helper"

RSpec.describe NfeXmlParserService do
  let(:valid_xml) do
    <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <nfeProc>
        <NFe>
          <infNFe Id="NFe35240112345678000195550010000000011000000015">
            <ide>
              <mod>55</mod>
              <serie>1</serie>
              <nNF>1</nNF>
              <dhEmi>2024-01-15T10:30:00-03:00</dhEmi>
              <natOp>Venda de mercadoria</natOp>
            </ide>
            <emit>
              <CNPJ>12345678000190</CNPJ>
              <xNome>Empresa Emitente LTDA</xNome>
              <enderEmit>
                <xMun>São Paulo</xMun>
                <UF>SP</UF>
              </enderEmit>
            </emit>
            <dest>
              <CNPJ>98765432000100</CNPJ>
              <xNome>Empresa Destinataria SA</xNome>
            </dest>
            <det nItem="1">
              <prod>
                <cProd>001</cProd>
                <xProd>Produto Teste</xProd>
                <NCM>84713012</NCM>
                <CFOP>5102</CFOP>
                <vProd>1500.00</vProd>
              </prod>
            </det>
            <total>
              <ICMSTot>
                <vNF>1500.00</vNF>
              </ICMSTot>
            </total>
          </infNFe>
        </NFe>
        <protNFe>
          <infProt>
            <chNFe>35240112345678000195550010000000011000000015</chNFe>
          </infProt>
        </protNFe>
      </nfeProc>
    XML
  end

  describe "#call" do
    subject(:result) { described_class.new(valid_xml).call }

    it "extracts the issuer name" do
      expect(result[:issuer_name]).to eq("Empresa Emitente LTDA")
    end

    it "extracts the issuer document (CNPJ)" do
      expect(result[:issuer_document]).to eq("12345678000190")
    end

    it "extracts the total amount" do
      expect(result[:total_amount]).to eq(BigDecimal("1500.00"))
    end

    it "extracts the CFOP from the first item" do
      expect(result[:cfop]).to eq("5102")
    end

    it "extracts the emission date" do
      expect(result[:issued_on]).to eq(Date.new(2024, 1, 15))
    end

    it "extracts the access key" do
      expect(result[:access_key]).to eq("35240112345678000195550010000000011000000015")
    end

    it "builds the invoice number from serie + nNF" do
      expect(result[:number]).to eq("1-000000001")
    end

    it "stores the raw XML payload" do
      expect(result[:xml_payload]).to eq(valid_xml.strip)
    end

    it "includes metadata with municipality and UF" do
      expect(result[:metadata]).to include(
        municipality: "São Paulo",
        uf_emitente: "SP",
        items_count: 1
      )
    end

    context "when the XML is invalid" do
      it "raises InvalidXmlError" do
        expect {
          described_class.new("<broken>").call
        }.to raise_error(NfeXmlParserService::InvalidXmlError)
      end
    end

    context "when infNFe element is missing" do
      it "raises InvalidXmlError" do
        expect {
          described_class.new("<nfeProc><NFe></NFe></nfeProc>").call
        }.to raise_error(NfeXmlParserService::InvalidXmlError, /infNFe/)
      end
    end
  end
end
