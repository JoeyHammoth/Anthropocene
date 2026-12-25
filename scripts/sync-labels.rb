require "yaml"

labels = YAML.safe_load(File.read(".github/labels.yml"), aliases: false)
abort "Expected .github/labels.yml to contain a list" unless labels.is_a?(Array)

labels.each do |label|
  name = label.fetch("name")
  color = label.fetch("color")
  description = label.fetch("description")
  unless name.is_a?(String) && color.match?(/\A[0-9A-Fa-f]{6}\z/) && description.is_a?(String)
    abort "Invalid label definition for #{name.inspect}"
  end

  success = system(
    "gh", "label", "create", name,
    "--color", color,
    "--description", description,
    "--force"
  )
  abort "Failed to create or update label #{name.inspect}" unless success
end
