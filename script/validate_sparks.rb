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
concern_index = { "id" => "FS-ART-IZZY-CONCERN-INDEX", "title" => "What If Concern Were a Measurement System?", "slug" => "what-if-concern-were-a-measurement-system", "property" => "FS-PROP-IZZY", "asset" => "FS-ASSET-IZZY-WEB-HERO" }.freeze
royal_approval = { "id" => "FS-ART-FREYA-ROYAL-APPROVAL-CERTIFICATION", "title" => "What If Royal Approval Required Certification?", "slug" => "what-if-royal-approval-required-certification", "property" => "FS-PROP-FREYA", "asset" => "FS-ASSET-FREYA-WEB-HERO" }.freeze
snack_protocol = { "id" => "FS-ART-LUCKY-SNACK-TROUBLESHOOTING-PROTOCOL", "title" => "What If Snacks Were a Legitimate Troubleshooting Method?", "slug" => "what-if-snacks-were-a-legitimate-troubleshooting-method", "property" => "FS-PROP-LUCKY", "asset" => "FS-ASSET-LUCKY-WEB-HERO" }.freeze
chaweiner_classification = { "id" => "FS-ART-COCO-CHAWEINER-DESIGN-CLASSIFICATION", "title" => "What If Chaweiner Were a Formal Design Classification?", "slug" => "what-if-chaweiner-were-a-formal-design-classification", "property" => "FS-PROP-COCO", "asset" => "FS-ASSET-COCO-WEB-HERO" }.freeze
sideways_fixtures = [
  { "id" => "FS-ART-IZZY-THE-LOOK-BEFORE-THE-PROBLEM", "title" => "The Problem Usually Starts Before Izzy Looks Concerned", "slug" => "the-problem-usually-starts-before-izzy-looks-concerned", "property" => "FS-PROP-IZZY", "asset" => "FS-ASSET-IZZY-WEB-HERO", "companion" => "FS-ART-IZZY-I-HAVE-CONCERNS", "disclosure" => "This is a creative interpretation of Izzy's approved concern and judgment lane, not a claim about an observed real event." },
  { "id" => "FS-ART-KIWI-THE-BOX-IS-NOT-THE-POINT", "title" => "The Box Is Not the Point", "slug" => "the-box-is-not-the-point", "property" => "FS-PROP-KIWI", "asset" => "FS-ASSET-KIWI-WEB-HERO", "companion" => "FS-ART-KIWI-RESEARCH-IN-PROGRESS", "disclosure" => "This is a creative interpretation. It does not claim Kiwi behaved this way or make a factual claim about animal cognition." },
  { "id" => "FS-ART-COCO-EVERY-CONVERSATION-HAS-AN-OPENING", "title" => "Every Conversation Has an Opening", "slug" => "every-conversation-has-an-opening", "property" => "FS-PROP-COCO", "asset" => "FS-ASSET-COCO-WEB-HERO", "companion" => "FS-ART-COCO-HEART-OF-STUDIO", "disclosure" => "This is a creative interpretation based on Coco's established self-promotional lane, not a claim about an actual observed conversation." },
  { "id" => "FS-ART-FREYA-THE-EXPENSIVE-OPTION-IS-NOT-AUTHORITY", "title" => "The Expensive Option Is Not an Authority", "slug" => "the-expensive-option-is-not-an-authority", "property" => "FS-PROP-FREYA", "asset" => "FS-ASSET-FREYA-WEB-HERO", "companion" => "FS-ART-FREYA-ROYAL-JUDGMENT-IN-PROGRESS", "disclosure" => "This is an interpretive creative piece based on Freya's established regal-judgment lane, not a claim about an observed purchase, preference, or real event." },
  { "id" => "FS-ART-LUCKY-SOMETIMES-THE-JOB-IS-BEING-THERE", "title" => "Sometimes the Job Is Just Being There", "slug" => "sometimes-the-job-is-just-being-there", "property" => "FS-PROP-LUCKY", "asset" => "FS-ASSET-LUCKY-WEB-HERO", "companion" => "FS-ART-LUCKY-CERTIFIED-GOOD-GIRL", "disclosure" => "This is an interpretive creative piece based on Lucky's established loyal-companion lane, not a claim about a specific observed event or Lucky's internal state." }
].freeze
what_if_fixtures = [scenario, concern_index, royal_approval, snack_protocol, chaweiner_classification].freeze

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
sideways_sparks = artifacts.select { |record| record["type"] == "Artifact" && record["form"] == "sideways-observation" && record["visibility"] == "public" }
all_sparks = public_sparks + scenario_sparks + sideways_sparks
all_fixtures = expected + what_if_fixtures + sideways_fixtures
errors << "Expected one approved public meme Artifact for each of the 14 approved meme Assets" unless public_sparks.map { |record| record["id"] }.sort == expected_ids.sort
errors << "Spark Artifact slugs must be unique" unless expected.map { |record| record["slug"] }.uniq.length == expected.length
errors << "Expected exactly the Kiwi synthetic and Izzy fictional public What If? Artifacts" unless scenario_sparks.map { |record| record["id"] }.sort == what_if_fixtures.map { |record| record["id"] }.sort
errors << "Expected exactly the three public Sideways Observation pilot Artifacts" unless sideways_sparks.map { |record| record["id"] }.sort == sideways_fixtures.map { |record| record["id"] }.sort
errors << "Sideways Observation pilot slugs must be unique" unless sideways_fixtures.map { |record| record["slug"] }.uniq.length == sideways_fixtures.length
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

concern_artifact = artifacts.find { |record| record["id"] == concern_index["id"] }
if concern_artifact
  errors << "Izzy Concern Index Artifact identity, form, lifecycle, or visibility is invalid" unless concern_artifact.values_at("title", "slug", "form", "state", "visibility") == [concern_index["title"], concern_index["slug"], "what-if", "Final", "public"]
  property_edges = relationships.select { |edge| edge["source"] == concern_index["id"] && edge["type"] == "belongs_to_property" }
  errors << "Izzy Concern Index must belong to the existing Izzy Character Property" unless property_edges.length == 1 && property_edges.first["target"] == concern_index["property"] && properties.any? { |property| property["id"] == concern_index["property"] && property["type"] == "Character" }
  asset_edges = relationships.select { |edge| edge["source"] == concern_index["id"] && edge["type"] == "uses_asset" }
  concern_asset = assets.find { |asset| asset["id"] == concern_index["asset"] }
  errors << "Izzy Concern Index must use the approved Izzy website Character Asset" unless asset_edges.length == 1 && asset_edges.first["target"] == concern_index["asset"] && concern_asset && concern_asset["role"] == "approved-website-character-presentation" && File.file?(File.join(root, concern_asset.fetch("path").delete_prefix("/")))
  companion_edges = relationships.select { |edge| edge["source"] == concern_index["id"] && edge["type"] == "companion_to" }
  errors << "Izzy Concern Index companion relationship must point to the existing I Have Concerns Artifact" unless companion_edges.length == 1 && companion_edges.first["target"] == "FS-ART-IZZY-I-HAVE-CONCERNS"
end

royal_artifact = artifacts.find { |record| record["id"] == royal_approval["id"] }
if royal_artifact
  errors << "Royal Approval Certification Artifact identity, form, lifecycle, or visibility is invalid" unless royal_artifact.values_at("title", "slug", "form", "state", "visibility") == [royal_approval["title"], royal_approval["slug"], "what-if", "Final", "public"]
  property_edges = relationships.select { |edge| edge["source"] == royal_approval["id"] && edge["type"] == "belongs_to_property" }
  errors << "Royal Approval Certification must belong to the existing Freya Character Property" unless property_edges.length == 1 && property_edges.first["target"] == royal_approval["property"] && properties.any? { |property| property["id"] == royal_approval["property"] && property["type"] == "Character" }
  asset_edges = relationships.select { |edge| edge["source"] == royal_approval["id"] && edge["type"] == "uses_asset" }
  royal_asset = assets.find { |asset| asset["id"] == royal_approval["asset"] }
  errors << "Royal Approval Certification must use the approved Freya website Character Asset" unless asset_edges.length == 1 && asset_edges.first["target"] == royal_approval["asset"] && royal_asset && royal_asset["role"] == "approved-website-character-presentation" && File.file?(File.join(root, royal_asset.fetch("path").delete_prefix("/")))
  companion_edges = relationships.select { |edge| edge["source"] == royal_approval["id"] && edge["type"] == "companion_to" }
  errors << "Royal Approval Certification companion relationship must point to Royal Judgment in Progress" unless companion_edges.length == 1 && companion_edges.first["target"] == "FS-ART-FREYA-ROYAL-JUDGMENT-IN-PROGRESS"
end

snack_artifact = artifacts.find { |record| record["id"] == snack_protocol["id"] }
if snack_artifact
  errors << "Snack-Based Troubleshooting Protocol Artifact identity, form, lifecycle, or visibility is invalid" unless snack_artifact.values_at("title", "slug", "form", "state", "visibility") == [snack_protocol["title"], snack_protocol["slug"], "what-if", "Final", "public"]
  property_edges = relationships.select { |edge| edge["source"] == snack_protocol["id"] && edge["type"] == "belongs_to_property" }
  errors << "Snack-Based Troubleshooting Protocol must belong to the existing Lucky Character Property" unless property_edges.length == 1 && property_edges.first["target"] == snack_protocol["property"] && properties.any? { |property| property["id"] == snack_protocol["property"] && property["type"] == "Character" }
  asset_edges = relationships.select { |edge| edge["source"] == snack_protocol["id"] && edge["type"] == "uses_asset" }
  snack_asset = assets.find { |asset| asset["id"] == snack_protocol["asset"] }
  errors << "Snack-Based Troubleshooting Protocol must use the approved Lucky website Character Asset" unless asset_edges.length == 1 && asset_edges.first["target"] == snack_protocol["asset"] && snack_asset && snack_asset["role"] == "approved-website-character-presentation" && File.file?(File.join(root, snack_asset.fetch("path").delete_prefix("/")))
  companion_edges = relationships.select { |edge| edge["source"] == snack_protocol["id"] && edge["type"] == "companion_to" }
  errors << "Snack-Based Troubleshooting Protocol companion relationship must point to Snacks Could Solve This" unless companion_edges.length == 1 && companion_edges.first["target"] == "FS-ART-LUCKY-SNACKS-COULD-SOLVE-THIS"
end

chaweiner_artifact = artifacts.find { |record| record["id"] == chaweiner_classification["id"] }
if chaweiner_artifact
  errors << "Chaweiner Design Classification Artifact identity, form, lifecycle, or visibility is invalid" unless chaweiner_artifact.values_at("title", "slug", "form", "state", "visibility") == [chaweiner_classification["title"], chaweiner_classification["slug"], "what-if", "Final", "public"]
  property_edges = relationships.select { |edge| edge["source"] == chaweiner_classification["id"] && edge["type"] == "belongs_to_property" }
  errors << "Chaweiner Design Classification must belong to the existing Coco Character Property" unless property_edges.length == 1 && property_edges.first["target"] == chaweiner_classification["property"] && properties.any? { |property| property["id"] == chaweiner_classification["property"] && property["type"] == "Character" }
  asset_edges = relationships.select { |edge| edge["source"] == chaweiner_classification["id"] && edge["type"] == "uses_asset" }
  classification_asset = assets.find { |asset| asset["id"] == chaweiner_classification["asset"] }
  errors << "Chaweiner Design Classification must use the approved Coco website Character Asset" unless asset_edges.length == 1 && asset_edges.first["target"] == chaweiner_classification["asset"] && classification_asset && classification_asset["role"] == "approved-website-character-presentation" && File.file?(File.join(root, classification_asset.fetch("path").delete_prefix("/")))
  companion_edges = relationships.select { |edge| edge["source"] == chaweiner_classification["id"] && edge["type"] == "companion_to" }
  errors << "Chaweiner Design Classification companion relationship must point to the existing Chaweiner Artifact" unless companion_edges.length == 1 && companion_edges.first["target"] == "FS-ART-COCO-CHAWEINER-GRAPHIC"
  errors << "Chaweiner Products must remain attached only to their canonical source Artifact" if relationships.any? { |edge| edge["source"] == chaweiner_classification["id"] && edge["type"] == "commercialized_as" }
end

sideways_fixtures.each do |fixture|
  artifact = artifacts.find { |record| record["id"] == fixture["id"] }
  unless artifact
    errors << "Missing Sideways Observation Artifact #{fixture['id']}"
    next
  end
  errors << "#{fixture['id']}: form, title, slug, Final state, or public visibility is invalid" unless artifact.values_at("title", "slug", "form", "state", "visibility") == [fixture["title"], fixture["slug"], "sideways-observation", "Final", "public"]
  property_edges = relationships.select { |edge| edge["source"] == fixture["id"] && edge["type"] == "belongs_to_property" }
  errors << "#{fixture['id']}: Character Property relationship is missing or invalid" unless property_edges.length == 1 && property_edges.first["target"] == fixture["property"] && properties.any? { |property| property["id"] == fixture["property"] && property["type"] == "Character" }
  asset_edges = relationships.select { |edge| edge["source"] == fixture["id"] && edge["type"] == "uses_asset" }
  asset = assets.find { |record| record["id"] == fixture["asset"] }
  errors << "#{fixture['id']}: approved Character Asset relationship is missing or invalid" unless asset_edges.length == 1 && asset_edges.first["target"] == fixture["asset"] && asset && asset["role"] == "approved-website-character-presentation" && File.file?(File.join(root, asset.fetch("path").delete_prefix("/")))
  companion_edges = relationships.select { |edge| edge["source"] == fixture["id"] && edge["type"] == "companion_to" }
  errors << "#{fixture['id']}: companion relationship is missing or invalid" unless companion_edges.length == 1 && companion_edges.first["target"] == fixture["companion"]
  errors << "#{fixture['id']}: Products must remain attached to their existing canonical Artifact" if relationships.any? { |edge| edge["source"] == fixture["id"] && edge["type"] == "commercialized_as" }
end

if options[:site_dir]
  site = options[:site_dir]
  index_path = File.join(site, "sparks/index.html")
  errors << "Missing public Sparks index" unless File.file?(index_path)
  if File.file?(index_path)
    index = Nokogiri::HTML(File.read(index_path))
    errors << "Sparks index must contain one Artifact card per qualified public work" unless index.css(".spark-card").length == all_fixtures.length
    errors << "Sparks index must group works by the five Character Properties" unless index.css(".spark-character-group").length == 5
    errors << "Sparks index must contain #{sideways_fixtures.length} Sideways Observation cards" unless index.css(".spark-card__form").count { |label| label.text.strip == "Sideways Observation" } == sideways_fixtures.length
    expected.each do |fixture|
      errors << "Sparks index lacks #{fixture['slug']}" unless index.css("a[href='/sparks/#{fixture['slug']}/']").any?
    end
    errors << "Sparks index lacks the Kiwi synthetic scenario" unless index.css("a[href='/sparks/#{scenario['slug']}/']").any?
    kiwi_group = index.css(".spark-character-group").find { |group| group.at_css("#spark-group-kiwi") }
    errors << "Kiwi synthetic scenario is not grouped with Kiwi's related Sparks" unless kiwi_group && kiwi_group.css("a[href='/sparks/#{scenario['slug']}/']").any? && kiwi_group.css(".spark-card__form").any? { |label| label.text.include?("Synthetic scenario") }
    izzy_group = index.css(".spark-character-group").find { |group| group.at_css("#spark-group-izzy") }
    errors << "Izzy Concern Index is not grouped with Izzy's related Sparks" unless izzy_group && izzy_group.css("a[href='/sparks/#{concern_index['slug']}/']").any? && izzy_group.css(".spark-card__form").any? { |label| label.text.include?("Fictional framework") }
    freya_group = index.css(".spark-character-group").find { |group| group.at_css("#spark-group-freya") }
    errors << "Royal Approval Certification is not grouped with Freya's related Sparks" unless freya_group && freya_group.css("a[href='/sparks/#{royal_approval['slug']}/']").any? && freya_group.css(".spark-card__form").any? { |label| label.text.include?("Fictional framework") }
    lucky_group = index.css(".spark-character-group").find { |group| group.at_css("#spark-group-lucky") }
    errors << "Snack-Based Troubleshooting Protocol is not grouped with Lucky's related Sparks" unless lucky_group && lucky_group.css("a[href='/sparks/#{snack_protocol['slug']}/']").any? && lucky_group.css(".spark-card__form").any? { |label| label.text.include?("Fictional framework") }
    coco_group = index.css(".spark-character-group").find { |group| group.at_css("#spark-group-coco") }
    errors << "Chaweiner Design Classification is not grouped with Coco's related Sparks" unless coco_group && coco_group.css("a[href='/sparks/#{chaweiner_classification['slug']}/']").any? && coco_group.css(".spark-card__form").any? { |label| label.text.include?("Fictional framework") }
  end
  all_fixtures.each do |fixture|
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
    companion_targets = relationships.select { |edge| edge["source"] == fixture["id"] && edge["type"] == "companion_to" }.map { |edge| edge["target"] }
    expected_related_sparks = all_fixtures.count { |item| item["property"] == fixture["property"] && item["id"] != fixture["id"] && !companion_targets.include?(item["id"]) }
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
  concern_route = File.join(site, "sparks", concern_index["slug"], "index.html")
  if File.file?(concern_route)
    doc = Nokogiri::HTML(File.read(concern_route))
    text = doc.text.gsub(/\s+/, " ").strip
    disclosure = doc.at_css(".fictional-disclosure")
    required_disclosure = "The Izzy Concern Index is a humorous ForgeSpark concept. It is not a safety, engineering, behavioral, or scientific measurement system, and Izzy did not evaluate the scenarios described here."
    errors << "Izzy Concern Index fictional disclosure is missing or unclear" unless disclosure && disclosure.at_css(".eyebrow")&.text&.strip == "Fictional framework" && disclosure.text.gsub(/\s+/, " ").include?(required_disclosure)
    errors << "Izzy fictional disclosure must appear before its artwork" unless disclosure && doc.at_css(".spark-detail__heading")&.next_element == disclosure && disclosure.next_element&.name == "figure"
    required_content = ["ICI-0", "ICI-1", "ICI-2", "ICI-3", "ICI-4", "ICI-5", "The empty box", "The unidentified noise", "The instruction manual", "I saw this on YouTube", "Hold my drink", "What we can claim", "We cannot claim"]
    errors << "Izzy Concern Index content is incomplete" unless required_content.all? { |phrase| text.include?(phrase) }
    errors << "Izzy Concern Index must not claim real measurement, evaluation, or scientific validity" if text.match?(/ForgeSpark (?:actually )?measured Izzy's concern|Izzy actually evaluated these situations|the Index has scientific validity/i)
    errors << "Izzy Concern Index companion Artifact link is missing" unless doc.css(".artifact-companions a[href='/sparks/i-have-concerns/']").any?
    errors << "Izzy Concern Index must not fabricate Product links" unless doc.css(".related-things__list a").empty?
  end
  royal_route = File.join(site, "sparks", royal_approval["slug"], "index.html")
  if File.file?(royal_route)
    doc = Nokogiri::HTML(File.read(royal_route))
    text = doc.text.gsub(/\s+/, " ").strip
    disclosure = doc.at_css(".fictional-disclosure")
    required_disclosure = "The Royal Approval Certification is a humorous ForgeSpark concept. It is not an animal-behavior, veterinary, product-testing, or real certification system, and Freya did not evaluate the scenarios described here."
    errors << "Royal Approval Certification fictional disclosure is missing or unclear" unless disclosure && disclosure.at_css(".eyebrow")&.text&.strip == "Fictional framework" && disclosure.text.gsub(/\s+/, " ").include?(required_disclosure)
    errors << "Royal Approval Certification disclosure must appear before its artwork" unless disclosure && doc.at_css(".spark-detail__heading")&.next_element == disclosure && disclosure.next_element&.name == "figure"
    required_content = ["RAC-P", "RAC-C", "RAC-A", "RAC-R", "RAC-D", "Folded blanket on the sofa", "Expensive cat bed", "Sunny windowsill", "Newly washed blanket", "Laptop keyboard", "Certification rules", "Important limitation", "The standards are published"]
    errors << "Royal Approval Certification content is incomplete" unless required_content.all? { |phrase| text.include?(phrase) }
    errors << "Royal Approval Certification must not claim a real evaluation or approval" if text.match?(/Freya actually (?:evaluated|approved|certified)|Freya-approved product/i)
    errors << "Royal Approval Certification companion Artifact link is missing" unless doc.css(".artifact-companions a[href='/sparks/royal-judgment-in-progress/']").any?
    errors << "Royal Approval Certification must not fabricate Product links" unless doc.css(".related-things__list a").empty?
  end
  snack_route = File.join(site, "sparks", snack_protocol["slug"], "index.html")
  if File.file?(snack_route)
    doc = Nokogiri::HTML(File.read(snack_route))
    text = doc.text.gsub(/\s+/, " ").strip
    disclosure = doc.at_css(".fictional-disclosure")
    required_disclosure = "The Snack-Based Troubleshooting Protocol is a humorous ForgeSpark concept. It is not an engineering, diagnostic, medical, nutritional, or safety procedure, and Lucky did not evaluate the scenarios described here."
    errors << "Snack-Based Troubleshooting Protocol fictional disclosure is missing or unclear" unless disclosure && disclosure.at_css(".eyebrow")&.text&.strip == "Fictional framework" && disclosure.text.gsub(/\s+/, " ").include?(required_disclosure)
    errors << "Snack-Based Troubleshooting Protocol disclosure must appear before its artwork" unless disclosure && doc.at_css(".spark-detail__heading")&.next_element == disclosure && disclosure.next_element&.name == "figure"
    required_content = ["Step 1 — Identify the Problem", "Snack-compatible examples", "Not snack-compatible", "Establish the Baseline", "Model A — Human Intervention", "Model B — Lucky Intervention", "SBTP-A", "SBTP-B", "SBTP-C", "SBTP-D", "Printer failure", "Furniture assembly", "Creative block", "Lucky has not had a snack recently", "Protocol constraints", "Correlation is not causation", "We cannot claim"]
    errors << "Snack-Based Troubleshooting Protocol content is incomplete" unless required_content.all? { |phrase| text.include?(phrase) }
    positive_claim_text = text.split(/(?<=[.!?])\s+/).reject { |sentence| sentence.match?(/cannot claim|not an engineering|did not evaluate/i) }.join(" ")
    errors << "Snack-Based Troubleshooting Protocol must not claim actual Lucky participation or technical efficacy" if positive_claim_text.match?(/Lucky actually (?:evaluated|participated|developed)|snacks (?:actually )?(?:repair|fix) technical systems/i)
    errors << "Snack-Based Troubleshooting Protocol companion Artifact link is missing" unless doc.css(".artifact-companions a[href='/sparks/snacks-could-solve-this/']").any?
    errors << "Snack-Based Troubleshooting Protocol must not fabricate Product links" unless doc.css(".related-things__list a").empty?
  end
  chaweiner_route = File.join(site, "sparks", chaweiner_classification["slug"], "index.html")
  if File.file?(chaweiner_route)
    doc = Nokogiri::HTML(File.read(chaweiner_route))
    text = doc.text.gsub(/\s+/, " ").strip
    disclosure = doc.at_css(".fictional-disclosure")
    required_disclosure = "The Chaweiner Design Classification is a humorous ForgeSpark concept. It is not a recognized breed, veterinary, genetic, breeding, or kennel-club standard."
    errors << "Chaweiner Design Classification fictional disclosure is missing or unclear" unless disclosure && disclosure.at_css(".eyebrow")&.text&.strip == "Fictional framework" && disclosure.text.gsub(/\s+/, " ").include?(required_disclosure)
    errors << "Chaweiner Design Classification disclosure must appear before its artwork" unless disclosure && doc.at_css(".spark-detail__heading")&.next_element == disclosure && disclosure.next_element&.name == "figure"
    required_content = ["CD-01 — Chaweiner", "Overall length", "Vertical economy", "Ear architecture", "Facial expression", "Confidence-to-mass ratio", "CD-01A", "CD-01B", "CD-01C", "Companion Mode", "Snack Detection Mode", "Lap Compatibility", "Surveillance Mode", "Nonconforming configurations", "Worked evaluation — Coco", "The standard was built around him", "Reality first. Terminology afterward.", "What we can claim"]
    errors << "Chaweiner Design Classification content is incomplete" unless required_content.all? { |phrase| text.include?(phrase) }
    positive_claim_text = text.split(/(?<=[.!?])\s+/).reject { |sentence| sentence.match?(/cannot claim|not a recognized|not a veterinary|not an engineering/i) }.join(" ")
    errors << "Chaweiner Design Classification must not claim recognized breed or veterinary authority" if positive_claim_text.match?(/Chaweiner is (?:an )?officially recognized breed|this (?:is|constitutes) a veterinary standard|the classification has veterinary (?:or genetic )?validity/i)
    errors << "Chaweiner Design Classification companion Artifact link is missing" unless doc.css(".artifact-companions a[href='/sparks/will-someone-ask-me-about-my-chaweiner/']").any?
    errors << "Chaweiner Design Classification must not acquire Product links" unless doc.css(".related-things__list a").empty?
  end
  sideways_fixtures.each do |fixture|
    route = File.join(site, "sparks", fixture["slug"], "index.html")
    unless File.file?(route)
      errors << "Missing Sideways Observation route /sparks/#{fixture['slug']}/"
      next
    end
    doc = Nokogiri::HTML(File.read(route))
    text = doc.text.gsub(/\s+/, " ").strip
    disclosure = doc.at_css(".interpretive-disclosure")
    errors << "/sparks/#{fixture['slug']}/: title, image, or Character context is missing" unless doc.css("h1").one? && doc.at_css("h1").text.strip == fixture["title"] && doc.css(".spark-detail__art img[src]").any? && doc.css(".spark-detail__byline a[href^='/characters/']").any?
    errors << "/sparks/#{fixture['slug']}/: interpretive disclosure is missing or not prominent" unless disclosure && disclosure.at_css(".eyebrow")&.text&.strip == "Interpretive Character piece" && doc.at_css(".spark-detail__heading")&.next_element == disclosure && disclosure.next_element&.name == "figure"
    errors << "/sparks/#{fixture['slug']}/: interpretive disclosure does not match the approved framing" unless disclosure && disclosure.text.gsub(/\s+/, " ").include?(fixture["disclosure"])
    errors << "/sparks/#{fixture['slug']}/: companion link is missing" unless doc.css(".artifact-companions a[href='/sparks/#{artifacts.find { |item| item['id'] == fixture['companion'] }&.dig('slug')}/']").any?
    errors << "/sparks/#{fixture['slug']}/: unsupported Product links appeared" unless doc.css(".related-things__list a").empty?
    errors << "/sparks/#{fixture['slug']}/: unsupported documentary claim appeared" if text.match?(/(?:I )?(?:observed|witnessed|recorded) (?:Izzy|Kiwi|Coco)|(?:Izzy|Kiwi|Coco) actually did/i)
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
puts "Sparks valid: 14 approved meme Artifacts, five What If? Artifacts, and #{sideways_fixtures.length} Sideways Observation Artifacts, Character/Asset relationships, and #{options[:site_dir] ? 'all public routes' : 'canonical data'} verified."
