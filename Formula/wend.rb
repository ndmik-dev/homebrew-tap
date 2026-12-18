class Wend < Formula
  desc "Open links in the right browser profile from the macOS menu bar"
  homepage "https://ndmik.dev/apps/wend/"
  url "https://github.com/ndmik-dev/wend/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "d98845af672dbfb72a673b3341041971162bcdd3828ab2be2c4e38ab45fd1ed0"
  license "MIT"

  depends_on macos: :sonoma

  def install
    # Homebrew already sandboxes the build.
    inreplace "Scripts/bundle.sh", "swift build -c release", "swift build --disable-sandbox -c release"
    system "Scripts/bundle.sh"
    libexec.install "build/Wend.app", "Scripts/install.sh"
    bin.install_symlink libexec/"Wend.app/Contents/Helpers/wend"
    (bin/"wend-install").write <<~SH
      #!/bin/sh
      exec "#{opt_libexec}/install.sh" "#{opt_libexec}/Wend.app" /Applications
    SH
  end

  def caveats
    <<~EOS
      Run wend-install to copy Wend to /Applications and open it.
      Run it again after each upgrade. It restarts the installed app.
      Run wend init once to create your config, then choose Set as default browser in Wend.
    EOS
  end

  test do
    assert_equal "wend #{version}", shell_output("#{bin}/wend --version").strip
    system "/usr/bin/codesign", "--verify", "--strict", "--deep", libexec/"Wend.app"
    assert_path_exists bin/"wend-install"
  end
end
