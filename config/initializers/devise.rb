Devise.setup do |config|
  config.mailer_sender = ENV.fetch("DEVISE_MAILER_SENDER", "no-reply@fiscalhub.test")
  require "devise/orm/active_record"

  config.jwt do |jwt|
    jwt.secret = ENV.fetch("DEVISE_JWT_SECRET_KEY", Rails.application.secret_key_base)
    jwt.dispatch_requests = [
      ["POST", %r{^/api/v1/auth/sign_in$}],
      ["POST", %r{^/api/v1/auth/sign_up$}]
    ]
    jwt.revocation_requests = []
    jwt.expiration_time = 1.day.to_i
  end
end