{ writeShellApplication, python3, qemu }:
writeShellApplication {
  name = "desktop-lab";
  runtimeInputs = [ python3 ];
  text = ''
    export DESKTOP_LAB_QEMU=${qemu}
    exec python3 ${./desktop-lab.py} "$@"
  '';
}
