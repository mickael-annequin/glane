require "rails_helper"

RSpec.describe "PWA", type: :request do
  it "serves the manifest with the Glane name, colour and icons, without signing in" do
    get pwa_manifest_path(format: :json)
    manifest = JSON.parse(response.body)
    expect(manifest["name"]).to eq("Glane")
    expect(manifest["theme_color"]).to eq("#692475")
    expect(manifest["description"]).to eq("Partagez et réservez des dons alimentaires entre structures solidaires.")
    expect(manifest["icons"].map { |icon| icon["sizes"] }).to include("192x192", "512x512")
  end

  it "links the manifest in the layout" do
    get new_user_session_path
    assert_select "link[rel=manifest][href=?]", "/manifest.json"
  end

  it "links the iPhone and browser tab icons" do
    get new_user_session_path
    assert_select "link[rel=apple-touch-icon][sizes='180x180'][href*='icons/apple-touch-icon']"
    assert_select "link[rel=icon][sizes='32x32'][href*='icons/favicon-32x32']"
    assert_select "link[rel=icon][sizes='16x16'][href*='icons/favicon-16x16']"
  end

  it "uses a short name for the iPhone home screen" do
    get new_user_session_path
    assert_select "meta[name='apple-mobile-web-app-title'][content=?]", "Glane"
  end
end
