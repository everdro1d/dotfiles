{ pkgs }: rec {
  hello = pkgs.hello;
  gcc = pkgs.gcc;
  default = hello;
}
