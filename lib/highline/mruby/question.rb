# coding: utf-8

class HighLine
  class Question
    private

    # mruby has no Pathname and $PROGRAM_NAME.
    def default_directory
      File.expand_path(File.dirname($0 || "."))
    end

    def completes_files?
      completion == File
    end

    # mruby has no Dir.glob. Only the names of the files of the directory are
    # compared, so the pattern can not have "/".
    def files_in_directory
      pattern = glob_to_regexp(glob)
      names = Dir.children(directory.to_s).sort
      names = names.reject { |name| name.start_with?(".") } unless
        glob.start_with?(".")
      names.select { |name| name =~ pattern }
    end

    # Supports *, ?, [a-z], [!a-z] and {a,b}.
    def glob_to_regexp(glob)
      depth = 0
      source = glob.chars.map do |char|
        case char
        when "*" then ".*"
        when "?" then "."
        when "[", "]", "-" then char
        when "!" then "^"
        when "{"
          depth += 1
          "(?:"
        when "}"
          depth -= 1
          ")"
        when "," then depth > 0 ? "|" : ","
        else Regexp.escape(char)
        end
      end.join
      Regexp.new("\\A#{source}\\z")
    end
  end
end
