class Spurlos < Formula
  desc "Show what a website sends to third parties before any click"
  homepage "https://github.com/mmohrx/spurlos"
  url "https://registry.npmjs.org/spurlos/-/spurlos-0.10.0.tgz"
  sha256 "234d5f0fc496bbb5713db46d21b72178ab701314610838174070df6135b9144d"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  def caveats
    <<~EOS
      spurlos needs its own browser, once and again if an update asks for it:
        spurlos install-browser
    EOS
  end

  test do
    assert_match "spurlos <url>", shell_output("#{bin}/spurlos --help")
    # without a browser it names the command that downloads it; no network needed
    ENV["PLAYWRIGHT_BROWSERS_PATH"] = testpath/"none"
    assert_match "spurlos install-browser", shell_output("#{bin}/spurlos example.com --lang en 2>&1", 2)
  end
end
