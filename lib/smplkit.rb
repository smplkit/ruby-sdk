# frozen_string_literal: true

# SPDX-License-Identifier: MIT

# Official Ruby SDK for the smplkit platform.
#
#   require "smplkit"
#
#   client = Smplkit::Client.new(environment: "production", service: "my-svc")
#   flag = client.flags.boolean_flag("checkout-v2", default: false)
#   flag.get
module Smplkit
end

require_relative "smplkit/version"

# Load the generated OpenAPI client trees. Each tree under
# +lib/smplkit/_generated/<svc>/lib+ uses internal +require+ paths like
# +smplkit_<svc>_client/api_client+, so the directory has to be on
# +$LOAD_PATH+ before its top-level entry is required.
%w[app audit config flags jobs logging].each do |svc|
  generated_lib = File.expand_path("smplkit/_generated/#{svc}/lib", __dir__)
  $LOAD_PATH.unshift(generated_lib) if File.directory?(generated_lib)
end

# The openapi-generator-produced files declare +module SmplkitGeneratedClient::App+
# without first declaring the parent module. MRI requires it to already
# exist, so pre-declare here.
module SmplkitGeneratedClient # rubocop:disable Style/OneClassPerFile
end

%w[smplkit_app_client smplkit_audit_client smplkit_config_client smplkit_flags_client
   smplkit_jobs_client smplkit_logging_client].each do |gem_lib|
  require gem_lib
rescue LoadError
  # Generated tree may be intentionally absent in development snapshots —
  # the wrapper layer falls back gracefully.
end

require_relative "smplkit/errors"
require_relative "smplkit/debug"
require_relative "smplkit/http_pool"
require_relative "smplkit/helpers"
require_relative "smplkit/log_level"
require_relative "smplkit/context"
require_relative "smplkit/config_resolution"
require_relative "smplkit/metrics"
require_relative "smplkit/event_stream"

# Internal foundation shared by every product client.
require_relative "smplkit/buffers"
require_relative "smplkit/api_support"
require_relative "smplkit/transport"

# Flags types (incl. Context) load before platform, which references Context.
require_relative "smplkit/flags/types"
require_relative "smplkit/flags/models"
require_relative "smplkit/flags/helpers"

# Platform + account (the cross-cutting surfaces) before the product clients
# that borrow them.
require_relative "smplkit/platform/types"
require_relative "smplkit/platform/models"
require_relative "smplkit/platform/client"
require_relative "smplkit/account/models"
require_relative "smplkit/account/client"

require_relative "smplkit/flags/client"
require_relative "smplkit/config/models"
require_relative "smplkit/config/helpers"
require_relative "smplkit/config/client"
require_relative "smplkit/logging/levels"
require_relative "smplkit/logging/normalize"
require_relative "smplkit/logging/sources"
require_relative "smplkit/logging/models"
require_relative "smplkit/logging/helpers"
require_relative "smplkit/logging/resolution"
require_relative "smplkit/logging/adapters/base"
require_relative "smplkit/logging/adapters/stdlib_logger_adapter"
require_relative "smplkit/logging/client"
require_relative "smplkit/audit/models"
require_relative "smplkit/audit/buffer"
require_relative "smplkit/audit/events"
require_relative "smplkit/audit/resource_types"
require_relative "smplkit/audit/event_types"
require_relative "smplkit/audit/categories"
require_relative "smplkit/audit/forwarders"
require_relative "smplkit/audit/client"
require_relative "smplkit/jobs/models"
require_relative "smplkit/jobs/client"
require_relative "smplkit/client"

require_relative "smplkit/railtie" if defined?(Rails::Railtie)
