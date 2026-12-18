class Wanebar < Formula
  desc "Track AI coding limits and reset times in the macOS menu bar"
  homepage "https://ndmik.dev/apps/wanebar/"
  url "https://github.com/ndmik-dev/wanebar/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "9369f721e4a8493cc0a5168f3f266478bb4c64fee475109d864be663cf95788c"
  license "MIT"

  depends_on macos: :sonoma

  def install
    system "swift", "build", "-c", "release", "--product", "wane", "--disable-sandbox"
    bin.install ".build/release/wane"
    # Homebrew already sandboxes the build. Nested sandbox-exec fails on macOS.
    inreplace "Scripts/bundle.sh", "swift build -c release", "swift build --disable-sandbox -c release"
    system "Scripts/bundle.sh"
    libexec.install "build/WaneBar.app", "Scripts/install.sh"
    (bin/"wanebar-install").write <<~SH
      #!/bin/sh
      exec "#{opt_libexec}/install.sh" "#{opt_libexec}/WaneBar.app" /Applications
    SH
  end

  def caveats
    <<~EOS
      Run wanebar-install to copy WaneBar to /Applications and open it.
      Run it again after each brew upgrade. It restarts the installed app.
    EOS
  end

  test do
    assert_equal "wane #{version}", shell_output("#{bin}/wane --version").strip
    system "/usr/bin/codesign", "--verify", "--strict", libexec/"WaneBar.app"
    assert_path_exists bin/"wanebar-install"
  end
end
