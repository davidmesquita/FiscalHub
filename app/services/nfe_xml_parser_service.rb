require "rexml/document"

# Parses a NF-e XML file (layout 4.x) and returns a hash with the main fields
# ready to be used as invoice attributes.
#
# Usage:
#   result = NfeXmlParserService.new(xml_string).call
#   # => { number:, issuer_name:, issuer_document:, total_amount:,
#   #      cfop:, issued_on:, access_key:, xml_payload:, metadata: }
class NfeXmlParserService
  class InvalidXmlError < StandardError; end

  def initialize(xml_string)
    @xml_string = xml_string.to_s.strip
  end

  def call
    doc = parse_document
    inf = find_inf_nfe(doc)

    {
      number:           extract_number(inf),
      issuer_name:      extract_text(inf, "emit/xNome"),
      issuer_document:  extract_issuer_document(inf),
      total_amount:     extract_decimal(inf, "total/ICMSTot/vNF"),
      cfop:             extract_text(inf, "det/prod/CFOP"),
      issued_on:        extract_date(inf, "ide/dhEmi") || extract_date(inf, "ide/dEmi"),
      access_key:       extract_access_key(inf),
      xml_payload:      @xml_string,
      metadata:         build_metadata(inf)
    }
  end

  private

  def parse_document
    REXML::Document.new(@xml_string)
  rescue REXML::ParseException => e
    raise InvalidXmlError, "XML inválido: #{e.message}"
  end

  def find_inf_nfe(doc)
    inf = REXML::XPath.first(doc, "//infNFe")
    raise InvalidXmlError, "Elemento infNFe não encontrado no XML" unless inf

    inf
  end

  def extract_text(node, path)
    el = REXML::XPath.first(node, path)
    el&.text&.strip
  end

  def extract_decimal(node, path)
    value = extract_text(node, path)
    value ? BigDecimal(value.gsub(",", ".")) : BigDecimal("0")
  end

  def extract_date(node, path)
    value = extract_text(node, path)
    return nil unless value.present?

    Date.parse(value.split("T").first)
  rescue Date::Error
    nil
  end

  def extract_number(inf)
    serie = extract_text(inf, "ide/serie") || "1"
    nnf   = extract_text(inf, "ide/nNF")
    nnf ? "#{serie}-#{nnf.rjust(9, '0')}" : nil
  end

  def extract_issuer_document(inf)
    cnpj = extract_text(inf, "emit/CNPJ")
    cpf  = extract_text(inf, "emit/CPF")
    cnpj.presence || cpf.presence
  end

  def extract_access_key(inf)
    # Preferred: chNFe inside infProt; fallback: Id attribute of infNFe (strip leading "NFe")
    ch = extract_text(inf, "../protNFe/infProt/chNFe") ||
         extract_text(inf, "../../protNFe/infProt/chNFe")
    return ch if ch.present?

    id_attr = inf.attributes["Id"].to_s
    id_attr.start_with?("NFe") ? id_attr[3..] : id_attr
  end

  def build_metadata(inf)
    {
      mod:          extract_text(inf, "ide/mod"),
      serie:        extract_text(inf, "ide/serie"),
      nat_op:       extract_text(inf, "ide/natOp"),
      uf_emitente:  extract_text(inf, "emit/enderEmit/UF"),
      municipality: extract_text(inf, "emit/enderEmit/xMun"),
      dest_document: extract_text(inf, "dest/CNPJ") || extract_text(inf, "dest/CPF"),
      dest_name:    extract_text(inf, "dest/xNome"),
      items_count:  REXML::XPath.match(inf, "det").size
    }.compact
  end
end
