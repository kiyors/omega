{
  pkgs,
  crucibleLib,
  rustToolchain,
}:

crucibleLib.toolchain {
  # Carries rust-analyzer for its rustc and exports RUST_SRC_PATH.
  rust = rustToolchain;
  packages =
    with pkgs;
    [
      openssl
      pkg-config
      taplo
    ]
    ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      pkgs.libiconv
    ];

  shellHook = ''
    unset SDKROOT
    unset DEVELOPER_DIR
    export PATH="/usr/bin:/usr/sbin:/usr/local/bin:$PATH"
  '';
}
