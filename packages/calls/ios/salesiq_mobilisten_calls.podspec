#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint salesiq_mobilisten.podspec` to validate before publishing.
#
require 'digest'
require 'fileutils'
require 'tmpdir'

# The MobilistenCalls iOS SDK has no CocoaPods release. Swift Package Manager gets it from
# https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP (see salesiq_mobilisten_calls/Package.swift). For CocoaPods,
# this podspec downloads the SDK's XCFramework zip from the same release during `pod install`,
# checks its SHA-256, and links the frameworks with `vendored_frameworks`.
# The download is in the podspec body because CocoaPods does not run `prepare_command` for the
# local `:path` pods that Flutter installs.
#
# To update the SDK:
# 1. Set the same version in salesiq_mobilisten_calls/Package.swift (`exact:`).
# 2. Set `sdk_version` and `sdk_checksum` below (`shasum -a 256 MobilistenCalls.zip`), and update
#    `sdk_frameworks` to match the product's targets in the SDK's Package.swift.
# 3. Build the example app with CocoaPods and with Swift Package Manager.
sdk_version    = '11.2.1'
sdk_url        = "https://github.com/zoho/SalesIQ-Mobilisten-iOS-SP/releases/download/#{sdk_version}/MobilistenCalls.zip"
sdk_checksum   = 'bc69a66a4fda1b1900d0fa75ad4acaa2319f6bd9ae35ad648af01f455b0881c0'
# The targets of the `MobilistenCalls` product.
sdk_frameworks = %w[MobilistenCalls MeetingClient WebRTC WebRTCExtras]

plugin_dir = File.expand_path(File.dirname(__FILE__))
sdk_root   = File.join(plugin_dir, 'Frameworks')
sdk_dir    = File.join(sdk_root, sdk_version)
sdk_marker = File.join(sdk_dir, '.complete')

unless File.exist?(sdk_marker)
  FileUtils.mkdir_p(sdk_root)
  # Work in a temporary folder next to the target, so a failed or parallel run leaves nothing
  # half-written in `sdk_dir`.
  Dir.mktmpdir('download-', sdk_root) do |tmp|
    zip = File.join(tmp, 'sdk.zip')
    puts "salesiq_mobilisten_calls: downloading the MobilistenCalls iOS SDK #{sdk_version}"
    system('curl', '-fsSL', '--retry', '3', '-o', zip, sdk_url) or
      raise "salesiq_mobilisten_calls: could not download the MobilistenCalls iOS SDK from #{sdk_url}"
    actual = Digest::SHA256.file(zip).hexdigest
    unless actual == sdk_checksum
      raise "salesiq_mobilisten_calls: checksum mismatch for #{sdk_url}: expected #{sdk_checksum}, got #{actual}"
    end
    unzipped = File.join(tmp, 'unzipped')
    system('unzip', '-q', '-o', zip, '-d', unzipped) or
      raise "salesiq_mobilisten_calls: could not unzip the MobilistenCalls iOS SDK"
    # Some frameworks in the zip are read-only. CocoaPods signs the embedded copy in place, and
    # codesign cannot replace the signature of a read-only file, so the device rejects the app.
    FileUtils.chmod_R('u+w', unzipped)
    staged = File.join(tmp, 'staged')
    FileUtils.mkdir_p(staged)
    sdk_frameworks.each do |name|
      framework = File.join(unzipped, "#{name}.xcframework")
      raise "salesiq_mobilisten_calls: #{name}.xcframework is not in #{sdk_url}" unless File.directory?(framework)
      FileUtils.mv(framework, staged)
    end
    FileUtils.touch(File.join(staged, '.complete'))
    FileUtils.rm_rf(sdk_dir)
    File.rename(staged, sdk_dir)
  end
end

Pod::Spec.new do |s|
  s.name             = 'salesiq_mobilisten_calls'
  s.version          = '1.3.5'
  s.summary          = 'A new Flutter plugin for SalesIQ Mobilisten Calls'
  s.description      = <<-DESC
SalesIQ Mobilisten Calls Flutter Plugin
                       DESC
  s.homepage         = 'http://mobilisten.io'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Rishabh Raghunath' => 'support@zohosalesiq.com' }
  s.source           = { :path => '.' }
  s.source_files = 'salesiq_mobilisten_calls/Sources/salesiq_mobilisten_calls/**/*'
  s.dependency 'Flutter'
  # The Mobilisten core frameworks come from the salesiq_mobilisten plugin's pod.
  s.dependency 'salesiq_mobilisten'
  s.vendored_frameworks = sdk_frameworks.map { |name| "Frameworks/#{sdk_version}/#{name}.xcframework" }
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
