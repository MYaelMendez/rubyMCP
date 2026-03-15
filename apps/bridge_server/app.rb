# frozen_string_literal: true

$LOAD_PATH.unshift(File.expand_path("../../lib", __dir__))

require "digest"
require "mcp"
require "rack"
require "rackup"
require_relative "resolver"
require_relative "viewport_registry"

server = MCP::Server.new(name: "mcp_bridge")

resolver = Resolver.new
registry = ViewportRegistry.new

server.define_custom_method(method_name: "viewport.resolve_input") do |params|
  input = params[:input] || params["input"]
  resolver.resolve(input)
end

server.define_custom_method(method_name: "viewport.activate") do |params|
  uri = params[:uri] || params["uri"]
  vp = registry.get(uri)

  raise "viewport_not_found" unless vp

  { ok: true, viewport: vp }
end

server.define_custom_method(method_name: "viewport.capture") do |params|
  uri = params[:uri] || params["uri"]
  { ok: true, uri: uri, resource: "bridge://captures/#{Digest::SHA256.hexdigest(uri.to_s)}.png" }
end

transport = MCP::Server::Transports::StreamableHTTPTransport.new(server, stateless: true)
server.transport = transport

app = proc do |env|
  request = Rack::Request.new(env)
  transport.handle_request(request)
end

rack_app = Rack::Builder.new do
  use(Rack::CommonLogger)
  use(Rack::ShowExceptions)

  run(app)
end

puts <<~MESSAGE
  Starting MCP bridge server on http://0.0.0.0:4567
  Stateless mode — no initialize handshake required.

  Example:
    curl -s http://localhost:4567 \\
      --json '{"jsonrpc":"2.0","id":1,"method":"viewport.resolve_input","params":{"input":"soil"}}'

  Press Ctrl+C to stop.
MESSAGE

Rackup::Handler.get("puma").run(rack_app, Port: 4567, Host: "0.0.0.0")
