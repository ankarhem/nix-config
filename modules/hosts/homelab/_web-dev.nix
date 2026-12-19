{ pkgs, ... }:
{
  # Run binaries downloaded at runtime (Playwright/Puppeteer browsers, Electron,
  # Prisma engines) on NixOS. npm `.node` addons load inside Nix's node and are
  # unaffected by nix-ld.
  programs.nix-ld = {
    enable = true;
    # Playwright's Chromium runtime deps (playwright-core nativeDeps.js,
    # ubuntu24.04) plus fontconfig/freetype for font rendering. If a browser
    # ever needs another library the loader error names it; add the matching
    # nixpkgs package here.
    libraries = with pkgs; [
      alsa-lib
      at-spi2-core
      cairo
      cups
      dbus
      expat
      glib
      libdrm
      libgbm
      libX11
      libxcb
      libXcomposite
      libXdamage
      libXext
      libXfixes
      libXrandr
      libxkbcommon
      nspr
      nss
      pango
      fontconfig
      freetype
    ];
  };

  environment.sessionVariables = {
    # NixOS is not an apt distro; Playwright's Ubuntu/ldd host check false-fails.
    # Install browsers with `npx playwright install chromium` (not --with-deps).
    PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "1";
    # Headless host: print URLs instead of launching Chrome. BROWSER covers
    # gh --web, xdg-open, Python webbrowser; the GIO pair covers GLib callers.
    BROWSER = "echo";
    GIO_LAUNCH_DESKTOP = "/nonexistent";
    GIO_USE_PORTALS = "0";
  };

  # Dev servers need no firewall rule: tailscaled (netfilter mode on) puts
  # `-i tailscale0 -j ACCEPT` at the top of INPUT, so anything bound to 0.0.0.0
  # is already reachable from the tailnet (restrict via Tailscale ACLs); eth0
  # stays closed by nixos-fw. Prefer `ssh -L` when a secure context is needed.
}
