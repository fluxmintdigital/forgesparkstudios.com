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
      spark_card_image = image.ancestors("a.spark-card__art").any? && image["alt"].to_s.empty?
      errors << "#{file.delete_prefix("#{site}/")}: alt text does not match #{asset['id']} data" unless image["alt"] == asset["alt_text"] || spark_card_image
    end
  end
end
product_slugs = products.map { |product| product.fetch("slug", "") }
errors << "Product slugs must be present, URL-safe, and unique" unless product_slugs.all? { |slug| slug.match?(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/) } && product_slugs.uniq.length == product_slugs.length
public_spark_artifacts = artifacts.select { |artifact| artifact["type"] == "Artifact" && artifact["visibility"] == "public" && !artifact["slug"].to_s.empty? }
routes = %w[/ /studio/ /privacy/ /things/ /sparks/ /characters/ /characters/coco/ /characters/izzy/ /characters/kiwi/ /characters/freya/ /characters/lucky/ /404.html] + product_slugs.map { |slug| "/things/#{slug}/" } + public_spark_artifacts.map { |artifact| "/sparks/#{artifact.fetch('slug')}/" }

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
  %w[title meta[name='description'] link[rel='canonical'] meta[property='og:title'] meta[property='og:description'] meta[property='og:url'] meta[property='og:image'] meta[property='og:image:alt'] meta[name='twitter:card']].each do |selector|
    errors << "#{rel}: missing #{selector}" if doc.css(selector).empty?
  end
  errors << "#{rel}: duplicate or missing canonical link" unless doc.css("link[rel='canonical']").length == 1
  errors << "#{rel}: missing viewport metadata" if doc.at_css("meta[name='viewport']").nil?
  doc.css("img").each do |image|
    errors << "#{rel}: image lacks intrinsic dimensions: #{image['src']}" unless image["width"].to_i.positive? && image["height"].to_i.positive?
  end
  empty_sections = doc.css("section").select { |section| section.text.strip.empty? && section.css("img, a, video, audio, iframe").empty? }
  errors << "#{rel}: empty public section" unless empty_sections.empty?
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

doc_404 = pages["/404.html"] && Nokogiri::HTML(File.read(pages["/404.html"]))
if doc_404
  errors << "404 page lacks Home, Characters, or Things recovery links" unless %w[/ /characters/ /things/].all? { |href| doc_404.css("a[href='#{href}']").any? }
  errors << "404 page should not appear in sitemap" if File.file?(File.join(site, "sitemap.xml")) && File.read(File.join(site, "sitemap.xml")).include?("https://forgesparkstudios.com/404.html")
end

%w[/ /things/ /sparks/ /characters/ /studio/].each do |route|
  next unless pages[route]
  doc = Nokogiri::HTML(File.read(pages[route]))
  primary = doc.css("nav[aria-label='Main navigation'] a").map { |a| a.text.strip }
  expected = %w[Sparks Things Characters Studio]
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
  missing_meme_files = related_meme_assets.reject do |asset|
    source = File.read(pages[route])
    source.include?(asset["path"]) || public_spark_artifacts.any? do |artifact|
      linked = relationships.any? { |edge| edge["source"] == artifact["id"] && edge["type"] == "uses_asset" && edge["target"] == asset["id"] }
      belongs = relationships.any? { |edge| edge["source"] == artifact["id"] && edge["type"] == "belongs_to_property" && edge["target"] == property["id"] }
      linked && belongs && source.include?("/sparks/#{artifact['slug']}/")
    end
  end
  errors << "#{route}: missing approved related meme Assets or relationship-derived Spark links #{missing_meme_files.map { |asset| File.basename(asset['path']) }.join(', ')}" unless missing_meme_files.empty?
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
    errors << "#{route}: Thing detail lacks graph-derived Spark link" unless artifact["slug"] && doc.css("a[href='/sparks/#{artifact['slug']}/']").any?
  end
end

all_html = html_files.map { |f| File.read(f) }.join("\n")
errors << "An unpopulated Watch or Experiments section is exposed" if all_html.match?(/<nav[^>]*aria-label="(?:Main|Compact main|Footer) navigation"[^>]*>.*?\b(?:Watch|Experiments)\b/m)
errors << "Sparks is exposed without twenty-four qualifying public Artifacts" if all_html.match?(/aria-label="(?:Main|Compact main|Footer) navigation"/) && public_spark_artifacts.length != 24
errors << "A public Spark Artifact lacks a stable slug" unless public_spark_artifacts.all? { |artifact| artifact["slug"].to_s.match?(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/) } && public_spark_artifacts.map { |artifact| artifact["slug"] }.uniq.length == public_spark_artifacts.length
errors << "The excluded Coco snack meme leaked into the public build" if Dir.glob(File.join(site, "**/*")).any? { |p| File.file?(p) && File.basename(p).include?("MISSION_FIND_BIGGER_SNACKS") }
errors << "Sitemap is missing" unless File.file?(File.join(site, "sitemap.xml"))
robots_path = File.join(site, "robots.txt")
errors << "robots.txt is missing or does not point to the canonical sitemap" unless File.file?(robots_path) && File.read(robots_path).include?("Sitemap: https://forgesparkstudios.com/sitemap.xml")
if File.file?(File.join(site, "sitemap.xml"))
  sitemap = File.read(File.join(site, "sitemap.xml"))
  errors << "Sitemap contains an incorrect production host" unless sitemap.scan(%r{<loc>(.*?)</loc>}).flatten.all? { |url| URI.parse(url).host == "forgesparkstudios.com" && URI.parse(url).scheme == "https" }
end
html_files.each do |file|
  doc = Nokogiri::HTML(File.read(file))
  canonical = doc.at_css("link[rel='canonical']")&.[]("href")
  social_url = doc.at_css("meta[property='og:url']")&.[]("content")
  canonical_uri = canonical && URI.parse(canonical)
  errors << "#{file.delete_prefix("#{site}/")}: canonical URL is not on the ForgeSpark production domain" unless canonical_uri&.scheme == "https" && canonical_uri.host == "forgesparkstudios.com"
  errors << "#{file.delete_prefix("#{site}/")}: Open Graph URL differs from canonical URL" unless social_url == canonical
end
public_output = html_files.map { |file| File.read(file) }.join("\n")
errors << "Public output contains a development or noncanonical production URL" if public_output.match?(%r{localhost|127\.0\.0\.1|github\.io|fluxmintdigital\.com}i)
errors << "Reference-only assets or package directories leaked into public output" if Dir.glob(File.join(site, "**/*")).any? { |path| path.match?(%r{/ForgeSpark_Studios_Canonical_Architecture_v1\.0/|/assets/images/references/}) }
production_sources = ["_config.yml", "_data/site.yml", "index.md", "characters.md", "things.md", "studio.md", "privacy.md", "404.html", "robots.txt"] + Dir.glob(%w[_includes/**/* _layouts/**/* characters/**/* things/**/* _sass/**/* assets/css/**/*])
source_output = production_sources.select { |path| File.file?(File.join(root, path)) }.map { |path| File.read(File.join(root, path)) }.join("\n")
errors << "Production source contains a development or noncanonical URL" if source_output.match?(%r{localhost|127\.0\.0\.1|github\.io|fluxmintdigital\.com}i)
config = File.read(File.join(root, "_config.yml"))
errors << "Jekyll URL/baseurl do not match the canonical ForgeSpark domain" unless config.match?(/^url:\s*["']?https:\/\/forgesparkstudios\.com["']?\s*$/) && config.match?(/^baseurl:\s*["']?["']?\s*$/)
errors << "CNAME is missing from the build" unless File.read(File.join(site, "CNAME")).strip == "forgesparkstudios.com"
privacy_file = pages["/privacy/"]
privacy_doc = privacy_file && Nokogiri::HTML(File.read(privacy_file))
privacy_text = privacy_doc&.text.to_s
site_data = YAML.safe_load_file(File.join(root, "_data/site.yml"), permitted_classes: [], aliases: false)
analytics_token = site_data.dig("analytics", "cloudflare_web_analytics_token").to_s
errors << "Privacy page does not accurately describe analytics activation" unless privacy_doc && privacy_text.include?("Cloudflare Web Analytics") && (analytics_token.empty? ? privacy_text.include?("currently disabled until") : privacy_text.include?("beacon is enabled on the production site only"))
errors << "Privacy page omits the provider's cookie/storage description" unless privacy_text.include?("does not store or access cookies, local storage, or session storage")
errors << "Privacy link is missing from a footer" unless html_files.all? { |file| Nokogiri::HTML(File.read(file)).css("footer nav[aria-label='Footer navigation'] a[href='/privacy/']").any? }
errors << "Analytics provider configuration is missing or unexpected" unless site_data.dig("analytics", "provider") == "cloudflare-web-analytics"
beacon_counts = html_files.map { |file| File.read(file).scan(%r{https://static\.cloudflareinsights\.com/beacon\.min\.js}).length }
if analytics_token.empty?
  errors << "Analytics beacon rendered without a configured token" unless beacon_counts.all?(&:zero?)
else
  errors << "Configured production pages must each render exactly one Cloudflare beacon" unless beacon_counts.all? { |count| count == 1 }
  errors << "Rendered Cloudflare beacon token does not match configured value" unless html_files.all? { |file| File.read(file).include?(%Q(data-cf-beacon='{"token":"#{analytics_token}"}')) }
end
analytics_include = File.read(File.join(root, "_includes/analytics.html"))
errors << "Analytics include is missing production and canonical-domain guards" unless analytics_include.include?("jekyll.environment == 'production'") && analytics_include.include?("site.url == 'https://forgesparkstudios.com'")
errors << "Analytics include does not use Cloudflare's module beacon format" unless analytics_include.include?("type=\"module\"") && analytics_include.include?("data-cf-beacon") && analytics_include.include?("cloudflareinsights.com/beacon.min.js")
begin
  require "liquid"
  analytics_template = Liquid::Template.parse(analytics_include)
  render_analytics = lambda do |environment, url, token|
    analytics_template.render(
      "jekyll" => { "environment" => environment },
      "site" => { "url" => url, "data" => { "site" => { "analytics" => { "cloudflare_web_analytics_token" => token } } } }
    ).strip
  end
  configured_beacon = render_analytics.call("production", "https://forgesparkstudios.com", "fixture-token-123")
  errors << "Configured production analytics fixture did not render the expected Cloudflare beacon" unless configured_beacon.include?("static.cloudflareinsights.com/beacon.min.js") && configured_beacon.include?(%q(data-cf-beacon='{"token":"fixture-token-123"}'))
  errors << "Analytics must not render in development" unless render_analytics.call("development", "https://forgesparkstudios.com", "fixture-token-123").empty?
  errors << "Analytics must not render for a noncanonical host" unless render_analytics.call("production", "http://localhost:4000", "fixture-token-123").empty?
  errors << "Analytics must not render without a token" unless render_analytics.call("production", "https://forgesparkstudios.com", "").empty?
rescue LoadError, Liquid::Error => error
  errors << "Analytics conditional fixture could not be evaluated: #{error.message}"
end
errors << "Advertising or Google Analytics source was introduced" if source_output.match?(/adsbygoogle|googletagmanager|google-analytics|gtag\s*\(|adsense/i)
errors << "Unexpected consent or browser storage tooling was introduced" if source_output.match?(/cookiebot|onetrust|consentmanager|localStorage|sessionStorage/i)
css_path = File.join(site, "assets/css/main.css")
css = File.file?(css_path) ? File.read(css_path) : ""
errors << "Visible keyboard focus styling is missing" unless css.include?(":focus-visible")
errors << "Reduced-motion support is missing" unless css.include?("prefers-reduced-motion")
font_faces = css.scan(/@font-face\{([^}]*)\}/).flatten
required_font_faces = %w[Anton Montserrat].all? do |family|
  font_faces.any? { |face| face.include?(%Q(font-family:"#{family}")) && face.include?("font-display:swap") && face.match?(%r{url\("/assets/fonts/}) }
end
errors << "Anton or Montserrat is missing local font-display swap styling" unless required_font_faces && font_faces.length == 2 && File.file?(File.join(site, "assets/fonts/ANTON-OFL.txt")) && File.file?(File.join(site, "assets/fonts/MONTSERRAT-OFL.txt"))
html_files.each do |file|
  unexpected_scripts = Nokogiri::HTML(File.read(file)).css("script[src]").reject do |script|
    script["src"] == "https://static.cloudflareinsights.com/beacon.min.js" && script["type"] == "module"
  end
  errors << "#{file.delete_prefix("#{site}/")}: unexpected external JavaScript was introduced" unless unexpected_scripts.empty?
end
errors << "Approved favicon, PNG icon, or Apple touch icon links are missing" if html_files.any? do |file|
  doc = Nokogiri::HTML(File.read(file))
  doc.css("link[rel='icon']").length < 5 || doc.css("link[rel='apple-touch-icon']").empty?
end

abort errors.uniq.join("\n") unless errors.empty?
puts "Public site valid: #{routes.length} routes, #{html_files.length} HTML files, approved meme allowlist, Character relationships, alt text and placements, local references, breadcrumbs, metadata and truthful Product states verified."
