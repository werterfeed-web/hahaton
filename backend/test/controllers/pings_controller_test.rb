require "test_helper"

class PingsControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get pings_show_url
    assert_response :success
  end
end
