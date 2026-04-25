#!/usr/bin/env bash
set -e
export PATH="$HOME/.rbenv/shims:$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init -)"
cd /home/david/tax_simulator
bundle exec rspec --format progress
bundle exec rake rswag:specs:swaggerize
echo "=== DONE ==="
