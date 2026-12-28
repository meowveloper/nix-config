# Clipboard-history applet for the COSMIC panel (community: cosmic-utils).
# Not on Flathub, so it is packaged natively here. Expression adapted from
# nixos-cosmic (https://github.com/lilyinstarlight/nixos-cosmic).
{
  lib,
  fetchFromGitHub,
  libcosmicAppHook,
  rustPlatform,
  just,
  sqlite,
  stdenv,
  nix-update-script,
}:

rustPlatform.buildRustPackage {
  pname = "cosmic-ext-applet-clipboard-manager";
  version = "0.1.0-unstable-2025-03-05";

  src = fetchFromGitHub {
    owner = "cosmic-utils";
    repo = "clipboard-manager";
    rev = "fcab4b7b8d4934bc8bcdeec33a63628655fd7d57";
    hash = "sha256-TtYcr2BZCDI9FPHSO22pvWEV/BPiT74JTXhkdBBZrig=";
  };

  useFetchCargoVendor = true;
  cargoHash = "sha256-OabpLa0mkpSOXIiJnNbnbV2QU8aTC6ybdwLNBpjm0aQ=";

  nativeBuildInputs = [
    libcosmicAppHook
    just
  ];

  # sqlx (used by the vendored cosmic crates) links against system sqlite3.
  buildInputs = [ sqlite ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "env-dst"
    "${placeholder "out"}/etc/profile.d/cosmic-ext-applet-clipboard-manager.sh"
    "--set"
    "bin-src"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/cosmic-ext-applet-clipboard-manager"
  ];

  preCheck = ''
    export XDG_RUNTIME_DIR="$TMP"
  '';

  # wl-clipboard-rs 0.8.1 (git fork pinned in Cargo.lock) fails type inference on Rust 1.100
  # (rust-lang/rust#148922): collect() infers '!' as the Ok type. Annotate it explicitly.
  postPatch = ''
    substituteInPlace "$cargoDepsCopy"/source-git-*/wl-clipboard-rs-*/src/copy.rs \
      --replace-fail 'let result: Result<_, _> = results.into_iter().collect();' \
                     'let result: Result<(), Error> = results.into_iter().collect();'
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/cosmic-utils/clipboard-manager";
    description = "Clipboard manager applet for the COSMIC Desktop Environment";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "cosmic-ext-applet-clipboard-manager";
  };
}
