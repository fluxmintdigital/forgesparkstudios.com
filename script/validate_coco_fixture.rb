#!/usr/bin/env ruby
# frozen_string_literal: true

require "yaml"
root = File.expand_path("..", __dir__)
data = File.join(root, "_data")
load_set = ->(name) { YAML.safe_load_file(File.join(data, "#{name}.yml")) }
properties = load_set.call("properties")
artifacts = load_set.call("artifacts")
products = load_set.call("products")
assets = load_set.call("assets")
channels = load_set.call("channels")
relationships = load_set.call("relationships")
errors = []

coco_id = "FS-PROP-COCO"
artifact_id = "FS-ART-COCO-CHAWEINER-GRAPHIC"
expected_products = %w[
  FS-PROD-COCO-CHAWEINER-TANK
  FS-PROD-COCO-CHAWEINER-T-SHIRT
  FS-PROD-COCO-CHAWEINER-HOODIE
  FS-PROD-COCO-CHAWEINER-MUG
  FS-PROD-COCO-CHAWEINER-STICKER
]
errors << "Coco Property is missing or duplicated" unless properties.count { |r| r["id"] == coco_id } == 1
errors << "Chaweiner Artifact is missing or duplicated" unless artifacts.count { |r| r["id"] == artifact_id && r["title"] == "Will Someone Ask Me About My Chaweiner?!" } == 1
errors << "Canonical five Product fixture is incomplete or duplicated" unless products.map { |r| r["id"] }.sort == expected_products.sort
errors << "Spring Channel is missing or duplicated" unless channels.count { |r| r["id"] == "FS-CHAN-SPRING" && r["name"] == "Spring" } == 1
errors << "Offers or listings were added without known purchase evidence" unless load_set.call("offers").empty? && load_set.call("manifestations").empty?

edges = relationships.map { |r| r.values_at("source", "type", "target") }
errors << "Artifact does not belong to Coco" unless edges.include?([artifact_id, "belongs_to_property", coco_id])
expected_products.each do |product_id|
  errors << "Missing Artifact commercialized_as Product edge: #{product_id}" unless edges.include?([artifact_id, "commercialized_as", product_id])
end

chaweiner_asset = assets.find { |r| r["id"] == "FS-ASSET-COCO-CHAWEINER-MEME" }
coco_hero_asset = assets.find { |r| r["id"] == "FS-ASSET-COCO-WEB-HERO" }
errors << "Approved Chaweiner artwork Asset is missing" unless chaweiner_asset
errors << "Approved Coco website hero Asset is missing" unless coco_hero_asset
if chaweiner_asset
  errors << "Chaweiner artwork Asset file is missing" unless File.file?(File.join(root, chaweiner_asset["path"].delete_prefix("/")))
  errors << "Artifact does not use its approved Chaweiner artwork Asset" unless edges.include?([artifact_id, "uses_asset", chaweiner_asset["id"]])
end
if coco_hero_asset
  errors << "Coco hero Asset file is missing" unless File.file?(File.join(root, coco_hero_asset["path"].delete_prefix("/")))
  errors << "Coco hero Asset does not depict Coco" unless edges.include?([coco_hero_asset["id"], "depicts", coco_id])
end

abort errors.join("\n") unless errors.empty?
puts "Coco fixture valid: Coco → Chaweiner Artifact → five Products. Spring Channel recorded; Offers and Manifestations await verified listing data."
