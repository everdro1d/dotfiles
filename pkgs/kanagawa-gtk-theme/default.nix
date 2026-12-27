{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  gnome-themes-extra,
  sassc,
  themeName ? "Kanagawa",
  themeVariants ? [ ], # e.g. [ "default" "green" ] or [ "all" ]
  colorVariants ? [ ], # e.g. [ "dark" "light" ]
  sizeVariants ? [ ],  # e.g. [ "standard" "compact" ]
  tweaks ? [ ],        # e.g. [ "dragon" "black" "float" "outline" "macos" ]
}:

stdenvNoCC.mkDerivation {
  pname = "kanagawa-gtk-theme";
  version = "0-unstable-2026-12-11";

  src = fetchFromGitHub {
    owner = "Fausto-Korpsvart";
    repo = "Kanagawa-GKT-Theme";
    rev = "55ca4ba249eba21f861b9866b71ab41bb8930318";
    hash = "sha256-UdMoMx2DoovcxSp/zBZ3PRv/Qpj+prd0uPm1gmdak2E=";
  };

  nativeBuildInputs = [
    sassc
  ];

  propagatedUserEnvPkgs = [
    gnome-themes-extra
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/themes

    # build normally (lotus and wave) with tweaks and options
    bash themes/install.sh \
      --dest $out/share/themes \
      --name "${themeName}" \
      ${lib.optionalString (themeVariants != [ ]) "--theme ${builtins.toString themeVariants}"} \
      ${lib.optionalString (colorVariants != [ ]) "--color ${builtins.toString colorVariants}"} \
      ${lib.optionalString (sizeVariants != [ ]) "--size ${builtins.toString sizeVariants}"} \
      ${lib.optionalString (tweaks != [ ]) "--tweaks ${builtins.toString tweaks}"}

    # build dragon too when nothing specific is defined
    ${lib.optionalString (tweaks == [ ] && (colorVariants == [ ] || builtins.elem "dark" colorVariants)) ''
      bash themes/install.sh \
        --dest $out/share/themes \
        --name "${themeName}" \
        --color dark \
        --tweaks dragon \
        ${lib.optionalString (themeVariants != [ ]) "--theme ${builtins.toString themeVariants}"} \
        ${lib.optionalString (sizeVariants != [ ]) "--size ${builtins.toString sizeVariants}"}
    ''}

    runHook postInstall
  '';

  meta = {
    description = "GTK theme with the Kanagawa colour palette";
    homepage = "https://github.com/Fausto-Korpsvart/Kanagawa-GKT-Theme";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
