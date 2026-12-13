{ pkgs, ... }:

let
  ollamaModels = [
    "qwen3:14b"
    "gpt-oss:20b"
  ];
in
{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;

    loadModels = ollamaModels;

    environmentVariables = {
      OLLAMA_KEEP_ALIVE = "10m";
    };
  };
}
