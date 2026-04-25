require "simplecov"

SimpleCov.start "rails" do
  add_filter "/bin/"
  add_filter "/config/"
  add_filter "/db/"
  add_filter "/spec/"
  add_filter "app/channels/"
  add_filter "app/mailers/application_mailer.rb"
  add_filter "app/jobs/application_job.rb"
  minimum_coverage 90
end

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.disable_monkey_patching!
end