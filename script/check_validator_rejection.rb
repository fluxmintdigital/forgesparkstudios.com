#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "open3"
require "rbconfig"
require "tmpdir"
require "yaml"

root = File.expand_path("..", __dir__)
validator = File.join(__dir__, "validate_foundation.rb")
sparks_validator = File.join(__dir__, "validate_sparks.rb")
names = %w[properties artifacts products offers assets channels manifestations relationships]
cases = {
  "unknown relationship vocabulary" => lambda { |d|
    rows = YAML.safe_load_file(File.join(d, "relationships.yml")); rows[0]["type"] = "made_up_edge"; File.write(File.join(d, "relationships.yml"), rows.to_yaml)
  },
  "duplicate canonical ID" => lambda { |d|
    products = YAML.safe_load_file(File.join(d, "products.yml")); products[0]["id"] = "FS-ART-COCO-CHAWEINER-GRAPHIC"; File.write(File.join(d, "products.yml"), products.to_yaml)
  },
  "orphan Product relationship endpoint" => lambda { |d|
    rows = YAML.safe_load_file(File.join(d, "relationships.yml")); rows[0]["target"] = "FS-PROP-NOT-FOUND"; File.write(File.join(d, "relationships.yml"), rows.to_yaml)
  },
  "unknown Offer Product" => lambda { |d|
    rows = [{ "id" => "FS-OFFER-BAD", "product_id" => "FS-PROD-NOT-FOUND" }]; File.write(File.join(d, "offers.yml"), rows.to_yaml)
  },
  "non-FS provider identity" => lambda { |d|
    rows = YAML.safe_load_file(File.join(d, "products.yml")); rows[0]["id"] = "spring-listing-123"; File.write(File.join(d, "products.yml"), rows.to_yaml)
  },
  "Manifestation without Channel" => lambda { |d|
    rows = [{ "id" => "FS-MAN-BAD", "object_id" => "FS-ART-COCO-CHAWEINER-GRAPHIC", "channel_id" => "FS-CHAN-MISSING" }]; File.write(File.join(d, "manifestations.yml"), rows.to_yaml)
  }
}

Dir.mktmpdir("forgespark-validator-") do |tmp|
  cases.each do |label, mutate|
    dir = File.join(tmp, label.gsub(/[^a-z0-9]+/i, "-"))
    FileUtils.mkdir_p(dir)
    names.each { |name| FileUtils.cp(File.join(root, "_data/#{name}.yml"), dir) }
    mutate.call(dir)
    _out, _err, status = Open3.capture3(RbConfig.ruby, validator, "--data-dir", dir, "--cname", File.join(root, "CNAME"))
    abort "Validator accepted malformed fixture: #{label}" if status.success?
    puts "Rejected malformed fixture: #{label}"
  end

  spark_cases = {
    "duplicate Spark slug" => lambda { |d|
      rows = YAML.safe_load_file(File.join(d, "artifacts.yml"))
      rows.find { |r| r["id"] == "FS-ART-IZZY-I-HAVE-CONCERNS" }["slug"] = "will-someone-ask-me-about-my-chaweiner"
      File.write(File.join(d, "artifacts.yml"), rows.to_yaml)
    },
    "Spark Artifact uses the wrong approved Asset" => lambda { |d|
      rows = YAML.safe_load_file(File.join(d, "relationships.yml"))
      rows.find { |r| r["source"] == "FS-ART-IZZY-I-HAVE-CONCERNS" && r["type"] == "uses_asset" }["target"] = "FS-ASSET-IZZY-RUN-HOUSE-MEME"
      File.write(File.join(d, "relationships.yml"), rows.to_yaml)
    }
  }
  spark_cases.each do |label, mutate|
    dir = File.join(tmp, "spark-#{label.gsub(/[^a-z0-9]+/i, '-').downcase}")
    FileUtils.mkdir_p(dir)
    names.each { |name| FileUtils.cp(File.join(root, "_data/#{name}.yml"), dir) }
    mutate.call(dir)
    _out, _err, status = Open3.capture3(RbConfig.ruby, sparks_validator, "--data-dir", dir)
    abort "Sparks validator accepted malformed fixture: #{label}" if status.success?
    puts "Rejected malformed Spark fixture: #{label}"
  end
end
