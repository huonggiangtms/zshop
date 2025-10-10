# config valid only for current version of Capistrano
lock "~> 3.19.2"

set :application, "zshop"
set :repo_url, "git@github.com:huonggiangtms/zshop.git"
set :branch, ENV["BRANCH"] || "main"
set :deploy_to, "/home/giang.nguyen1/apps/#{fetch(:application)}"
set :keep_releases, 5

# Ruby environment
set :rbenv_type, :user
set :rbenv_ruby, "3.3.7"

# Linked files & directories
append :linked_files, "config/database.yml", "config/credentials/production.key"

# Các thư mục cần liên kết (ví dụ: user uploads, logs)
append :linked_dirs, "log", "tmp/pids", "tmp/cache", "tmp/sockets", "tmp/webpacker", "public/system", "vendor", "storage"
append :linked_dirs, "public/vite"
# append :assets_manifests, "public/vite/.vite/manifest*.*"
# Tắt TTY (đôi khi cần thiết cho các môi trường CI)
set :pty, false

# Tắt SSH Agent Forwarding (nên dùng `-i` như bạn đang dùng)
set :ssh_options, {
  forward_agent: false,
  auth_methods: %w[publickey],
  keys: ["/Users/admin/.ssh/id_ed25519_ec_cap"]
}

# Environment variables
set :default_env, {
  "SECRET_KEY_BASE" => "a23ad2fcc8679cb51452ec42b052f3dc31a9b9ac681ab6e6e31edb33ff74fc757df3cb46e6431d544bae6e238b5a6cee66ab0acdb64796176e8fca127ba74059",
  "ZSHOP_DATABASE_PASSWORD" => "123123"
}

# Bundler
set :bundle_path, -> { shared_path.join("vendor/bundle") }

# Puma configuration
set :puma_bind,        "unix://#{shared_path.join('tmp/sockets/puma.sock')}"
set :puma_state,       shared_path.join("tmp/pids/puma.state")
set :puma_pid,         shared_path.join("tmp/pids/puma.pid")
set :puma_access_log,  shared_path.join("log/puma_access.log")
set :puma_error_log,   shared_path.join("log/puma_error.log")
set :puma_config_path, -> { release_path.join("config", "puma", "#{fetch(:stage)}.rb") }

# Yarn install (for Vite)
namespace :yarn do
  desc "Install node modules"
  task :install do
    on roles(:web) do
      within release_path do
        execute :yarn, "install", "--frozen-lockfile", "--silent", "--production"
      end
    end
  end
end

# Puma control tasks
namespace :puma do
  desc "Restart Puma"
  task :restart do
    on roles(:app) do
      within current_path do
        execute :bundle, :exec, "pumactl", "-P", fetch(:puma_pid), "restart"
      end
    end
  end
end

after "deploy:publishing", "puma:restart"
