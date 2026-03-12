# frozen_string_literal: true

class ViewportRegistry
  def initialize
    @viewports = {
      "viewport://privateclient/terminal" => {
        id: "terminal",
        tools: [
          "bridge.sync_atproto",
          "resolver.status",
        ],
      },
      "viewport://privateclient/planet" => {
        id: "planet",
        tools: [
          "planet.query_biomass",
          "planet.get_soil_telemetry",
        ],
      },
      "viewport://ae.store/packs/featured" => {
        id: "store",
        tools: [
          "agent.purchase",
          "store.check_inventory",
        ],
      },
      "viewport://social.bridge/atproto" => {
        id: "social",
        tools: [
          "atproto.post",
          "atproto.resolve_handle",
        ],
      },
    }
  end

  def get(uri)
    @viewports[uri]
  end
end
