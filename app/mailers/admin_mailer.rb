class AdminMailer < ApplicationMailer
  def credentials_email(email:, password:)
    @email = email
    @password = password
    mail to: email, subject: "Thông tin tài khoản admin"
  end

  def reset_password_email(email:, reset_token:)
    @email = email
    @reset_url = Rails.application.routes.url_helpers.edit_user_password_url(
      reset_password_token: reset_token,
      host: Rails.application.config.action_mailer.default_url_options[:host],
      port: Rails.application.config.action_mailer.default_url_options[:port]
    )
    mail to: email, subject: "Đặt lại mật khẩu tài khoản admin"
  end
end
