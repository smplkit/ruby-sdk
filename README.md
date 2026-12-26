# smplkit Ruby SDK

[![Gem Version](https://badge.fury.io/rb/smplkit.svg)](https://rubygems.org/gems/smplkit)
[![CI](https://github.com/smplkit/ruby-sdk/actions/workflows/ci-cd.yml/badge.svg)](https://github.com/smplkit/ruby-sdk/actions/workflows/ci-cd.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

The official Ruby SDK for [smplkit](https://github.com/smplkit), an open-source, self-hosted suite of application infrastructure: **Config**, **Flags**, **Logging**, **Audit** and **Jobs**, with Postgres as the only dependency. The SDK talks to a smplkit server that you run yourself; self-hosting docs are coming soon.

The Ruby SDK mirrors the [Python SDK](https://github.com/smplkit/python-sdk) class-for-class. Ruby-specific deviations are documented in [ADR-046](https://github.com/smplkit/smplkit/blob/main/docs/adrs/ADR-046-ruby-sdk.md).

## Installation

```bash
gem install smplkit
```

Or in a Gemfile:

```ruby
gem "smplkit"
```

Requires Ruby 3.3+.

## Quick start

### Runtime

```ruby
require "smplkit"

Smplkit::Client.open(environment: "production", service: "my-svc") do |client|
  checkout_v2 = client.flags.boolean_flag("checkout-v2", default: false)
  client.wait_until_ready

  client.set_context([Smplkit::Context.new("user", "u-1", plan: "enterprise")]) do
    if checkout_v2.get
      # show new checkout
    end
  end
end
```

### Management

```ruby
manage = Smplkit::ManagementClient.new

flag = manage.flags.new_boolean_flag(
  "checkout-v2", default: false, description: "Controls rollout"
)
flag.add_rule(
  Smplkit::Rule.new("Enable for enterprise users", environment: "production")
               .when("user.plan", Smplkit::Op::EQ, "enterprise")
               .serve(true)
)
flag.save
```

## Configuration

Resolution order, lowest to highest priority:

1. SDK hardcoded defaults
2. `~/.smplkit` config file (with `[common]` and profile sections)
3. `SMPLKIT_*` environment variables
4. Constructor arguments

See [ADR-021](https://github.com/smplkit/smplkit/blob/main/docs/adrs/ADR-021-client-strategy.md) for details.

## Logging adapters

Two adapters ship at launch (per ADR-046 §2.3):

| Adapter           | Covers                                                                  |
|-------------------|-------------------------------------------------------------------------|
| `stdlib-logger`   | Ruby stdlib `Logger` (and Rails via `ActiveSupport::Logger`)            |
| `semantic-logger` | The [`semantic_logger` gem](https://github.com/reidmorrison/semantic_logger) |

Both are auto-loaded by `install` when the corresponding framework is available. To support an additional framework, subclass `Smplkit::Logging::Adapters::Base` and implement the five contract methods (`name`, `discover`, `apply_level`, `install_hook`, `uninstall_hook`), then register before `install`:

```ruby
client.logging.register_adapter(MyFrameworkAdapter.new)
client.logging.install
```

Calling `register_adapter` disables auto-loading — only the adapters you register are used.

## Rails integration

Add the gem and run:

```bash
rails generate smplkit:install
```

This creates `config/initializers/smplkit.rb` with documented examples for the per-request context provider and standard configuration knobs.

## Development

```bash
bundle install
bundle exec rspec        # unit tests — wrapper layer is held to 100% line coverage in CI
bundle exec rubocop      # lint
make generate            # regenerate clients
```

`make generate` shells out to `npx --yes @openapitools/openapi-generator-cli`,
so it requires:

- Node.js 18+ (provides `npx`)
- A JRE 11+ (the openapi-generator JAR runs under Java)

Both are pre-installed on the CI matrix runners. On a developer machine,
install via Homebrew (`brew install node openjdk`) or your distribution's
package manager.

## License

The Ruby SDK is licensed under the [MIT License](LICENSE). The smplkit servers and console are licensed under AGPL-3.0; the SDKs and tools are MIT, so you can use them in applications under any license.

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md). Contributors sign a CLA the first time they open a pull request. Please report security issues privately, as described in [SECURITY.md](https://github.com/smplkit/.github/blob/main/SECURITY.md).
