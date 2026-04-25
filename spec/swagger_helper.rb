require "rails_helper"

RSpec.configure do |config|
  config.openapi_root = Rails.root.join("swagger").to_s

  config.openapi_specs = {
    "v1/swagger.yaml" => {
      openapi: "3.0.1",
      info: {
        title: "FiscalHub API V1",
        version: "v1",
        description: "API REST do mini-SaaS FiscalHub"
      },
      servers: [
        {
          url: "http://localhost:3000",
          description: "Desenvolvimento local"
        }
      ],
      components: {
        securitySchemes: {
          bearerAuth: {
            type: :http,
            scheme: :bearer,
            bearerFormat: :JWT
          }
        },
        schemas: {
          auth_sign_up: {
            type: :object,
            properties: {
              company: {
                type: :object,
                properties: {
                  name: { type: :string },
                  legal_name: { type: :string },
                  cnpj: { type: :string },
                  slug: { type: :string }
                },
                required: %w[name legal_name cnpj slug]
              },
              user: {
                type: :object,
                properties: {
                  name: { type: :string },
                  email: { type: :string },
                  password: { type: :string },
                  password_confirmation: { type: :string }
                },
                required: %w[name email password password_confirmation]
              }
            },
            required: %w[company user]
          },
          auth_sign_in: {
            type: :object,
            properties: {
              email: { type: :string },
              password: { type: :string }
            },
            required: %w[email password]
          },
          invoice_input: {
            type: :object,
            properties: {
              invoice: {
                type: :object,
                properties: {
                  number: { type: :string },
                  issuer_name: { type: :string },
                  issuer_document: { type: :string },
                  total_amount: { type: :number },
                  cfop: { type: :string },
                  issued_on: { type: :string, format: :date },
                  xml_payload: { type: :string },
                  access_key: { type: :string }
                },
                required: %w[number issuer_name issuer_document total_amount cfop issued_on xml_payload]
              }
            }
          }
        }
      },
      paths: {}
    }
  }

  config.openapi_format = :yaml
end