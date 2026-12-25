class Wend < Formula
  desc "Open links in the right browser profile from the macOS menu bar"
  homepage "https://ndmik.dev/apps/wend/"
  url "https://github.com/ndmik-dev/wend/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "6eb51bd535b13db165cf9cd2a7bf490ceeedd1bf6191dd1d0f054f572f2fd7e4"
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
      Choose your profiles in setup and set Wend as your default browser.
    EOS
  end

  test do
    assert_equal "wend #{version}", shell_output("#{bin}/wend --version").strip
    system "/usr/bin/codesign", "--verify", "--strict", "--deep", libexec/"Wend.app"
    assert_path_exists bin/"wend-install"
  end
end
