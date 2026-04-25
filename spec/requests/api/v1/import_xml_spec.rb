require "rails_helper"

RSpec.describe "Api::V1::Invoices import_xml", type: :request do
  let(:company) { create(:company) }
  let(:user)    { create(:user, company: company, role: :admin) }
  let(:token)   { Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  let(:valid_xml) do
    <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <nfeProc>
        <NFe>
          <infNFe Id="NFe35240112345678000195550010000000021000000028">
            <ide>
              <mod>55</mod>
              <serie>1</serie>
              <nNF>2</nNF>
              <dhEmi>2024-03-10T09:00:00-03:00</dhEmi>
              <natOp>Venda</natOp>
            </ide>
            <emit>
              <CNPJ>12345678000190</CNPJ>
              <xNome>Fornecedor XML SA</xNome>
              <enderEmit><xMun>Campinas</xMun><UF>SP</UF></enderEmit>
            </emit>
            <dest><CNPJ>98765432000100</CNPJ><xNome>Cliente</xNome></dest>
            <det nItem="1">
              <prod><CFOP>5102</CFOP><vProd>2500.00</vProd></prod>
            </det>
            <total><ICMSTot><vNF>2500.00</vNF></ICMSTot></total>
          </infNFe>
        </NFe>
        <protNFe>
          <infProt>
            <chNFe>35240112345678000195550010000000021000000028</chNFe>
          </infProt>
        </protNFe>
      </nfeProc>
    XML
  end

  describe "POST /api/v1/invoices/import_xml" do
    it "creates an invoice from the uploaded XML" do
      xml_file = Rack::Test::UploadedFile.new(
        StringIO.new(valid_xml),
        "application/xml",
        original_filename: "nfe.xml"
      )

      expect {
        post "/api/v1/invoices/import_xml",
             params: { xml_file: xml_file },
             headers: headers
      }.to have_enqueued_job(FiscalValidationJob)

      expect(response).to have_http_status(:created)
      expect(response.parsed_body.dig("data", "issuer_name")).to eq("Fornecedor XML SA")
      expect(response.parsed_body.dig("data", "cfop")).to eq("5102")
    end

    it "returns unprocessable_entity for invalid XML" do
      xml_file = Rack::Test::UploadedFile.new(
        StringIO.new("<broken"),
        "application/xml",
        original_filename: "bad.xml"
      )

      post "/api/v1/invoices/import_xml",
           params: { xml_file: xml_file },
           headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.parsed_body).to have_key("error")
    end

    it "returns bad_request when xml_file param is missing" do
      post "/api/v1/invoices/import_xml", headers: headers

      expect(response).to have_http_status(:bad_request)
    end
  end
end
