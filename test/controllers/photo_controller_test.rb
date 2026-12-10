
require "test_helper"

class PhotoControllerTest < ActionDispatch::IntegrationTest
  FakeResponse = Struct.new(:success, :parsed_response) do
    def success?
      success
    end
  end

  FakeClient = Struct.new(:response) do
    def collection_photos(_collection_id)
      response
    end
  end

  def with_fake_unsplash_response(response)
    original_new = UnsplashClient.method(:new)
    fake_client = FakeClient.new(response)

    UnsplashClient.define_singleton_method(:new) { fake_client }

    yield
  ensure
    UnsplashClient.define_singleton_method(:new, original_new)
  end

  test "should get index" do
    get photo_index_url

    assert_response :success
  end

  test "should display photos from a valid collection" do
    photos = [
      {
        "urls" => { "small" => "https://images.unsplash.com/photo.jpg" },
        "alt_description" => "A mountain",
        "user" => {
          "name" => "Test Photographer",
          "links" => { "html" => "https://unsplash.com/@test" }
        }
      }
    ]

    response = FakeResponse.new(true, photos)

    with_fake_unsplash_response(response) do
      get photo_index_url, params: { collection_id: "1319040" }
    end

    assert_response :success
    assert_select "img", count: 1
    assert_select "p", text: /Test Photographer/
  end

  test "should reject an invalid collection ID" do
    get photo_index_url, params: { collection_id: "invalid id!" }

    assert_response :success
    assert_select "p", text: "Please enter a valid collection ID."
  end

  test "should display an error when Unsplash request fails" do
    response = FakeResponse.new(false, {})

    with_fake_unsplash_response(response) do
      get photo_index_url, params: { collection_id: "1319040" }
    end

    assert_response :success
    assert_select "p", text: /Unable to retrive photos/
  end
end
