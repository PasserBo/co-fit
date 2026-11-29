#!/usr/bin/env ruby
# frozen_string_literal: true
#
# 把一个已上传的 build 推给 TestFlight 外部测试组。
# 内部组会自动拿到新 build,外部组不会:每个 build 都要「填 What to Test → 加进组 → 提交 Beta 审核」。
#
# 用法:
#   scripts/testflight_external.rb            # 只看状态(默认取 pubspec 的 build number),不改任何东西
#   scripts/testflight_external.rb --submit   # 真的推送
#   scripts/testflight_external.rb 8 --submit # 指定 build number
#
# 文案取自 docs/release/app_store_connect_testflight.md:
#   - What to Test = §4.1 里以「v<版本> (<build>)」开头的代码块(没有就退出,先写文档)
#   - Beta 审核备注 = §4.2 里以「CoFit is a social fitness app」开头的代码块(每次覆盖,保持与文档一致)
# 只用 Ruby 标准库;key 配置与 scripts/upload_testflight.sh 相同。

require "base64"
require "json"
require "net/http"
require "openssl"

Encoding.default_external = Encoding::UTF_8
ROOT = File.expand_path("..", __dir__)
BUNDLE_ID = "com.passerbo.cofitapp"
DOC = File.join(ROOT, "docs/release/app_store_connect_testflight.md")
NOTES_PREFIX = "CoFit is a social fitness app"

submit = ARGV.delete("--submit")
pubspec_version = File.read(File.join(ROOT, "pubspec.yaml"))[/^version:\s*(\S+)/, 1]
version_name, pubspec_build = pubspec_version.split("+")
build_number = ARGV.first || pubspec_build

# ---- App Store Connect API ----
config_path = ENV.fetch("COFIT_ASC_CONFIG", File.expand_path("~/.config/cofit-release/config.json"))
abort "缺少 #{config_path}(keyId / issuerId)" unless File.exist?(config_path)
cfg = JSON.parse(File.read(config_path))
key_path = File.expand_path("~/.appstoreconnect/private_keys/AuthKey_#{cfg['keyId']}.p8")
abort "缺少私钥 #{key_path}" unless File.exist?(key_path)

def b64(s) = Base64.urlsafe_encode64(s).delete("=")

key = OpenSSL::PKey::EC.new(File.read(key_path))
now = Time.now.to_i
signing_input = [
  b64(JSON.dump({ alg: "ES256", kid: cfg["keyId"], typ: "JWT" })),
  b64(JSON.dump({ iss: cfg["issuerId"], iat: now, exp: now + 900, aud: "appstoreconnect-v1" })),
].join(".")
# OpenSSL 给的是 DER,JWT 要的是 r||s 各 32 字节。
der = OpenSSL::ASN1.decode(key.sign(OpenSSL::Digest.new("SHA256"), signing_input))
signature = der.value.map { |n| n.value.to_s(2).rjust(32, "\0") }.join
TOKEN = "#{signing_input}.#{b64(signature)}"

def api(method, path, body = nil)
  uri = URI("https://api.appstoreconnect.apple.com#{path}")
  req = Net::HTTP.const_get(method).new(uri)
  req["Authorization"] = "Bearer #{TOKEN}"
  req["Content-Type"] = "application/json"
  req.body = JSON.dump(body) if body
  res = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |h| h.request(req) }
  data = res.body.to_s.empty? ? nil : JSON.parse(res.body)
  abort "#{method} #{path} → #{res.code}\n#{JSON.pretty_generate(data)}" unless res.code.start_with?("2")
  data
end

# ---- 文案 ----
blocks = File.read(DOC).scan(/^```[^\n]*\n(.*?)^```/m).flatten.map(&:strip)
whats_new = blocks.find { |b| b.start_with?("v#{version_name} (#{build_number})") }
abort "文档里没有以「v#{version_name} (#{build_number})」开头的 What to Test,先写 #{DOC} §4.1" unless whats_new
review_notes = blocks.find { |b| b.start_with?(NOTES_PREFIX) }
abort "文档 §4.2 里找不到审核备注(以「#{NOTES_PREFIX}」开头)" unless review_notes

# ---- 状态 ----
app_id = api(:Get, "/v1/apps?filter[bundleId]=#{BUNDLE_ID}")["data"].first&.dig("id") or abort "找不到 App #{BUNDLE_ID}"
build = api(:Get, "/v1/builds?filter[app]=#{app_id}&filter[version]=#{build_number}")["data"].first
abort "App Store Connect 里还没有 build #{build_number}(刚上传要等 10–30 分钟处理)" unless build
build_id = build["id"]
state = build.dig("attributes", "processingState")
abort "build #{build_number} 还在处理:#{state}" unless state == "VALID"

external_groups = api(:Get, "/v1/apps/#{app_id}/betaGroups")["data"].reject { |g| g.dig("attributes", "isInternalGroup") }
abort "没有外部测试组" if external_groups.empty?
group_builds = external_groups.to_h do |g|
  [g["id"], api(:Get, "/v1/betaGroups/#{g['id']}/builds?limit=20")["data"].map { |b| b.dig("attributes", "version") }]
end
external_state = -> { api(:Get, "/v1/builds/#{build_id}/buildBetaDetail").dig("data", "attributes", "externalBuildState") }

puts "build #{version_name} (#{build_number}) 外部状态:#{external_state.call}"
external_groups.each do |g|
  puts "  组「#{g.dig('attributes', 'name')}」现有 build:#{group_builds[g['id']].join(', ')}"
end
puts "  What to Test #{whats_new.size} 字 / 审核备注 #{review_notes.size} 字(取自文档)"

unless submit
  puts "\n只查看。确认后加 --submit 推送。"
  exit
end

# ---- 推送 ----
loc = api(:Get, "/v1/builds/#{build_id}/betaBuildLocalizations")["data"].find { |l| l.dig("attributes", "locale") == "zh-Hans" }
if loc
  api(:Patch, "/v1/betaBuildLocalizations/#{loc['id']}",
      { data: { type: "betaBuildLocalizations", id: loc["id"], attributes: { whatsNew: whats_new } } })
else
  api(:Post, "/v1/betaBuildLocalizations",
      { data: { type: "betaBuildLocalizations", attributes: { locale: "zh-Hans", whatsNew: whats_new },
                relationships: { build: { data: { type: "builds", id: build_id } } } } })
end
puts "✔ What to Test 已写入"

api(:Patch, "/v1/betaAppReviewDetails/#{app_id}",
    { data: { type: "betaAppReviewDetails", id: app_id, attributes: { notes: review_notes } } })
puts "✔ Beta 审核备注已同步"

external_groups.each do |g|
  next if group_builds[g["id"]].include?(build_number)

  api(:Post, "/v1/betaGroups/#{g['id']}/relationships/builds", { data: [{ type: "builds", id: build_id }] })
  puts "✔ 已加进组「#{g.dig('attributes', 'name')}」"
end

if external_state.call == "READY_FOR_BETA_SUBMISSION"
  api(:Post, "/v1/betaAppReviewSubmissions",
      { data: { type: "betaAppReviewSubmissions", relationships: { build: { data: { type: "builds", id: build_id } } } } })
  puts "✔ 已提交 Beta 审核"
end

puts "\n现在外部状态:#{external_state.call}(IN_BETA_TESTING = 外部测试者已可更新;WAITING_FOR_BETA_REVIEW = 等 Apple 审核)"
