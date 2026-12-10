class UnsplashClient
  include HTTParty

  base_uri "https://api.unsplash.com"

  def initialize
    @headers = {
      "Authorization" => "Client-ID #{Rails.application.credentials.dig(:unsplash, :access_key)}"
    }
  end

  def collection_photos(collection_id)
    self.class.get(
      "/collections/#{collection_id}/photos",
      headers: @headers,
      query: { per_page: 20 }
    )
  end
end
