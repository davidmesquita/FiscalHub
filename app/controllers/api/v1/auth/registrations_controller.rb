module Api
  module V1
    module Auth
      class RegistrationsController < ActionController::API
        def create
          company = Company.new(company_params)
          user = company.users.build(user_params.merge(role: :admin))

          if company.save
            render json: registration_payload(company, user), status: :created
          else
            render json: { errors: company.errors.full_messages + user.errors.full_messages }, status: :unprocessable_entity
          end
        end

        private

        def company_params
          params.require(:company).permit(:name, :legal_name, :cnpj, :slug)
        end

        def user_params
          params.require(:user).permit(:name, :email, :password, :password_confirmation)
        end

        def registration_payload(company, user)
          {
            token: jwt_token_for(user),
            company: CompanyBlueprint.render_as_hash(company),
            user: UserBlueprint.render_as_hash(user)
          }
        end

        def jwt_token_for(user)
          Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first
        end
      end
    end
  end
end