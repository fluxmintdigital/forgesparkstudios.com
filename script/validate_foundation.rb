#!/usr/bin/env ruby
# frozen_string_literal: true

require "optparse"
require "yaml"

ROOT = File.expand_path("..", __dir__)
options = { data_dir: File.join(ROOT, "_data"), cname: File.join(ROOT, "CNAME") }
OptionParser.new do |parser|
  parser.banner = "Usage: ruby script/validate_foundation.rb [--data-dir PATH] [--cname PATH]"
  parser.on("--data-dir PATH", "Directory containing canonical YAML records") { |v| options[:data_dir] = v }
  parser.on("--cname PATH", "CNAME file to validate") { |v| options[:cname] = v }
end.parse!

errors = []
names = %w[properties artifacts products offers assets channels manifestations relationships]
data = {}
names.each do |name|
  path = File.join(options[:data_dir], "#{name}.yml")
  begin
    data[name] = YAML.safe_load_file(path, permitted_classes: [], aliases: false)
    errors << "#{name} must be a YAML sequence" unless data[name].is_a?(Array)
  rescue Errno::ENOENT, Psych::Exception => e
    errors << "Cannot load #{path}: #{e.message}"
    data[name] = []
  end
end

data.each { |name, records| data[name] = [] unless records.is_a?(Array) }
expected_characters = { "Coco" => "Chaweiner", "Izzy" => "Pomchi", "Kiwi" => "gray tabby kitten", "Freya" => "white cat", "Lucky" => "Lab" }
properties = data.fetch("properties")
expected_characters.each do |name, identity|
  matches = properties.select { |r| r.is_a?(Hash) && r["name"] == name && r["type"] == "Character" }
  errors << "#{name} must exist exactly once as a Character Property" unless matches.length == 1 && matches.first["identity"] == identity
end
errors << "Coco must exist exactly once as a Property" unless properties.count { |r| r.is_a?(Hash) && r["id"] == "FS-PROP-COCO" && r["type"] == "Character" } == 1

records = data.values.flatten.select { |r| r.is_a?(Hash) }
ids = records.filter_map { |r| r["id"] }
errors << "Every canonical record must have a stable FS-prefixed ID" unless records.all? { |r| r["id"].is_a?(String) && r["id"].match?(/\AFS-[A-Z0-9-]+\z/) }
errors << "Canonical IDs must be unique" unless ids.uniq.length == ids.length
records.each do |record|
  if record["provider_id"] && record["provider_id"].to_s == record["id"].to_s
    errors << "Provider ID must not be used as canonical ID: #{record['id']}"
  end
  errors << "Canonical ID must not be a URL" if record["id"].to_s.match?(%r{\Ahttps?://}i)
end

id_lookup = records.to_h { |r| [r["id"], r] }
properties_ids = data["properties"].filter_map { |r| r["id"] }
artifact_ids = data["artifacts"].filter_map { |r| r["id"] }
product_ids = data["products"].filter_map { |r| r["id"] }
asset_ids = data["assets"].filter_map { |r| r["id"] }
channel_ids = data["channels"].filter_map { |r| r["id"] }
manifestable_ids = properties_ids + artifact_ids + product_ids

allowed_relationships = %w[originated_from derived_from adapted_from inspired_by references features belongs_to_property belongs_to_line included_in_collection manifestation_of uses_asset depicts commercialized_as variant_of edition_of released_in distributed_through part_of_campaign promotes tested_by generated_signal created_by owned_by licensed_from licensed_to commissioned_from sponsored_by affiliate_of advertises paid_placement_for collaborates_with contributed_to produced_for supersedes forked_from merged_into continues responds_to contrasts_with companion_to originated_in cross_pollinated_with ai_assisted_by generated_with transformed_with]
data["relationships"].each do |edge|
  unless edge.is_a?(Hash)
    errors << "Relationship entries must be records"
    next
  end
  errors << "Relationship must have an FS-REL ID" unless edge["id"].to_s.match?(/\AFS-REL-[A-Z0-9-]+\z/)
  errors << "Relationship lacks an existing source ID: #{edge['source']}" unless id_lookup.key?(edge["source"])
  errors << "Relationship lacks an existing target ID: #{edge['target']}" unless id_lookup.key?(edge["target"])
  errors << "Unknown relationship type: #{edge['type']}" unless allowed_relationships.include?(edge["type"])
end

data["offers"].each do |offer|
  unless offer.is_a?(Hash)
    errors << "Offer entries must be records"
    next
  end
  errors << "Offer IDs must use the FS-OFFER namespace" unless offer["id"].to_s.match?(/\AFS-OFFER-[A-Z0-9-]+\z/)
  errors << "Offer records must have type Offer" unless offer["type"] == "Offer"
  errors << "Offer must reference a valid Product ID" unless product_ids.include?(offer["product_id"])
  errors << "Offer records must not be stored as Products" if product_ids.include?(offer["id"])
end

data["manifestations"].each do |manifestation|
  unless manifestation.is_a?(Hash)
    errors << "Manifestation entries must be records"
    next
  end
  errors << "Manifestation IDs must use the FS-MAN namespace" unless manifestation["id"].to_s.match?(/\AFS-MAN-[A-Z0-9-]+\z/)
  errors << "Manifestation records must have type Manifestation" unless manifestation["type"] == "Manifestation"
  errors << "Manifestation must reference a valid canonical object" unless manifestable_ids.include?(manifestation["object_id"])
  errors << "Manifestation must reference a valid Channel ID" unless channel_ids.include?(manifestation["channel_id"])
  errors << "Manifestation must not use a provider ID as canonical identity" if manifestation["id"].to_s == manifestation["provider_id"].to_s && manifestation.key?("provider_id")
  manifestation_edges = data["relationships"].select { |edge| edge.is_a?(Hash) && edge["source"] == manifestation["id"] }
  errors << "Manifestation must link to its object with manifestation_of" unless manifestation_edges.any? { |edge| edge["type"] == "manifestation_of" && edge["target"] == manifestation["object_id"] }
  errors << "Manifestation must link to its Channel with distributed_through" unless manifestation_edges.any? { |edge| edge["type"] == "distributed_through" && edge["target"] == manifestation["channel_id"] }
end

data["channels"].each do |channel|
  errors << "Channel records must have type Channel" unless channel["type"] == "Channel"
end
data["artifacts"].each { |r| errors << "Artifact records must have type Artifact" unless r["type"] == "Artifact" }
data["products"].each do |product|
  errors << "Product records must have type Product" unless product["type"] == "Product"
  errors << "Product identity must not contain Offer/Manifestation fields" if %w[product_id object_id channel_id price purchase_url provider_id sku].any? { |key| product.key?(key) }
end
data["assets"].each { |asset| errors << "Asset records must have type Asset" unless asset["type"] == "Asset" }

data["offers"].each do |offer|
  next unless offer.is_a?(Hash)
  errors << "Offer is subordinate data and must not declare Product type" if offer["type"] == "Product"
end

begin
  errors << "CNAME must contain the canonical domain" unless File.read(options[:cname]).strip == "forgesparkstudios.com"
rescue Errno::ENOENT => e
  errors << e.message
end

abort errors.uniq.join("\n") unless errors.empty?
puts "Foundation data valid: #{properties.length} Properties, #{data['artifacts'].length} Artifacts, #{data['products'].length} Products, #{data['relationships'].length} relationships, #{data['offers'].length} Offers, #{data['manifestations'].length} Manifestations."
