#!/usr/bin/env bash
# Builds the Website kit's site and checks it, before the sync from Pages commits anything.
set -euo pipefail

python3 -m venv venv
venv/bin/pip install -q -r requirements.txt
make generate-makefiles
make build-registered-projects
JEKYLL_ENV=production bundle exec jekyll build

for page in index.html about/index.html topics/index.html profile.html ui-builder/index.html \
  gamebuilder/v2/index.html assets/js/projects/profile/profile-page.js \
  assets/js/projects/ui-builder/registry.js assets/js/projects/gamebuilder/tutorial-steps.mjs; do
  test -f "_site/$page" || { echo "::error::Missing from the built site: $page"; exit 1; }
done
if grep -Eq '^(systems/(courses|messages)|games/cs-pathway)(:|$)' _projects/.makeprojects; then
  echo "::error::A project that Website leaves out was selected"; exit 1
fi
ruby -ryaml -e '
  config = YAML.safe_load_file("_config.yml")
  wanted = { "spring" => false, "courses_enabled" => false, "messages_enabled" => false,
             "profile_enabled" => true, "personas_enabled" => false, "school_verification_enabled" => false }
  wrong = wanted.reject { |key, value| config[key] == value }.keys
  abort "::error::Wrong Website settings: #{wrong.join(", ")}" unless wrong.empty?'
