class Skywave < Formula
  desc "Play independent radio and keep the last minute from the macOS menu bar"
  homepage "https://ndmik.dev/apps/skywave/"
  url "https://github.com/ndmik-dev/skywave/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "56dbd0c022f8b4f95844065c3262efe326d45335f3a3ac7f892d12e8c6c2e149"
  license "MIT"

  depends_on macos: :sonoma

  def install
    # Homebrew already sandboxes the build. Nested sandbox-exec fails on macOS.
    inreplace "Scripts/bundle.sh", "swift build -c release", "swift build --disable-sandbox -c release"
    system "Scripts/bundle.sh"
    libexec.install "build/Skywave.app", "Scripts/install.sh"
    (bin/"skywave-install").write <<~SH
      #!/bin/sh
      exec "#{opt_libexec}/install.sh" "#{opt_libexec}/Skywave.app" /Applications
    SH
  end

  def caveats
    <<~EOS
      Run skywave-install to copy Skywave to /Applications and open it.
      Run it again after each brew upgrade. It restarts the installed app.
    EOS
  end

  test do
    assert_match "catalog ok", shell_output("#{libexec}/Skywave.app/Contents/MacOS/Skywave --check")
    system "/usr/bin/codesign", "--verify", "--strict", libexec/"Skywave.app"
    assert_path_exists bin/"skywave-install"
  end
end
