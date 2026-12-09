# `pod install` from the repo root stops at the first Podfile it finds.
# The Flutter iOS app lives in ios/, so continue the same command there.
ios_dir = File.expand_path('ios', __dir__)
abort "ios/Podfile is missing." unless File.exist?(File.join(ios_dir, 'Podfile'))

Dir.chdir(ios_dir) do
  exec('pod', *ARGV)
end
