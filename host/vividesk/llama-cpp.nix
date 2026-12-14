{ pkgs, ... }:

let
  swiftModel = pkgs.fetchurl {
    name = "Swift-1.5-Qwen3.8-27B-GSQ-RCO-IQ3_XXS.gguf";
    url = "https://huggingface.co/ukisai/Swift-1.5-Qwen3.8-27B-GSQ-RCO-GGUF/resolve/main/Swift-1.5-Qwen3.8-27B-GSQ-RCO-IQ3_XXS.gguf";
    hash = "sha256-hpabi95y5gK/tC3rg+uLs3BsjxQlBkH2RE3SNV+TSsI=";
  };
in
{
  services.llama-cpp = {
    enable = true;
    package = pkgs.llama-cpp-rocm;
    settings = {
      host = "127.0.0.1";
      port = 8080;
      model = "${swiftModel}";
      alias = "swift-1.5-27b";
      ctx-size = 32768;
      n-gpu-layers = 99;
      jinja = true;
      reasoning = "off";
    };
  };
}
