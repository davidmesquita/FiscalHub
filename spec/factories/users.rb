FactoryBot.define do
  factory :user do
    association :company
    sequence(:name) { |n| "Usuario #{n}" }
    sequence(:email) { |n| "user#{n}@fiscalhub.test" }
    password { "Password!123" }
    password_confirmation { password }
    role { :admin }
    jti { SecureRandom.uuid }
  end
end