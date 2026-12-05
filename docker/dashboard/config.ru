require "rails"
require "active_record/railtie"
require "action_controller/railtie"
require "propshaft"
require "pghero"

class PgHeroLocal < Rails::Application
  config.root = __dir__
  config.load_defaults Rails::VERSION::STRING.to_f
  config.eager_load = false
  config.secret_key_base = SecureRandom.hex(64)

  routes.append do
    mount PgHero::Engine, at: "/"
  end
end

run PgHeroLocal.initialize!
