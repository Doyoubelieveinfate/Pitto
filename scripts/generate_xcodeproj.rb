#!/usr/bin/env ruby
# frozen_string_literal: true

require "xcodeproj"
require "fileutils"

ROOT = File.expand_path("..", __dir__)
PROJECT_PATH = File.join(ROOT, "Pitto.xcodeproj")

FileUtils.rm_rf(PROJECT_PATH)

project = Xcodeproj::Project.new(PROJECT_PATH)
project.root_object.attributes["LastSwiftUpdateCheck"] = "2650"
project.root_object.attributes["LastUpgradeCheck"] = "2650"

def add_group(project, name, path)
  group = project.main_group.find_subpath(path, true)
  group.set_source_tree("<group>")
  group
end

app_group = add_group(project, "PittoApp", "PittoApp")
shared_group = add_group(project, "SharedKit", "SharedKit")
widget_group = add_group(project, "PittoWidgetExtension", "PittoWidgetExtension")
notification_group = add_group(project, "PittoNotificationService", "PittoNotificationService")
tests_group = add_group(project, "PittoTests", "PittoTests")
ui_tests_group = add_group(project, "PittoUITests", "PittoUITests")
docs_group = add_group(project, "docs", "docs")

app_target = project.new_target(:application, "Pitto", :ios, "17.0")
widget_target = project.new_target(:app_extension, "PittoWidgetExtension", :ios, "17.0")
notification_target = project.new_target(:app_extension, "PittoNotificationService", :ios, "17.0")
tests_target = project.new_target(:unit_test_bundle, "PittoTests", :ios, "17.0")
ui_tests_target = project.new_target(:ui_test_bundle, "PittoUITests", :ios, "17.0")

project.root_object.attributes["TargetAttributes"] ||= {}
[
  app_target,
  widget_target,
  notification_target,
  tests_target,
  ui_tests_target
].each do |target|
  project.root_object.attributes["TargetAttributes"][target.uuid] = {
    "CreatedOnToolsVersion" => "26.5"
  }
end

def add_files(group, target, pattern)
  Dir.glob(File.join(ROOT, pattern)).sort.each do |path|
    next if File.directory?(path)

    relative = path.sub("#{ROOT}/", "")
    file = group.files.find { |existing| existing.path == File.basename(path) } || group.new_file(relative)
    case File.extname(path)
    when ".swift"
      target.add_file_references([file])
    when ".xcassets", ".xcprivacy"
      target.resources_build_phase.add_file_reference(file, true)
    end
  end
end

def add_resource(group, target, relative_path)
  file = group.files.find { |existing| existing.path == relative_path } || group.new_file(relative_path)
  target.resources_build_phase.add_file_reference(file, true)
end

shared_files = Dir.glob(File.join(ROOT, "SharedKit/*.swift")).sort
shared_files.each do |path|
  file = shared_group.new_file(path.sub("#{ROOT}/", ""))
  [app_target, widget_target, tests_target].each { |target| target.add_file_references([file]) }
end

Dir.glob(File.join(ROOT, "PittoApp/*.swift")).sort.each do |path|
  file = app_group.new_file(path.sub("#{ROOT}/", ""))
  app_target.add_file_references([file])
  tests_target.add_file_references([file]) if File.basename(path) != "PittoApp.swift"
end

Dir.glob(File.join(ROOT, "PittoWidgetExtension/*.swift")).sort.each do |path|
  file = widget_group.new_file(path.sub("#{ROOT}/", ""))
  widget_target.add_file_references([file])
end

Dir.glob(File.join(ROOT, "PittoNotificationService/*.swift")).sort.each do |path|
  file = notification_group.new_file(path.sub("#{ROOT}/", ""))
  notification_target.add_file_references([file])
end

Dir.glob(File.join(ROOT, "PittoTests/*.swift")).sort.each do |path|
  file = tests_group.new_file(path.sub("#{ROOT}/", ""))
  tests_target.add_file_references([file])
end

Dir.glob(File.join(ROOT, "PittoUITests/*.swift")).sort.each do |path|
  file = ui_tests_group.new_file(path.sub("#{ROOT}/", ""))
  ui_tests_target.add_file_references([file])
end

assets = app_group.new_file("PittoApp/Assets.xcassets")
app_target.resources_build_phase.add_file_reference(assets, true)
privacy = app_group.new_file("PittoApp/PrivacyInfo.xcprivacy")
app_target.resources_build_phase.add_file_reference(privacy, true)

Dir.glob(File.join(ROOT, "PittoApp/*.lproj/*.strings")).sort.each do |path|
  file = app_group.new_file(path.sub("#{ROOT}/", ""))
  app_target.resources_build_phase.add_file_reference(file, true)
end

["README.md", "docs/ReleaseChecklist.md", "docs/SpecificationCoverage.md", "docs/AppStoreSubmission.md"].each do |relative|
  next unless File.exist?(File.join(ROOT, relative))

  docs_group.new_file(relative)
end

embed_phase = app_target.new_copy_files_build_phase("Embed App Extensions")
embed_phase.symbol_dst_subfolder_spec = :plug_ins
[widget_target, notification_target].each do |extension_target|
  product = extension_target.product_reference
  build_file = embed_phase.add_file_reference(product)
  build_file.settings = { "ATTRIBUTES" => ["RemoveHeadersOnCopy"] }
  app_target.add_dependency(extension_target)
end

tests_target.add_dependency(app_target)
ui_tests_target.add_dependency(app_target)

def configure_common(target)
  target.build_configurations.each do |config|
    settings = config.build_settings
    settings["IPHONEOS_DEPLOYMENT_TARGET"] = "17.0"
    settings["SWIFT_VERSION"] = "6.0"
    settings["ENABLE_USER_SCRIPT_SANDBOXING"] = "YES"
    settings["CLANG_ANALYZER_LOCALIZABILITY_NONLOCALIZED"] = "YES"
    settings["DEVELOPMENT_TEAM"] = "YCWQR39M6L"
    settings["CODE_SIGN_STYLE"] = "Automatic"
    settings["ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS"] = "YES"
    settings["CURRENT_PROJECT_VERSION"] = "4"
    settings["MARKETING_VERSION"] = "1.0"
  end
end

[app_target, widget_target, notification_target, tests_target, ui_tests_target].each { |target| configure_common(target) }

app_target.build_configurations.each do |config|
  settings = config.build_settings
  settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.doyoubelieveinfate.pitto"
  settings["INFOPLIST_FILE"] = "PittoApp/Info.plist"
  settings["CODE_SIGN_ENTITLEMENTS"] = "PittoApp/Pitto.entitlements"
  settings["ASSETCATALOG_COMPILER_APPICON_NAME"] = "AppIcon"
  settings["PRODUCT_NAME"] = "Pitto"
  settings["GENERATE_INFOPLIST_FILE"] = "NO"
  settings["SUPPORTED_PLATFORMS"] = "iphoneos iphonesimulator"
  settings["TARGETED_DEVICE_FAMILY"] = "1"
  settings["SUPPORTS_MACCATALYST"] = "NO"
end

widget_target.build_configurations.each do |config|
  settings = config.build_settings
  settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.doyoubelieveinfate.pitto.widget"
  settings["INFOPLIST_FILE"] = "PittoWidgetExtension/Info.plist"
  settings["CODE_SIGN_ENTITLEMENTS"] = "PittoWidgetExtension/PittoWidgetExtension.entitlements"
  settings["GENERATE_INFOPLIST_FILE"] = "NO"
  settings["APPLICATION_EXTENSION_API_ONLY"] = "YES"
  settings["SKIP_INSTALL"] = "YES"
  settings["PRODUCT_NAME"] = "PittoWidgetExtension"
end

notification_target.build_configurations.each do |config|
  settings = config.build_settings
  settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.doyoubelieveinfate.pitto.notification-service"
  settings["INFOPLIST_FILE"] = "PittoNotificationService/Info.plist"
  settings["CODE_SIGN_ENTITLEMENTS"] = "PittoNotificationService/PittoNotificationService.entitlements"
  settings["GENERATE_INFOPLIST_FILE"] = "NO"
  settings["APPLICATION_EXTENSION_API_ONLY"] = "YES"
  settings["SKIP_INSTALL"] = "YES"
  settings["PRODUCT_NAME"] = "PittoNotificationService"
end

tests_target.build_configurations.each do |config|
  settings = config.build_settings
  settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.doyoubelieveinfate.pitto.tests"
  settings["GENERATE_INFOPLIST_FILE"] = "YES"
  settings["TEST_HOST"] = "$(BUILT_PRODUCTS_DIR)/Pitto.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/Pitto"
  settings["BUNDLE_LOADER"] = "$(TEST_HOST)"
  settings["PRODUCT_NAME"] = "PittoTests"
end

ui_tests_target.build_configurations.each do |config|
  settings = config.build_settings
  settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.doyoubelieveinfate.pitto.uitests"
  settings["GENERATE_INFOPLIST_FILE"] = "YES"
  settings["TEST_TARGET_NAME"] = "Pitto"
  settings["PRODUCT_NAME"] = "PittoUITests"
end

scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(app_target)
scheme.add_build_target(widget_target)
scheme.add_build_target(notification_target)
scheme.set_launch_target(app_target)
scheme.add_test_target(tests_target)
scheme.add_test_target(ui_tests_target)
scheme.save_as(PROJECT_PATH, "Pitto", true)

project.save
puts "Generated #{PROJECT_PATH}"
