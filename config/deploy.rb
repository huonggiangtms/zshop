# config valid for current version and patch releases of Capistrano
lock "~> 3.19.2"

set :application, "zshop"
set :repo_url, "git@github.com:huonggiangtms/zshop.git"



# Chi nhánh bạn muốn deploy
set :branch, ENV["BRANCH"] || "main"

# Thư mục trên VPS nơi ứng dụng sẽ được deploy (RẤT QUAN TRỌNG)
set :deploy_to, "/home/giang.nguyen1/apps/#{fetch(:application)}"

# Giữ lại bao nhiêu bản deploy cũ
set :keep_releases, 5

# Cấu hình rbenv (hoặc rvm)
set :rbenv_type, :user
set :rbenv_ruby, "3.3.0" # Thay thế bằng version Ruby bạn dùng trên server và local

# Các file quan trọng không nên commit vào Git (secrets, database configs)
append :linked_files, "config/database.yml", "config/master.key", "config/credentials/production.key"

# Các thư mục cần liên kết (ví dụ: user uploads, logs)
append :linked_dirs, "log", "tmp/pids", "tmp/cache", "tmp/sockets", "tmp/webpacker", "public/system", "vendor", "storage"

# Tắt TTY (đôi khi cần thiết cho các môi trường CI)
set :pty, false

# Tắt SSH Agent Forwarding (nên dùng `-i` như bạn đang dùng)
set :ssh_options, {
  forward_agent: false,
  auth_methods: %w[publickey],
  keys: ["/Users/admin/.ssh/id_ed25519_ec_cap"] # Đường dẫn PRIVATE KEY chính xác
}

# Default branch is :master
# ask :branch, `git rev-parse --abbrev-ref HEAD`.chomp

# Default deploy_to directory is /var/www/my_app_name
# set :deploy_to, "/var/www/my_app_name"

# Default value for :format is :airbrussh.
# set :format, :airbrussh

# You can configure the Airbrussh format using :format_options.
# These are the defaults.
# set :format_options, command_output: true, log_file: "log/capistrano.log", color: :auto, truncate: :auto

# Default value for :pty is false
# set :pty, true

# Default value for :linked_files is []
# append :linked_files, "config/database.yml", 'config/master.key'

# Default value for linked_dirs is []
# append :linked_dirs, "log", "tmp/pids", "tmp/cache", "tmp/sockets", "public/system", "vendor", "storage"

# Default value for default_env is {}
# set :default_env, { path: "/opt/ruby/bin:$PATH" }

# Default value for local_user is ENV['USER']
# set :local_user, -> { `git config user.name`.chomp }

# Default value for keep_releases is 5
# set :keep_releases, 5

# Uncomment the following to require manually verifying the host key before first deploy.
# set :ssh_options, verify_host_key: :secure
