class TimeClock < Formula
  desc "Menu bar app that clocks working time into a CSV with one row per day"
  homepage "https://github.com/gianhiltbrunner/time-clock"
  url "https://github.com/gianhiltbrunner/time-clock/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "27579c87981597a879b1bc33d229d26094beed1254133a7059cc6676c7967915"
  license "MIT"
  head "https://github.com/gianhiltbrunner/time-clock.git", branch: "main"

  depends_on macos: :ventura

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release"
    bin_path = Utils.safe_popen_read("swift", "build", "--disable-sandbox", "-c", "release", "--show-bin-path").strip
    system "scripts/make-app.sh", "#{bin_path}/TimeClock", prefix/"Time Clock.app", version.to_s
    (bin/"time-clock").write <<~SH
      #!/bin/sh
      exec open "#{opt_prefix}/Time Clock.app"
    SH
  end

  def caveats
    <<~EOS
      Start it with:
        time-clock
      To show it in Launchpad and Spotlight:
        ln -sf "#{opt_prefix}/Time Clock.app" ~/Applications/
    EOS
  end

  test do
    assert_path_exists prefix/"Time Clock.app/Contents/MacOS/TimeClock"
    assert_match "time-clock", (prefix/"Time Clock.app/Contents/Info.plist").read
  end
end
