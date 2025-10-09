# Idempotent seeds for core roles and an initial admin user

# Ensure roles exist
admin_role = Role.find_or_create_by!(name: :admin)
user_role  = Role.find_or_create_by!(name: :user)

# Create or update the admin user (no hardcoded password)
admin_email = "nguyenthihuonggiangqb3174@gmail.com"

admin = User.find_or_initialize_by(email: admin_email)
temporary_password = SecureRandom.base58(14)
admin.password = temporary_password
admin.password_confirmation = temporary_password

# Confirm the user so they can sign in immediately (Devise confirmable)
if admin.respond_to?(:skip_confirmation!)
  admin.skip_confirmation!
else
  admin.confirmed_at ||= Time.current
end

admin.save!

# Ensure admin has roles
admin.add_role(:admin) unless admin.has_role?(:admin)
admin.add_role(:user)  unless admin.has_role?(:user)

# Send reset password link via AdminMailer (works in seeds)
if defined?(Devise)
  reset_token = admin.send(:set_reset_password_token)
  AdminMailer.reset_password_email(email: admin_email, reset_token: reset_token).deliver_now
end

puts "Seeded/updated admin user: #{admin_email} (reset password email sent)"
