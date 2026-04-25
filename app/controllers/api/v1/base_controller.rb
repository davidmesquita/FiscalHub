module Api
  module V1
    class BaseController < ActionController::API
      include ActionController::MimeResponds
      include Pundit::Authorization

      rescue_from ActiveRecord::RecordNotFound,       with: :render_not_found
      rescue_from Pundit::NotAuthorizedError,         with: :render_forbidden
      rescue_from ActionController::ParameterMissing, with: :render_bad_request

      before_action :authenticate_user!

      private

      def authenticate_user!
        return if current_user.present?

        render json: { error: "Nao autenticado." }, status: :unauthorized
      end

      def current_user
        return @current_user if defined?(@current_user)

        header = request.headers["Authorization"].to_s
        token = header.split.last
        @current_user = token.present? ? User.find_by(id: decoded_payload["sub"].to_i) : nil
      rescue JWT::DecodeError, JWT::VerificationError
        @current_user = nil
      end

      def pundit_user
        current_user
      end

      def render_collection(records, blueprint:, meta: {})
        render json: {
          data: blueprint.render_as_hash(records),
          meta: meta
        }
      end

      def render_resource(record, blueprint:, status: :ok)
        render json: {
          data: blueprint.render_as_hash(record)
        }, status: status
      end

      def decoded_payload
        @decoded_payload ||= JWT.decode(token_from_header, jwt_secret, true, algorithm: "HS256").first
      end

      def token_from_header
        request.headers.fetch("Authorization", "").split.last.to_s
      end

      def jwt_secret
        ENV.fetch("DEVISE_JWT_SECRET_KEY", Rails.application.secret_key_base)
      end

      def render_not_found
        render json: { error: "Recurso nao encontrado." }, status: :not_found
      end

      def render_forbidden
        render json: { error: "Acesso negado." }, status: :forbidden
      end

      def render_bad_request(exception)
        render json: { error: exception.message }, status: :bad_request
      end
    end
  end
end