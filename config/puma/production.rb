environment "production"

log_path = "#{File.expand_path('../../..', __FILE__)}/log"
tmp_path = "#{File.expand_path('../../..', __FILE__)}/tmp"

bind "unix://#{tmp_path}/sockets/puma.sock"
pidfile "#{tmp_path}/pids/puma.pid"
stdout_redirect "#{log_path}/puma.stdout.log", "#{log_path}/puma.stderr.log", true

threads_count = ENV.fetch("RAILS_MAX_THREADS") { 5 }
threads threads_count, threads_count

workers ENV.fetch("WEB_CONCURRENCY") { 2 }

preload_app!

plugin :tmp_restart
