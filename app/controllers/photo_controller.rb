class PhotoController < ApplicationController
  def index
    @photos = []
    @collection_id = params[:collection_id].to_s.strip

    return if @collection_id.blank?

    unless @collection_id.match?(/\A[a-zA-Z0-9_-]+\z/)
     @error_message = "Please enter a valid collection ID."
      return
    end

    response = UnsplashClient.new.collection_photos(@collection_id)
    if response.success?
      @photos = response.parsed_response
    else
      @error_message = "Unable to retrive photos. Check the collection ID and try again."
    end
  rescue HTTParty::Error, SocketError
    @error_message = "Unable to connect to Unplash. Please try again."
  end
end
