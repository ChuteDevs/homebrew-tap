cask "chute" do
  version "1.3.0"
  sha256 "a18c228efd28d35d56afed0c939f1bbc387362a086e8e975e6f7a29d68b8ea4a"

  url "https://download.chute.life/macos/#{version}/ChuteMac.#{version}.zip"
  name "Chute"
  desc "Rule-based network debugging proxy"
  homepage "https://chute.life/"

  livecheck do
    url "https://download.chute.life/macos/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on macos: :monterey

  app "ChuteMac.app"

  # Chute's helper restores the system proxy and DNS after the app quits, then
  # exits. The script waits for that: an upgrade that opens the new version while
  # the old helper is still running leaves Chute unable to register its helper.
  # Do not add `launchctl:` here. Homebrew runs it before `quit:`, and without the
  # helper the Mac is left pointing at a proxy that is gone.
  # The two files exist only on macOS 12; later versions run the helper from
  # inside the app bundle.
  uninstall quit:   "com.R3Studio.Chute-Mac",
            script: {
              executable:   "/bin/sh",
              args:         ["-c", <<~SH],
                tries=0
                while /usr/bin/pgrep -qf com.R3Studio.ChuteHelper && [ $tries -lt 15 ]; do
                  sleep 1
                  tries=$((tries + 1))
                done
              SH
              must_succeed: false,
            },
            delete: [
              "/Library/LaunchDaemons/com.R3Studio.ChuteHelper.plist",
              "/Library/PrivilegedHelperTools/com.R3Studio.ChuteHelper",
            ]

  zap delete: "/Library/Application Support/Chute",
      trash:  [
        "~/Library/Application Scripts/com.R3Studio.Chute-Mac.ContentDecoder",
        "~/Library/Application Support/com.R3Studio.Chute-Mac",
        "~/Library/Application Support/CrashReporter/ChuteMac_*.plist",
        "~/Library/Caches/com.crashlytics.data/com.R3Studio.Chute-Mac",
        "~/Library/Caches/com.R3Studio.Chute-Mac",
        "~/Library/Containers/com.R3Studio.Chute-Mac.ContentDecoder",
        "~/Library/HTTPStorages/com.R3Studio.Chute-Mac",
        "~/Library/Preferences/com.R3Studio.Chute-Mac.plist",
      ]
end
