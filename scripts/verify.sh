#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Ruby uses the Onigmo regex engine, closely related to TextMate's Oniguruma.
ruby -rjson <<'RUBY'
def check_patterns(node, path)
  case node
  when Hash
    node.sum do |key, value|
      if %w[match begin end while].include?(key) && value.is_a?(String)
        Regexp.new(value)
        1
      else
        check_patterns(value, "#{path}.#{key}")
      end
    rescue RegexpError => e
      abort "#{path}.#{key}: #{e.message}"
    end
  when Array
    node.each_with_index.sum { |value, i| check_patterns(value, "#{path}[#{i}]") }
  else
    0
  end
end

files = Dir.glob("**/*.json", File::FNM_DOTMATCH).reject do |file|
  file.split("/").intersect?(%w[.git node_modules .orca]) || !File.file?(file)
end
patterns = 0
files.each do |file|
  data = JSON.parse(File.read(file))
  if file == "orca-plugin.json"
    id = data.is_a?(Hash) && data["id"]
    abort "Missing or invalid manifest id" unless id.is_a?(String) && !id.empty?
    abort "Reserved manifest id prefix orca-: #{id}" if id.start_with?("orca-")
    puts "Manifest id OK: #{id}"
  elsif File.fnmatch?("syntaxes/*.tmLanguage.json", file, File::FNM_PATHNAME)
    patterns += check_patterns(data, file)
  end
rescue JSON::ParserError => e
  abort "#{file}: #{e.message}"
end
puts "No orca-plugin.json found, skipping id check" unless files.include?("orca-plugin.json")
puts "Validated #{files.size} JSON files and #{patterns} grammar regexes"
RUBY

if command -v orca >/dev/null 2>&1; then
  status=0
  orca plugin validate . || status=$?
  orca plugin check . || status=$?
  exit "$status"
else
  echo "Orca CLI unavailable, skipping plugin checks"
fi
