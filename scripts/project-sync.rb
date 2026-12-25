require "json"
require "open3"

PROJECT_NUMBER = 17
PROJECT_OWNER = "JoeyHammoth"

def graphql(query, variables = {})
  args = ["api", "graphql", "-f", "query=#{query}"]
  variables.each { |name, value| args.concat(["-F", "#{name}=#{value}"]) }
  output, error, status = Open3.capture3("gh", *args)
  abort "GitHub GraphQL request failed: #{error}" unless status.success?

  response = JSON.parse(output)
  abort "GitHub GraphQL error: #{response.fetch("errors")}" if response["errors"]
  response.fetch("data")
end

event = JSON.parse(File.read(ENV.fetch("GITHUB_EVENT_PATH")))
item = event["issue"] || event["pull_request"]
abort "Event payload does not contain an issue or pull request" unless item

is_pull_request = event.key?("pull_request")
labels = item.fetch("labels", []).map { |label| label.fetch("name") }
project = graphql(
  "query($owner:String!,$projectNumber:Int!){user(login:$owner){projectV2(number:$projectNumber){id fields(first:100){nodes{... on ProjectV2SingleSelectField{id name options{id name}}}}}}}",
  "owner" => PROJECT_OWNER,
  "projectNumber" => PROJECT_NUMBER
).dig("user", "projectV2")
abort "Project #{PROJECT_OWNER}/#{PROJECT_NUMBER} was not found" unless project

project_id = project.fetch("id")
item_id = graphql(
  "mutation($projectId:ID!,$contentId:ID!){addProjectV2ItemById(input:{projectId:$projectId,contentId:$contentId}){item{id}}}",
  "projectId" => project_id,
  "contentId" => item.fetch("node_id")
).dig("addProjectV2ItemById", "item", "id")
abort "GitHub did not return the project item ID" unless item_id

fields = project.fetch("fields").fetch("nodes").each_with_object({}) do |field, result|
  result[field.fetch("name")] = field if field["name"]
end
label_fields = {
  "Priority" => ["moscow:", { "must" => "Must", "should" => "Should", "could" => "Could", "wont" => "Won't" }],
  "Phase" => ["phase:", nil],
  "Persona" => ["persona:", nil]
}

label_fields.each do |field_name, (prefix, values)|
  field = fields[field_name]
  abort "Project is missing the #{field_name} single-select field" unless field

  matches = labels.grep(/\A#{Regexp.escape(prefix)}/)
  abort "Issue has multiple #{prefix} labels" if matches.length > 1
  option_name = matches.first&.delete_prefix(prefix)
  option_name = values.fetch(option_name) if option_name && values
  option = field.fetch("options").find { |entry| entry.fetch("name") == option_name } if option_name

  if option_name && !option
    abort "Project field #{field_name} does not contain option #{option_name.inspect}"
  end

  if option
    graphql(
      "mutation($projectId:ID!,$itemId:ID!,$fieldId:ID!,$optionId:String!){updateProjectV2ItemFieldValue(input:{projectId:$projectId,itemId:$itemId,fieldId:$fieldId,value:{singleSelectOptionId:$optionId}}){projectV2Item{id}}}",
      "projectId" => project_id,
      "itemId" => item_id,
      "fieldId" => field.fetch("id"),
      "optionId" => option.fetch("id")
    )
  else
    graphql(
      "mutation($projectId:ID!,$itemId:ID!,$fieldId:ID!){clearProjectV2ItemFieldValue(input:{projectId:$projectId,itemId:$itemId,fieldId:$fieldId}){projectV2Item{id}}}",
      "projectId" => project_id,
      "itemId" => item_id,
      "fieldId" => field.fetch("id")
    )
  end
end

action = event.fetch("action")
status_name =
  if is_pull_request && %w[opened reopened].include?(action)
    "In Review"
  elsif is_pull_request && action == "closed"
    item["merged"] ? "Done" : "Backlog"
  elsif !is_pull_request && %w[opened reopened].include?(action)
    "Backlog"
  elsif !is_pull_request && action == "closed"
    "Done"
  end

if status_name
  field = fields.fetch("Status")
  option = field.fetch("options").find { |entry| entry.fetch("name") == status_name }
  abort "Project Status field is missing #{status_name.inspect}" unless option

  graphql(
    "mutation($projectId:ID!,$itemId:ID!,$fieldId:ID!,$optionId:String!){updateProjectV2ItemFieldValue(input:{projectId:$projectId,itemId:$itemId,fieldId:$fieldId,value:{singleSelectOptionId:$optionId}}){projectV2Item{id}}}",
    "projectId" => project_id,
    "itemId" => item_id,
    "fieldId" => field.fetch("id"),
    "optionId" => option.fetch("id")
  )
end
