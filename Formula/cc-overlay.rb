class CcOverlay < Formula
  desc "Claude Code & Codex CLI usage overlay for macOS menu bar"
  homepage "https://github.com/jadru/homebrew-cc-overlay"
  url "https://github.com/jadru/homebrew-cc-overlay/releases/download/v1.2.0/CC-Overlay-v1.2.0-macos.zip"
  sha256 "fe7f36f037ebb2180d2f58630b689b96221b8ef797d859a969d7c736b9e35a5d"
  license "MIT"

  depends_on :macos => :sequoia

  def install
    app_bundle = buildpath
    unless app_bundle.directory? && app_bundle.basename.to_s == "CC-Overlay.app"
      odie "Release archive must contain CC-Overlay.app"
    end

    destination = prefix/"CC-Overlay.app"
    destination.mkpath
    system "ditto", app_bundle/"Contents", destination/"Contents"

    executable = prefix/"CC-Overlay.app/Contents/MacOS/cc-overlay"
    wrapper = bin/"cc-overlay"
    wrapper.write <<~SH
      #!/bin/bash
      exec "#{executable}" "$@"
    SH
    wrapper.chmod 0755
  end

  test do
    assert_predicate bin/"cc-overlay", :executable?
    assert_predicate prefix/"CC-Overlay.app/Contents/Info.plist", :exist?
    bundle = prefix/"CC-Overlay.app/Contents/Resources/CC-Overlay_CCOverlay.bundle"
    resources = bundle/"Contents/Resources"
    resources = bundle unless resources.directory?
    %w[ProviderIcons/claude-code.svg ProviderIcons/codex.svg].each do |resource|
      assert_predicate resources/resource, :exist?
    end
  end
end
