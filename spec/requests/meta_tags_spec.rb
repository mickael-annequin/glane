require "rails_helper"

RSpec.describe "Meta tags", type: :request do
  before { get new_user_session_path }

  it "sets the page language to French" do
    assert_select "html[lang=fr]"
  end

  it "shows the default description from config/meta.yml" do
    assert_select "meta[name=description][content=?]", DEFAULT_META["meta_description"]
  end

  it "shows the default title for social sharing" do
    assert_select "meta[property='og:title'][content=?]", DEFAULT_META["meta_title"]
  end

  it "uses a full URL for the cover image" do
    assert_select "meta[property='og:image'][content^='http'][content*='cover']"
  end

  it "uses the default title when the page has no title of its own" do
    get new_user_password_path
    assert_select "title", DEFAULT_META["meta_title"]
  end

  it "uses the Glane favicon" do
    assert_select "link[rel=icon][href*='favicon']"
  end

  it "has no Twitter account tag" do
    assert_select "meta[name='twitter:site']", count: 0
  end
end
