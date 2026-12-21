#!/usr/bin/env ruby
# frozen_string_literal: true

require "nokogiri"
require "uri"
require "yaml"
require "json"

root = File.expand_path("..", __dir__)
site = File.join(root, "_site")
errors = []
products = YAML.safe_load_file(File.join(root, "_data/products.yml"), permitted_classes: [], aliases: false)
relationships = YAML.safe_load_file(File.join(root, "_data/relationships.yml"), permitted_classes: [], aliases: false)
artifacts = YAML.safe_load_file(File.join(root, "_data/artifacts.yml"), permitted_classes: [], aliases: false)
properties = YAML.safe_load_file(File.join(root, "_data/properties.yml"), permitted_classes: [], aliases: false)
assets = YAML.safe_load_file(File.join(root, "_data/assets.yml"), permitted_classes: [], aliases: false)
manifest_path = File.join(root, "ForgeSpark_Studios_Canonical_Architecture_v1.0/24_Reference_Assets/ForgeSpark_Approved_Individual_Memes_v1.0/MEME_ASSET_MANIFEST.json")
meme_manifest = JSON.parse(File.read(manifest_path))
approved_meme_names = meme_manifest.fetch("included_files")
approved_meme_assets = assets.select { |asset| asset.fetch("path", "").start_with?("/assets/images/memes/") }
actual_meme_names = approved_meme_assets.map { |asset| File.basename(asset.fetch("path")) }
errors << "Approved meme Asset records do not match the package allowlist" unless actual_meme_names.sort == approved_meme_names.sort
errors << "An excluded/misattributed meme has an Asset record" if assets.any? { |asset| File.basename(asset.fetch("path", "")).include?("MISSION_FIND_BIGGER_SNACKS") }
approved_meme_assets.each do |asset|
  errors << "#{asset['id']}: approved meme is missing meaningful alt text" if asset["alt_text"].to_s.strip.empty?
  depiction = relationships.find { |rel| rel["source"] == asset["id"] && rel["type"] == "depicts" }
  errors << "#{asset['id']}: approved meme lacks a Character depiction relationship" unless depiction && properties.any? { |property| property["id"] == depiction["target"] && property["type"] == "Character" }
  errors << "#{asset['id']}: approved meme lacks a numeric curation priority" unless asset["placement_priority"].is_a?(Integer)
  rendered_files = Dir.glob(File.join(site, "**/*.html"))
  rendered_files.each do |file|
    doc = Nokogiri::HTML(File.read(file))
    doc.css("img").select { |image| image["src"] == asset["path"] }.each do |image|
      errors << "#{file.delete_prefix("#{site}/")}: alt text does not match #{asset['id']} data" unless image["alt"] == asset["alt_text"]
    end
  end
end
product_slugs = products.map { |product| product.fetch("slug", "") }
errors << "Product slugs must be present, URL-safe, and unique" unless product_slugs.all? { |slug| slug.match?(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/) } && product_slugs.uniq.length == product_slugs.length
routes = %w[/ /studio/ /things/ /characters/ /characters/coco/ /characters/izzy/ /characters/kiwi/ /characters/freya/ /characters/lucky/] + product_slugs.map { |slug| "/things/#{slug}/" }

def target_for(site, path)
  clean = URI::DEFAULT_PARSER.unescape(path.split(/[?#]/, 2).first.to_s)
  return File.join(site, "index.html") if clean.empty? || clean == "/"
  relative = clean.delete_prefix("/")
  candidate = File.join(site, relative)
  return candidate if File.file?(candidate)
  return File.join(candidate, "index.html") if File.directory?(candidate)
  return File.join(site, relative, "index.html") if File.extname(relative).empty?
  candidate
end

pages = {}
routes.each do |route|
  file = target_for(site, route)
  errors << "Missing public route #{route}" unless File.file?(file)
  pages[route] = file if File.file?(file)
end
titles = pages.values.filter_map { |file| Nokogiri::HTML(File.read(file)).at_css("title")&.text&.strip }
errors << "Public routes must have unique page titles" unless titles.uniq.length == titles.length

html_files = Dir.glob(File.join(site, "**/*.html"))
html_files.each do |file|
  doc = Nokogiri::HTML(File.read(file))
  rel = file.delete_prefix("#{site}/")
  errors << "#{rel}: missing document language" if doc.at_css("html[lang]").nil? || doc.at_css("html[lang]")["lang"].to_s.strip.empty?
  ids = doc.css("[id]").map { |node| node["id"] }
  duplicates = ids.tally.select { |_id, count| count > 1 }.keys
  errors << "#{rel}: duplicate IDs #{duplicates.join(', ')}" unless duplicates.empty?
  asset_ids = doc.css("[data-asset-id]").map { |node| node["data-asset-id"] }
  repeated_assets = asset_ids.tally.select { |_id, count| count > 1 }.keys
  errors << "#{rel}: duplicate Asset placement IDs #{repeated_assets.join(', ')}" unless repeated_assets.empty?
  errors << "#{rel}: expected one H1" unless doc.css("h1").length == 1
  errors << "#{rel}: missing semantic banner/header landmark" unless doc.css("body > header").length == 1
  errors << "#{rel}: expected one main landmark" unless doc.css("main").length == 1
  errors << "#{rel}: missing semantic footer landmark" unless doc.css("body > footer").length == 1
  doc.css("nav").each do |nav|
    errors << "#{rel}: navigation landmark lacks an accessible name" if nav["aria-label"].to_s.strip.empty? && nav["aria-labelledby"].to_s.strip.empty?
  end
  %w[title meta[name='description'] link[rel='canonical'] meta[property='og:title'] meta[property='og:description'] meta[property='og:url'] meta[property='og:image'] meta[name='twitter:card']].each do |selector|
    errors << "#{rel}: missing #{selector}" if doc.css(selector).empty?
  end
  errors << "#{rel}: duplicate or missing canonical link" unless doc.css("link[rel='canonical']").length == 1
  errors << "#{rel}: missing viewport metadata" if doc.at_css("meta[name='viewport']").nil?
  errors << "#{rel}: automatic refresh is not permitted" unless doc.css("meta[http-equiv='refresh']").empty?
  heading_levels = doc.css("h1,h2,h3,h4,h5,h6").map { |h| h.name[1].to_i }
  heading_levels.each_cons(2) do |previous, current|
    errors << "#{rel}: heading level skips from H#{previous} to H#{current}" if current > previous + 1
  end
  doc.css("img").each do |image|
    errors << "#{rel}: image omits the alt attribute: #{image['src']}" unless image.key?("alt")
  end
  doc.css("a").each do |anchor|
    errors << "#{rel}: link has an empty destination" if anchor["href"].to_s.strip.empty?
    accessible_name = anchor["aria-label"].to_s.strip
    accessible_name = anchor.text.strip if accessible_name.empty?
    accessible_name = anchor.css("img[alt]").map { |img| img["alt"].to_s }.join.strip if accessible_name.empty?
    errors << "#{rel}: link has no accessible purpose" if accessible_name.empty?
  end
  doc.css("a[href], img[src]").each do |node|
    attribute = node.name == "img" ? "src" : "href"
    ref = node[attribute].to_s
    next if ref.empty? || ref.start_with?("#", "mailto:", "tel:", "data:", "javascript:")
    uri = URI.parse(ref)
    next if uri.host || !uri.path.start_with?("/")
    target = target_for(site, uri.path)
    errors << "#{rel}: missing local #{attribute} target #{ref}" unless File.file?(target)
    if uri.fragment && File.file?(target) && File.extname(target).downcase == ".html"
      target_doc = Nokogiri::HTML(File.read(target))
      fragment = URI::DEFAULT_PARSER.unescape(uri.fragment)
      errors << "#{rel}: missing fragment #{fragment} in #{ref}" unless target_doc.css("[id]").any? { |el| el["id"] == fragment }
    end
  rescue URI::InvalidURIError
    errors << "#{rel}: malformed local reference #{ref}"
  end
end

%w[/ /things/ /characters/ /studio/].each do |route|
  next unless pages[route]
  doc = Nokogiri::HTML(File.read(pages[route]))
  primary = doc.css("nav[aria-label='Main navigation'] a").map { |a| a.text.strip }
  expected = %w[Things Characters Studio]
  errors << "#{route}: navigation is empty or exposes unsupported sections: #{primary.inspect}" unless primary == expected
end

%w[coco izzy kiwi freya lucky].each do |slug|
  route = "/characters/#{slug}/"
  next unless pages[route]
  doc = Nokogiri::HTML(File.read(pages[route]))
  errors << "#{route}: missing approved hero image" unless doc.css(".character-hero img").length == 1
  errors << "#{route}: missing Character identity" if doc.css(".character-identity").text.strip.empty?
  property = properties.find { |item| item["slug"] == slug }
  related_meme_assets = approved_meme_assets.select do |asset|
    relationships.any? { |rel| rel["source"] == asset["id"] && rel["type"] == "depicts" && rel["target"] == property["id"] }
  end
  missing_meme_files = related_meme_assets.reject { |asset| File.read(pages[route]).include?(asset["path"]) }
  errors << "#{route}: missing approved related meme Assets #{missing_meme_files.map { |asset| File.basename(asset['path']) }.join(', ')}" unless missing_meme_files.empty?
end

things = pages["/things/"] && Nokogiri::HTML(File.read(pages["/things/"]))
if things
  errors << "/things/: expected one canonical Product card per Product record" unless things.css(".thing-card").length == products.length
  errors << "/things/: Planned state missing or changed" unless things.css(".thing-card__state strong").all? { |n| n.text.strip == "Planned" }
  errors << "/things/: commerce controls or price-like text appeared" if things.text.match?(/\bbuy now\b|\$\s*\d/i)
end

products.each do |product|
  route = "/things/#{product.fetch('slug')}/"
  next unless pages[route]
  doc = Nokogiri::HTML(File.read(pages[route]))
  text = doc.text
  errors << "#{route}: product title or recorded state is absent" unless text.include?(product.fetch("name")) && text.include?(product.fetch("state"))
  edge = relationships.find { |rel| rel["type"] == "commercialized_as" && rel["target"] == product["id"] }
  artifact = edge && artifacts.find { |item| item["id"] == edge["source"] }
  property_edge = artifact && relationships.find { |rel| rel["type"] == "belongs_to_property" && rel["source"] == artifact["id"] }
  character = property_edge && properties.find { |item| item["id"] == property_edge["target"] }
  errors << "#{route}: missing graph-derived Artifact or Character" unless artifact && character && text.include?(artifact["title"]) && text.include?(character["name"])
  errors << "#{route}: missing structural breadcrumb" unless doc.css("nav[aria-label='Breadcrumb'] a").map { |a| a.text.strip } == %w[ForgeSpark Things]
  errors << "#{route}: purchase CTA, price, availability claim, or Spring URL appeared" if text.match?(/\bbuy(?:\s+now)?\b|\bavailable\b|\$\s*\d/i) || File.read(pages[route]).match?(/spring\.com/i)
  errors << "#{route}: Offer or Product availability schema must not be emitted" if doc.css("script[type='application/ld+json']").text.match?(/Offer|availability/i)
  if artifact && character
    errors << "#{route}: Thing detail lacks graph-derived Character link" unless doc.css("a[href='/characters/#{character['slug']}/']").any?
    errors << "#{route}: Thing detail lacks graph-derived Artifact context" unless doc.css("a[href*='##{artifact['id'].downcase}']").any? || doc.text.include?(artifact["title"])
  end
end

all_html = html_files.map { |f| File.read(f) }.join("\n")
errors << "A Sparks, Watch, or Experiments navigation item is exposed without a populated section" if all_html.match?(/<nav[^>]*aria-label="(?:Main|Compact main|Footer) navigation"[^>]*>.*?\b(?:Sparks|Watch|Experiments)\b/m)
errors << "The excluded Coco snack meme leaked into the public build" if Dir.glob(File.join(site, "**/*")).any? { |p| File.file?(p) && File.basename(p).include?("MISSION_FIND_BIGGER_SNACKS") }
errors << "Sitemap is missing" unless File.file?(File.join(site, "sitemap.xml"))
errors << "CNAME is missing from the build" unless File.read(File.join(site, "CNAME")).strip == "forgesparkstudios.com"
css_path = File.join(site, "assets/css/main.css")
css = File.file?(css_path) ? File.read(css_path) : ""
errors << "Visible keyboard focus styling is missing" unless css.include?(":focus-visible")
errors << "Reduced-motion support is missing" unless css.include?("prefers-reduced-motion")

abort errors.uniq.join("\n") unless errors.empty?
puts "Public site valid: #{routes.length} routes, #{html_files.length} HTML files, approved meme allowlist, Character relationships, alt text and placements, local references, breadcrumbs, metadata and truthful Product states verified."
