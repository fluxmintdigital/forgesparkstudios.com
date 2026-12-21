#!/usr/bin/env ruby
# frozen_string_literal: true

require "json"
require "nokogiri"
require "optparse"
require "yaml"

root = File.expand_path("..", __dir__)
options = { data_dir: File.join(root, "_data"), site_dir: nil }
OptionParser.new do |parser|
  parser.on("--data-dir PATH") { |path| options[:data_dir] = path }
  parser.on("--site-dir PATH") { |path| options[:site_dir] = path }
end.parse!

expected = [
  { "id" => "FS-ART-COCO-CHAWEINER-GRAPHIC", "title" => "Will Someone Ask Me About My Chaweiner?!", "slug" => "will-someone-ask-me-about-my-chaweiner", "property" => "FS-PROP-COCO", "asset" => "FS-ASSET-COCO-CHAWEINER-MEME" },
  { "id" => "FS-ART-IZZY-I-HAVE-CONCERNS", "title" => "I Have Concerns.", "slug" => "i-have-concerns", "property" => "FS-PROP-IZZY", "asset" => "FS-ASSET-IZZY-CONCERNS-MEME" },
  { "id" => "FS-ART-KIWI-RESEARCH-IN-PROGRESS", "title" => "Research in Progress", "slug" => "research-in-progress", "property" => "FS-PROP-KIWI", "asset" => "FS-ASSET-KIWI-RESEARCH-MEME" },
  { "id" => "FS-ART-FREYA-ROYAL-JUDGMENT-IN-PROGRESS", "title" => "Royal Judgment in Progress.", "slug" => "royal-judgment-in-progress", "property" => "FS-PROP-FREYA", "asset" => "FS-ASSET-FREYA-JUDGMENT-MEME" },
  { "id" => "FS-ART-LUCKY-SNACKS-COULD-SOLVE-THIS", "title" => "Snacks Could Solve This.", "slug" => "snacks-could-solve-this", "property" => "FS-PROP-LUCKY", "asset" => "FS-ASSET-LUCKY-SNACKS-MEME" },
  { "id" => "FS-ART-COCO-HEART-OF-STUDIO", "title" => "Heart of the Studio", "slug" => "heart-of-the-studio", "property" => "FS-PROP-COCO", "asset" => "FS-ASSET-COCO-HEART-MEME" },
  { "id" => "FS-ART-IZZY-POOR-DECISION", "title" => "That Seems Like a Poor Decision.", "slug" => "that-seems-like-a-poor-decision", "property" => "FS-PROP-IZZY", "asset" => "FS-ASSET-IZZY-POOR-DECISION-MEME" },
  { "id" => "FS-ART-IZZY-RUN-THIS-HOUSE", "title" => "I’m Small, But I Run This House!", "slug" => "im-small-but-i-run-this-house", "property" => "FS-PROP-IZZY", "asset" => "FS-ASSET-IZZY-RUN-HOUSE-MEME" },
  { "id" => "FS-ART-KIWI-TINY-KITTY-BIG-PLANS", "title" => "Tiny Kitty, Big Plans.", "slug" => "tiny-kitty-big-plans", "property" => "FS-PROP-KIWI", "asset" => "FS-ASSET-KIWI-TINY-PLANS-MEME" },
  { "id" => "FS-ART-KIWI-IF-IT-FITS-I-SITS", "title" => "If It Fits… I Sits.", "slug" => "if-it-fits-i-sits", "property" => "FS-PROP-KIWI", "asset" => "FS-ASSET-KIWI-FITS-MEME" },
  { "id" => "FS-ART-FREYA-ROYAL-NAP", "title" => "Do Not Disturb. (Royal Nap)", "slug" => "do-not-disturb-royal-nap", "property" => "FS-PROP-FREYA", "asset" => "FS-ASSET-FREYA-ROYAL-NAP-MEME" },
  { "id" => "FS-ART-FREYA-FINE-YOU-MAY-PET-ME", "title" => "Fine… You May Pet Me.", "slug" => "fine-you-may-pet-me", "property" => "FS-PROP-FREYA", "asset" => "FS-ASSET-FREYA-PET-MEME" },
  { "id" => "FS-ART-LUCKY-CERTIFIED-GOOD-GIRL", "title" => "Certified Good Girl.", "slug" => "certified-good-girl", "property" => "FS-PROP-LUCKY", "asset" => "FS-ASSET-LUCKY-GOOD-GIRL-MEME" },
  { "id" => "FS-ART-LUCKY-HARD-WORK-NAPPING-DONE", "title" => "Hard Work… (Napping) Done.", "slug" => "hard-work-napping-done", "property" => "FS-PROP-LUCKY", "asset" => "FS-ASSET-LUCKY-NAPPING-MEME" }
].freeze
scenario = { "id" => "FS-ART-KIWI-WHAT-WOULD-KIWI-INVESTIGATE-FIRST", "title" => "Research in Progress: What Would Kiwi Investigate First?", "slug" => "what-would-kiwi-investigate-first", "property" => "FS-PROP-KIWI", "asset" => "FS-ASSET-KIWI-WEB-HERO" }.freeze

load_records = lambda do |name|
  YAML.safe_load_file(File.join(options[:data_dir], "#{name}.yml"), permitted_classes: [], aliases: false)
end
artifacts = load_records.call("artifacts")
assets = load_records.call("assets")
properties = load_records.call("properties")
relationships = load_records.call("relationships")
errors = []
expected_ids = expected.map { |record| record["id"] }
public_sparks = artifacts.select { |record| record["type"] == "Artifact" && record["form"] == "meme" && record["visibility"] == "public" }
scenario_sparks = artifacts.select { |record| record["type"] == "Artifact" && record["form"] == "what-if" && record["visibility"] == "public" }
all_sparks = public_sparks + scenario_sparks
all_fixtures = expected + [scenario]
errors << "Expected one approved public meme Artifact for each of the 14 approved meme Assets" unless public_sparks.map { |record| record["id"] }.sort == expected_ids.sort
errors << "Spark Artifact slugs must be unique" unless expected.map { |record| record["slug"] }.uniq.length == expected.length
errors << "Expected exactly one public What If? Artifact for the Kiwi synthetic scenario" unless scenario_sparks.map { |record| record["id"] } == [scenario["id"]]
errors << "All public Spark slugs must be unique" unless all_sparks.map { |record| record["slug"] }.uniq.length == all_sparks.length
errors << "Every approved meme Asset must have one public Spark Artifact" unless expected.map { |record| record["asset"] }.sort == assets.select { |asset| asset.fetch("path", "").start_with?("/assets/images/memes/") }.map { |asset| asset["id"] }.sort

manifest_path = File.join(root, "ForgeSpark_Studios_Canonical_Architecture_v1.0/24_Reference_Assets/ForgeSpark_Approved_Individual_Memes_v1.0/MEME_ASSET_MANIFEST.json")
approved_assets = JSON.parse(File.read(manifest_path)).fetch("included_files")
expected.each do |fixture|
  artifact = artifacts.find { |record| record["id"] == fixture["id"] }
  unless artifact
    errors << "Missing Artifact #{fixture['id']}"
    next
  end
  errors << "#{fixture['id']}: title, slug, form, Final state, or public visibility is invalid" unless artifact.values_at("title", "slug", "form", "state", "visibility") == [fixture["title"], fixture["slug"], "meme", "Final", "public"]
  property_edges = relationships.select { |edge| edge["source"] == fixture["id"] && edge["type"] == "belongs_to_property" }
  errors << "#{fixture['id']}: expected one correct Character Property relationship" unless property_edges.length == 1 && property_edges.first["target"] == fixture["property"] && properties.any? { |property| property["id"] == fixture["property"] && property["type"] == "Character" }
  asset_edges = relationships.select { |edge| edge["source"] == fixture["id"] && edge["type"] == "uses_asset" }
  asset = assets.find { |record| record["id"] == fixture["asset"] }
  errors << "#{fixture['id']}: expected one correct approved Asset relationship" unless asset_edges.length == 1 && asset_edges.first["target"] == fixture["asset"] && asset && approved_assets.include?(File.basename(asset.fetch("path", "")))
  errors << "#{fixture['id']}: approved Asset file is missing" if asset && !File.file?(File.join(root, asset.fetch("path").delete_prefix("/")))
end

scenario_artifact = artifacts.find { |record| record["id"] == scenario["id"] }
if scenario_artifact
  errors << "Kiwi scenario Artifact identity, form, lifecycle, or visibility is invalid" unless scenario_artifact.values_at("title", "slug", "form", "state", "visibility") == [scenario["title"], scenario["slug"], "what-if", "Final", "public"]
  property_edges = relationships.select { |edge| edge["source"] == scenario["id"] && edge["type"] == "belongs_to_property" }
  errors << "Kiwi scenario must belong to the existing Kiwi Character Property" unless property_edges.length == 1 && property_edges.first["target"] == scenario["property"] && properties.any? { |property| property["id"] == scenario["property"] && property["type"] == "Character" }
  asset_edges = relationships.select { |edge| edge["source"] == scenario["id"] && edge["type"] == "uses_asset" }
  scenario_asset = assets.find { |asset| asset["id"] == scenario["asset"] }
  errors << "Kiwi scenario must use the approved Kiwi website Character Asset" unless asset_edges.length == 1 && asset_edges.first["target"] == scenario["asset"] && scenario_asset && scenario_asset["role"] == "approved-website-character-presentation" && File.file?(File.join(root, scenario_asset.fetch("path").delete_prefix("/")))
end

if options[:site_dir]
  site = options[:site_dir]
  index_path = File.join(site, "sparks/index.html")
  errors << "Missing public Sparks index" unless File.file?(index_path)
  if File.file?(index_path)
    index = Nokogiri::HTML(File.read(index_path))
    errors << "Sparks index must contain one Artifact card per approved work" unless index.css(".spark-card").length == expected.length + 1
    errors << "Sparks index must group works by the five Character Properties" unless index.css(".spark-character-group").length == 5
    expected.each do |fixture|
      errors << "Sparks index lacks #{fixture['slug']}" unless index.css("a[href='/sparks/#{fixture['slug']}/']").any?
    end
    errors << "Sparks index lacks the Kiwi synthetic scenario" unless index.css("a[href='/sparks/#{scenario['slug']}/']").any?
    kiwi_group = index.css(".spark-character-group").find { |group| group.at_css("#spark-group-kiwi") }
    errors << "Kiwi synthetic scenario is not grouped with Kiwi's related Sparks" unless kiwi_group && kiwi_group.css("a[href='/sparks/#{scenario['slug']}/']").any? && kiwi_group.css(".spark-card__form").any? { |label| label.text.include?("Synthetic scenario") }
  end
  (expected + [scenario]).each do |fixture|
    route = File.join(site, "sparks", fixture["slug"], "index.html")
    unless File.file?(route)
      errors << "Missing Spark detail route /sparks/#{fixture['slug']}/"
      next
    end
    doc = Nokogiri::HTML(File.read(route))
    errors << "/sparks/#{fixture['slug']}/: title or approved image is missing" unless doc.css("h1").one? && doc.at_css("h1").text.strip == fixture["title"] && doc.css(".spark-detail__art img[src]").any?
    errors << "/sparks/#{fixture['slug']}/: missing Character relationship link" unless doc.css("a[href^='/characters/']").any?
    errors << "/sparks/#{fixture['slug']}/: missing Sparks return link" unless doc.css("a[href='/sparks/']").any?
    related_things = doc.css(".related-things__list a").length
    errors << "/sparks/#{fixture['slug']}/: related Things do not match Artifact relationships" unless (fixture["id"] == "FS-ART-COCO-CHAWEINER-GRAPHIC" && related_things == 5) || (fixture["id"] != "FS-ART-COCO-CHAWEINER-GRAPHIC" && related_things.zero?)
    expected_related_sparks = all_fixtures.count { |item| item["property"] == fixture["property"] } - 1
    errors << "/sparks/#{fixture['slug']}/: same-Character Spark links are incomplete" unless doc.css(".related-sparks ul li").length == expected_related_sparks
  end
  scenario_route = File.join(site, "sparks", scenario["slug"], "index.html")
  if File.file?(scenario_route)
    doc = Nokogiri::HTML(File.read(scenario_route))
    text = doc.text.gsub(/\s+/, " ").strip
    disclosure = doc.at_css(".synthetic-disclosure")
    required_disclosure = "Kiwi did not physically participate. This is a structured hypothetical exploration, not observed animal-behavior data."
    errors << "Kiwi scenario disclosure is missing or unclear" unless disclosure && disclosure.at_css(".eyebrow")&.text&.strip == "Synthetic scenario" && disclosure.text.gsub(/\s+/, " ").include?(required_disclosure)
    errors << "Kiwi scenario disclosure must appear before its artwork" unless disclosure && doc.at_css(".spark-detail__heading")&.next_element == disclosure && disclosure.next_element&.name == "figure"
    required_content = ["The five contenders", "Open cardboard box", "Soft fleece ball", "Reflective metal bowl", "Crinkle ball", "Wooden geometric object", "Synthetic observation record", "Simulated result", "What this scenario can and cannot say", "Synthetic only"]
    errors << "Kiwi scenario content is incomplete" unless required_content.all? { |phrase| text.include?(phrase) }
    errors << "Unsupported cat preference claim remains in the Kiwi scenario" if text.match?(/young cats commonly show interest|cats commonly prefer/i) || (text.match?(/the real Kiwi prefers/i) && !text.match?(/cannot say[^.]*the real Kiwi prefers/i))
    errors << "Kiwi scenario contains a physical participation assertion" if text.match?(/Kiwi (?:physically )?participated\b(?!\. This is)/i) && !text.include?("cannot say Kiwi participated")
    errors << "Kiwi scenario must not be treated as a Product Artifact" unless doc.css(".related-things__list a").empty?
    errors << "Kiwi scenario must link to the existing Research in Progress Spark" unless doc.css(".related-sparks a[href='/sparks/research-in-progress/']").any?
  end
  errors << "Experiments route was created for the synthetic scenario" if File.file?(File.join(site, "experiments/index.html"))
  %w[coco izzy kiwi freya lucky].each do |slug|
    route = File.join(site, "characters", slug, "index.html")
    next unless File.file?(route)
    doc = Nokogiri::HTML(File.read(route))
    property = properties.find { |record| record["slug"] == slug }
    expected_character_sparks = all_fixtures.select { |record| record["property"] == property["id"] }
    links = doc.css(".character-sparks a[href^='/sparks/']").map { |anchor| anchor["href"] }
    expected_routes = expected_character_sparks.map { |record| "/sparks/#{record['slug']}/" }
    errors << "/characters/#{slug}/: Spark links do not match Character relationships" unless links.sort == expected_routes.sort
    spark_asset_paths = expected_character_sparks.filter_map do |record|
      asset = assets.find { |item| item["id"] == record["asset"] }
      asset["path"] if asset && asset.fetch("path", "").start_with?("/assets/images/memes/")
    end
    errors << "/characters/#{slug}/: Spark artwork is duplicated on the Character page" if doc.css("img").any? { |image| spark_asset_paths.include?(image["src"]) }
    expected_products = relationships.count do |edge|
      edge["type"] == "commercialized_as" && expected_character_sparks.any? { |spark| edge["source"] == spark["id"] }
    end
    errors << "/characters/#{slug}/: Product links do not match Artifact relationships" unless doc.css(".related-things__list a").length == expected_products
  end
end

abort errors.uniq.join("\n") unless errors.empty?
puts "Sparks valid: 14 approved meme Artifacts and one Kiwi What If? Artifact, Character/Asset relationships, and #{options[:site_dir] ? 'all public routes' : 'canonical data' } verified."
