# Repackages the prebuilt GoReleaser release binaries — the same artifacts
# the thethingsnetwork/lorawan-stack homebrew tap installs. See ttn-lw-cli
# for the source build.
{
  lib,
  stdenvNoCC,
  fetchurl,
  installShellFiles,
  versionCheckHook,
}:

let
  srcs = {
    x86_64-linux = {
      suffix = "linux_amd64";
      hash = "sha256-lwn63NxB0oMOoY9Uwnf3vDFYbASczCsrAP7SC9GU0Ds=";
    };
    aarch64-linux = {
      suffix = "linux_arm64";
      hash = "sha256-LwVl4hyg334TbYedbl5+q1KCrnZOFrRvXxpDyh8yhRM=";
    };
    x86_64-darwin = {
      suffix = "darwin_amd64";
      hash = "sha256-XRG7R8+0WqcDCRKwl1+Ljx3miZ/Wj1Bf3POX+Q810Ik=";
    };
    aarch64-darwin = {
      suffix = "darwin_arm64";
      hash = "sha256-Erauqj/V43Kb5sRPnJN6i4nG99e2gFP9JHVt+EUelwc=";
    };
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ttn-lw-cli-bin";
  version = "3.37.0";

  src =
    let
      platform = srcs.${stdenvNoCC.hostPlatform.system};
    in
    fetchurl {
      url = "https://github.com/TheThingsNetwork/lorawan-stack/releases/download/v${finalAttrs.version}/lorawan-stack-cli_${finalAttrs.version}_${platform.suffix}.tar.gz";
      inherit (platform) hash;
    };

  nativeBuildInputs = [ installShellFiles ];

  installPhase = ''
    runHook preInstall

    install -Dm755 ttn-lw-cli $out/bin/ttn-lw-cli
    installShellCompletion --cmd ttn-lw-cli \
      --bash config/completion/bash/ttn-lw-cli \
      --zsh config/completion/zsh/_ttn-lw-cli \
      --fish config/completion/fish/ttn-lw-cli.fish

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Command-line interface of The Things Stack for LoRaWAN (prebuilt release binaries)";
    homepage = "https://www.thethingsindustries.com/docs/tools/cli/";
    changelog = "https://github.com/TheThingsNetwork/lorawan-stack/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "ttn-lw-cli";
    platforms = builtins.attrNames srcs;
  };
})
