{ pkgs, inputs, ... }:
let
  inherit (pkgs) lib;
  emilSkills = [
    "animate"
    "animate-expo"
    "animation-performance"
    "animation-vocabulary"
    "apple-design"
    "ask-sonner"
    "break-ui"
    "emil-design-eng"
    "find-animation-opportunities"
    "improve-animations"
    "mobile-native"
    "pick-ui-library"
    "prototype"
    "review-animations"
    "write-swift"
  ];
  explicitOnlySkills = [
    "pick-ui-library"
    "prototype"
    "review-animations"
  ];
  installedName = name: if name == "prototype" then "emil-prototype" else name;
  skillNames = [
    "frontend-design"
    "impeccable"
  ]
  ++ map installedName emilSkills;
  engineVersion = lib.trim (builtins.readFile "${inputs.impeccable}/ENGINE_VERSION");
  engineTargets = {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm64";
    aarch64-darwin = "darwin-arm64";
  };
  engineTarget = engineTargets.${pkgs.stdenv.hostPlatform.system};
  asset = "impeccable-${engineTarget}";
  manifest = "${inputs.impeccable}/skill/scripts/engine-checksums.txt";
  # Each release row contains the engine version, asset name, and SHA-256 digest.
  rows = map (builtins.match "[[:space:]]*([^[:space:]]+)[[:space:]]+([^[:space:]]+)[[:space:]]+([[:xdigit:]]{64})[[:space:]]*") (
    lib.splitString "\n" (builtins.readFile manifest)
  );
  matches = builtins.filter (
    row: row != null && builtins.elemAt row 0 == engineVersion && builtins.elemAt row 1 == asset
  ) rows;
  engineChecksum =
    if builtins.length matches == 1 then
      builtins.elemAt (builtins.head matches) 2
    else
      throw "Expected one SHA-256 checksum for ${asset} v${engineVersion} in ${manifest}. Check the locked Impeccable release.";
  engine = pkgs.stdenvNoCC.mkDerivation {
    pname = "impeccable-engine";
    version = engineVersion;
    src = pkgs.fetchurl {
      url = "https://github.com/pbakaus/impeccable/releases/download/engine-v${engineVersion}/${asset}";
      sha256 = engineChecksum;
    };
    dontUnpack = true;
    nativeBuildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.autoPatchelfHook ];
    buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.stdenv.cc.cc.lib ];
    installPhase = ''
      runHook preInstall
      install -Dm755 "$src" "$out/bin/impeccable"
      runHook postInstall
    '';
    meta = {
      description = "Pinned runtime for the Impeccable design skill";
      license = lib.licenses.asl20;
      platforms = builtins.attrNames engineTargets;
    };
  };
in
pkgs.runCommand "design-skills"
  {
    passthru = { inherit skillNames; };
    meta = {
      description = "Anthropic, Emil Kowalski, and Impeccable agent design skills";
      license = [
        lib.licenses.asl20
        lib.licenses.mit
      ];
      platforms = builtins.attrNames engineTargets;
    };
  }
  ''
    mkdir -p "$out/share/agents" "$out/share/claude"
    ln -s ${inputs.anthropic-skills}/skills/frontend-design "$out/share/agents/frontend-design"
    ${lib.concatMapStringsSep "\n" (name: ''
      ln -s ${inputs.emilkowalski-skills}/skills/${name} "$out/share/agents/${installedName name}"
    '') (builtins.filter (name: !(builtins.elem name explicitOnlySkills)) emilSkills)}

    # Translate Claude's explicit-only policy to Codex's native policy metadata.
    ${lib.concatMapStringsSep "\n" (name: ''
      skill="$out/share/agents/${installedName name}"
      cp -R ${inputs.emilkowalski-skills}/skills/${name} "$skill"
      chmod -R u+w "$skill"
      mkdir -p "$skill/agents"
      test ! -e "$skill/agents/openai.yaml"
      printf 'policy:\n  allow_implicit_invocation: false\n' > "$skill/agents/openai.yaml"
    '') explicitOnlySkills}

    # Rename metadata as well as the directory, so discovery cannot shadow Matt's skill.
    substituteInPlace "$out/share/agents/emil-prototype/SKILL.md" \
      --replace-fail 'name: prototype' 'name: emil-prototype'

    for name in ${lib.escapeShellArgs (builtins.filter (name: name != "impeccable") skillNames)}; do
      ln -s "$out/share/agents/$name" "$out/share/claude/$name"
    done

    # Use upstream's complete provider bundles, including references, scripts and agents.
    cp -R ${inputs.impeccable}/.agents/skills/impeccable "$out/share/agents/impeccable"
    cp -R ${inputs.impeccable}/plugin/skills/impeccable "$out/share/claude/impeccable"
    for provider in agents claude; do
      skill="$out/share/$provider/impeccable"
      chmod -R u+w "$skill"
      patchShebangs "$skill/scripts/impeccable"
      mkdir -p "$skill/scripts/bin/${engineTarget}"
      binary="$skill/scripts/bin/${engineTarget}/impeccable"
      ln -s ${engine}/bin/impeccable "$binary"
      expected=$(cat "$skill/scripts/VERSION")
      actual=$("$binary" engine-probe)
      if [ "$actual" != "impeccable-engine $expected" ]; then
        echo "Impeccable $provider expects engine $expected, but the packaged binary reported '$actual'." >&2
        exit 1
      fi
    done

    mkdir -p "$out/share/licenses/design-skills"
    cp ${inputs.emilkowalski-skills}/LICENSE "$out/share/licenses/design-skills/emilkowalski"
    cp ${inputs.impeccable}/LICENSE "$out/share/licenses/design-skills/impeccable"
    cp ${inputs.impeccable}/NOTICE.md "$out/share/licenses/design-skills/impeccable-NOTICE.md"
  ''
