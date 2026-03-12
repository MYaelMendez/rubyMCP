# frozen_string_literal: true

class Resolver
  def resolve(input)
    s = input.to_s.downcase

    if s.include?("soil") || s.include?("tierra")
      return {
        intent: "commerce.intent",
        uri: "viewport://ae.store/packs/featured",
      }
    end

    if s.include?("planet") || s.include?("biomasa")
      return {
        intent: "navigation.intent",
        uri: "viewport://privateclient/planet",
      }
    end

    if s.include?("bluesky") || s.include?("post")
      return {
        intent: "social.intent",
        uri: "viewport://social.bridge/atproto",
      }
    end

    {
      intent: "terminal.intent",
      uri: "viewport://privateclient/terminal",
    }
  end
end
