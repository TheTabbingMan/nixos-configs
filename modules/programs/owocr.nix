{...}: {
  flake.homeModules.programs = {pkgs, ...}: let
    owocrWithTk = pkgs.owocr.overridePythonAttrs (old: {
      dependencies =
        (old.dependencies or [])
        ++ [pkgs.python314Packages.tkinter];
    });

    fixedOwocr = owocrWithTk.overrideAttrs (old: {
      buildInputs =
        (old.buildInputs or [])
        ++ [pkgs.gst_all_1.gstreamer];

      nativeBuildInputs =
        (old.nativeBuildInputs or [])
        ++ [
          pkgs.gobject-introspection
          pkgs.wrapGAppsHook3
        ];
    });
  in {
    systemd.user.services.owocr = {
      Unit = {
        Description = "owocr ocr software";
        After = ["graphical-session.target"];
      };
      Service = {
        ExecStart = "${fixedOwocr}/bin/owocr";
        Restart = "on-failure";
        Environment = [
          "DISPLAY=:0"
        ];
      };
      Install = {
        WantedBy = ["graphical-session.target"];
      };
    };
  };
}
