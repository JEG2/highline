# coding: utf-8

# mruby has no Kernel#require: the files of a mrbgem are compiled together.
module HighLineMrbgem
  REQUIRE = /^\s*require(?:_relative)? .*$/

  # Declares how to build copies of the files without their requires. The
  # line numbers do not change.
  # @return [Array<String>] the copies
  def self.strip_requires(spec, files, root)
    files.map do |name|
      source = File.join(root, name)
      copy = File.join(spec.build_dir, "stripped", name)

      Rake::FileTask.define_task(copy => [source, __FILE__]) do
        FileUtils.mkdir_p(File.dirname(copy))
        File.write(copy, File.read(source).gsub(REQUIRE, ""))
      end
      copy
    end
  end
end
