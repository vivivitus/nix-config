{ ... }:

{
  programs.opencode = {
    enable = true;

    settings = {
      "$schema" = "https://opencode.ai/config.json";

      # Lokales Qwen als Standardmodell
      model = "local/swift-1.5-27b";

      providers.local = {
        name = "Lokaler llama.cpp-Server";
        package = "@opencode/ai/providers/openai-compatible";

        settings = {
          baseURL = "http://127.0.0.1:8080/v1";
        };

        models."swift-1.5-27b" = {
          name = "Swift 1.5 Qwen3.8-27B (lokal)";
          modelID = "swift-1.5-27b";

          # limit = {
          #   context = 32768;
          #   output = 16384;
          # };

          capabilities = {
            tools = true;
            input = [ "text" ];
            output = [ "text" ];
          };
        };
      };
    };
  };
}
