class CcOverlay < Formula
  desc "Claude Code & Codex CLI usage overlay for macOS menu bar"
  homepage "https://github.com/jadru/homebrew-cc-overlay"
  url "https://github.com/jadru/homebrew-cc-overlay/releases/download/v1.1.1/CC-Overlay-v1.1.1-macos.zip"
  sha256 "d3942d74d74a65e64d50efc0a6819fe484623c853a0fcee5b5a3a86b7542f8cd"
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
