class Wanebar < Formula
  desc "Track AI coding limits and reset times in the macOS menu bar"
  homepage "https://ndmik.dev/apps/wanebar/"
  url "https://github.com/ndmik-dev/wanebar/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "48b4ccc3140abd31c85b835875942bff2b560b76dd1dc3113f215e849a483c9b"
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
