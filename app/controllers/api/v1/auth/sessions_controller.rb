module Api
  module V1
    module Auth
      class SessionsController < ActionController::API
        def create
          user = User.find_for_database_authentication(email: params[:email])

          if user&.valid_password?(params[:password])
            render json: {
              token: Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first,
              user: UserBlueprint.render_as_hash(user),
              company: CompanyBlueprint.render_as_hash(user.company)
            }
          else
            render json: { error: "Email ou senha invalidos." }, status: :unauthorized
          end
        end
      end
    end
  end
end