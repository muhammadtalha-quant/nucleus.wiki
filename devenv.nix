{ pkgs, lib, config, inputs, ... }:

{
  packages = with pkgs; [
    marksman
    markdownlint-cli2
    markdown-toc
  ];
}
