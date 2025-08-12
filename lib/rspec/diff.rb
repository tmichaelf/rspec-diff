require "open3"
require "clipboard"
require "active_support/core_ext/string/inflections"

module Rspec
  module Diff
    COLORS = { green: "\e[32m", red: "\e[31m", yellow: "\e[33m", blue: "\e[34m", bold: "\e[1m", reset: "\e[0m" }.freeze

    module_function

    def header
      puts "#{COLORS[:bold]}#{COLORS[:blue]}=== RSpec Diff ===#{COLORS[:reset]}\n\n"
    end

    def git_changed_files
      out, = Open3.capture3("git diff --name-only HEAD~1..HEAD")
      files = out.to_s.strip.split("\n")
      return files unless files.empty?
      out, _ = Open3.capture3("git diff --name-only")
      out.to_s.strip.split("\n")
    end

    def find_changed_spec_files
      puts "#{COLORS[:yellow]}Finding changed spec files...#{COLORS[:reset]}"
      changed = git_changed_files
      spec_files = changed.select { |f| f.start_with?("spec/") && f.end_with?("_spec.rb") }
      if spec_files.empty?
        related = changed.select { |f| f.start_with?("app/") || f.start_with?("spec/") }
        spec_files = find_specs_for_files(related)
      end
      if spec_files.empty?
        puts "#{COLORS[:yellow]}No changed specs; running RAG/Document specs...#{COLORS[:reset]}"
        spec_files = %w[spec/requests/documents_spec.rb spec/requests/rag_spec.rb spec/models/document_spec.rb]
      end
      puts "#{COLORS[:green]}Found #{spec_files.length} spec file(s):#{COLORS[:reset]}"
      spec_files.each { |f| puts "  - #{f}" }
      puts
      spec_files
    end

    def find_specs_for_files(files)
      spec_files = []
      mappings = {
        "app/models/" => "spec/models/",
        "app/controllers/" => "spec/requests/",
        "app/services/" => "spec/services/",
        "app/jobs/" => "spec/jobs/",
        "app/helpers/" => "spec/helpers/",
        "app/mailers/" => "spec/mailers/",
        "app/policies/" => "spec/policies/",
        "app/validators/" => "spec/validators/",
        "app/notifiers/" => "spec/notifiers/"
      }
      files.each do |file|
        mapped = mappings.find { |app_dir, _| file.start_with?(app_dir) && file.end_with?(".rb") }
        if mapped
          app_dir, spec_dir = mapped
          file_name = file.sub(app_dir, "").sub(".rb", "")
          spec = "#{spec_dir}#{file_name}_spec.rb"
          spec_files << spec if File.exist?(spec)
          next
        end
        case file
        when /^app\/concerns\/(.+)\.rb$
          concern = Regexp.last_match(1)
          Dir.glob("spec/**/*_spec.rb").each do |sf|
            content = File.read(sf)
            spec_files << sf if content.include?(concern.classify)
          end
        when /^app\/views\/(.+)\.erb$
          view_path = Regexp.last_match(1)
          view_name = File.basename(view_path).sub(".html", "").sub(".json", "")
          Dir.glob("spec/requests/*_spec.rb").each do |sf|
            content = File.read(sf)
            spec_files << sf if content.include?(view_name) || content.include?(view_path.split("/").first)
          end
        when /^app\/assets\/(.+)\.(js|css|scss|sass)$/
          Dir.glob("spec/{system,features}/*_spec.rb").each { |sf| spec_files << sf if File.exist?(sf) }
        when /^spec\/(.+)\.rb$/
          spec_files << file if file.end_with?("_spec.rb")
        when /^app\/(.+)\.rb$/
          base = File.basename(file, ".rb")
          Dir.glob("spec/**/*_spec.rb").each do |sf|
            content = File.read(sf)
            spec_files << sf if content.include?(base.classify) || content.include?(base)
          end
        end
      end
      spec_files.uniq
    end

    def run_specs(spec_files)
      puts "#{COLORS[:yellow]}Running #{spec_files.length} spec file(s)...#{COLORS[:reset]}\n\n"
      out, err, status = Open3.capture3("bundle exec rspec #{spec_files.join(' ')} -fd")
      puts status.success? ? "#{COLORS[:green]}All specs passed!#{COLORS[:reset]}\n\n" : "#{COLORS[:red]}Some specs failed!#{COLORS[:reset]}\n\n"
      puts "#{COLORS[:bold]}Test Results:#{COLORS[:reset]}"
      puts out
      puts "#{COLORS[:bold]}Errors:#{COLORS[:reset]}\n#{err}" unless err.to_s.empty?
      [status.success?, out, err]
    end

    def format_for_github(text)
      "```\n#{text}```\n"
    end

    def copy_to_clipboard(text)
      Clipboard.copy(format_for_github(text))
      puts "#{COLORS[:green]}RSpec output copied to clipboard (GitHub-formatted).#{COLORS[:reset]}"
    rescue => e
      puts "#{COLORS[:red]}Failed to copy to clipboard: #{e.message}#{COLORS[:reset]}"
      puts format_for_github(text)
    end

    def run
      header
      specs = find_changed_spec_files
      _ok, out, err = run_specs(specs)
      puts "\n#{COLORS[:bold]}#{COLORS[:blue]}=== Copying to Clipboard ===#{COLORS[:reset]}\n\n"
      copy_to_clipboard([out, (err unless err.to_s.empty?)].compact.join("\n\nErrors:\n"))
    end
  end
end


