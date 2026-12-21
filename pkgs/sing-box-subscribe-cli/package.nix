{
  lib,
  fetchFromGitHub,
  buildGoModule,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "sing-box-subscribe-cli";
  version = "1.0.5";
  __structuredAttrs = true;
  src = fetchFromGitHub {
    owner = "rainbend";
    repo = "sing-box-subscribe-cli";
    hash = "sha256-Q8A+MIBcVK3hbCunIqLS3YupMuSYHqxH+fQHVUVzJVg=";
    tag = "v${finalAttrs.version}";
  };
  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.version=${finalAttrs.version}"
  ];
  vendorHash = "sha256-komX1AmHt2NoF1x6xsNa2RFkfVzOXfYEMPhT0zwMxjw=";
  subPackages = [ "cmd/sing-box-subscribe-cli" ];
  meta = {
    description = "Pure Go CLI for generating sing-box config.json from subscriptions and templates";
    mainProgram = "sing-box-subscribe-cli";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    license = lib.licenses.asl20;
  };
  passthru.updateScript = nix-update-script { };
})
