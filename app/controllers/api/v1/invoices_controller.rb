module Api
  module V1
    class InvoicesController < BaseController
      before_action :set_invoice, only: %i[show update destroy]

      def import_xml
        raise ActionController::ParameterMissing, :xml_file unless params[:xml_file].present?

        xml_string = params[:xml_file].read
        attrs = NfeXmlParserService.new(xml_string).call

        invoice = current_user.company.invoices.new(attrs)
        invoice.created_by = current_user
        invoice.status     ||= "pending"
        authorize invoice, :create?

        if invoice.save
          render_resource(invoice, blueprint: InvoiceBlueprint, status: :created)
        else
          render json: { errors: invoice.errors.full_messages }, status: :unprocessable_entity
        end
      rescue NfeXmlParserService::InvalidXmlError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      def index
        invoices = policy_scope(current_user.company.invoices).order(created_at: :desc)
        invoices = invoices.with_status(params[:status]) if params[:status].present?
        invoices = invoices.for_period(params[:from], params[:to]) if params[:from].present? && params[:to].present?
        invoices = invoices.page(params[:page]).per(params[:per_page] || 25)

        render_collection(
          invoices,
          blueprint: InvoiceBlueprint,
          meta: {
            current_page: invoices.current_page,
            total_pages: invoices.total_pages,
            total_count: invoices.total_count
          }
        )
      end

      def show
        authorize @invoice
        render_resource(@invoice, blueprint: InvoiceBlueprint)
      end

      def create
        invoice = current_user.company.invoices.new(invoice_params)
        invoice.created_by = current_user
        authorize invoice

        if invoice.save
          render_resource(invoice, blueprint: InvoiceBlueprint, status: :created)
        else
          render json: { errors: invoice.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @invoice

        if @invoice.update(invoice_params)
          render_resource(@invoice, blueprint: InvoiceBlueprint)
        else
          render json: { errors: @invoice.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @invoice
        @invoice.destroy!
        head :no_content
      end

      private

      def set_invoice
        @invoice = current_user.company.invoices.find(params[:id])
      end

      def invoice_params
        params.require(:invoice).permit(
          :number,
          :issuer_name,
          :issuer_document,
          :total_amount,
          :cfop,
          :issued_on,
          :status,
          :access_key,
          :xml_payload
        )
      end
    end
  end
end