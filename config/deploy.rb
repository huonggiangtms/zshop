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
set :rbenv_ruby, "3.3.7"

# Các file quan trọng không nên commit vào Git (secrets, database configs)
# append :linked_files, "config/database.yml", "config/master.key", "config/credentials/production.key"
append :linked_files, "config/database.yml", "config/credentials/production.key"

# Các thư mục cần liên kết (ví dụ: user uploads, logs)
append :linked_dirs, "log", "tmp/pids", "tmp/cache", "tmp/sockets", "tmp/webpacker", "public/system", "vendor", "storage"
append :linked_dirs, "public/vite"
append :assets_manifests, "public/vite/.vite/manifest*.*"
# Tắt TTY (đôi khi cần thiết cho các môi trường CI)
set :pty, false

# Tắt SSH Agent Forwarding (nên dùng `-i` như bạn đang dùng)
set :ssh_options, {
  forward_agent: false,
  auth_methods: %w[publickey],
  keys: [ "/Users/admin/.ssh/id_ed25519_ec_cap" ] # Đường dẫn PRIVATE KEY chính xác
}

set :default_env, {
  "SECRET_KEY_BASE" => "a23ad2fcc8679cb51452ec42b052f3dc31a9b9ac681ab6e6e31edb33ff74fc757df3cb46e6431d544bae6e238b5a6cee66ab0acdb64796176e8fca127ba74059",
  "ZSHOP_DATABASE_PASSWORD" => "123123"
}

# --- Cấu hình Node.js/Yarn cho Vite ---
namespace :yarn do
  desc "Install Node modules using Yarn"
  task :install do
    on roles(:web) do
      within release_path do
        execute :yarn, :install, "--frozen-lockfile", "--silent", "--production"
      end
    end
  end
end

# Chạy lệnh yarn install trước khi biên dịch tài sản
# before "deploy:assets:precompile", "yarn:install"

# --- Kết thúc cấu hình Node.js/Yarn ---


# Configuration for puma
set :puma_bind,  "unix://#{ shared_path.join('tmp/sockets/puma.sock') }"
set :puma_state, shared_path.join("tmp/pids/puma.state")
set :puma_pid,   shared_path.join("tmp/pids/puma.pid")
set :puma_config_path, -> { File.join(current_path, "config", "puma", "#{fetch(:stage)}.rb") }
set :puma_access_log,  shared_path.join("log/puma_access.log")
set :puma_error_log,   shared_path.join("log/puma_error.log")

set :bundle_path, -> { shared_path.join("vendor/bundle") }

# Default value for default_env is {}
# set :default_env, { path: "/opt/ruby/bin:$PATH" }

# Default value for keep_releases is 5
set :keep_releases, 10

namespace :puma do
  desc "Restart puma"
  task :restart do
    on roles(:app) do
      within current_path do
        execute :bundle, :exec, :pumactl, "-P", fetch(:puma_pid), "restart", "--config", fetch(:puma_config_path)
      end
    end
  end

  desc "Stop puma"
  task :stop do
    on roles(:app) do
      within current_path do
        execute :bundle, :exec, "pumactl", "-P", fetch(:puma_pid), "stop"
      end
    end
  end

  desc "Start puma"
  task :start do
    on roles(:app) do
      within current_path do
        execute :bundle, :exec, "puma", "--config", fetch(:puma_config_path), "--daemon"
      end
    end
  end
end

after "deploy:publishing", "puma:restart"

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
