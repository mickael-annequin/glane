class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  # Host used to build full URLs (DOMAIN is set on Heroku)
  def default_url_options
    { host: ENV["DOMAIN"] || "localhost:3000" }
  end

  protected

  def configure_permitted_parameters
    structure_keys = %i[name address phone opening logo] + [{ opening_days: [] }]
    devise_parameter_sanitizer.permit(:sign_up, keys: structure_keys)
    devise_parameter_sanitizer.permit(:account_update, keys: structure_keys)
  end
end
