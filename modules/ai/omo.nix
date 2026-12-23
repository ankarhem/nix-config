{ inputs, ... }:
let
  glmFlash = {
    model = "zai/glm-5.3-flash";
    reasoning = "max";
  };

  glm = {
    model = "zai/glm-5.4";
    reasoning = "max";
  };

  opus = "anthropic-subscription/claude-opus-5-6";
  opusMedium = {
    model = opus;
    reasoning = "medium";
  };
  sonnet = "anthropic-subscription/claude-sonnet-5-6";
  deepseek = "opencode-go/deepseek-v4.1-flash";
in
{
  flake.modules.homeManager.omo =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
      # llm-agents' omo-ai tracks npm, where publishing is suspended upstream
      # (code-yeongyu/oh-my-openagent#17310); pull the release binary instead.
      omo-ai = pkgs.local.omo-ai.override { claudeCode = llmAgents.claude-code; };
    in
    {
      home.packages = [ omo-ai ];
      home.file.".omo/agent/AGENTS.md".text = lib.concatMapStringsSep "\n\n" builtins.readFile [
        ./steering/intelligence.md
        ./steering/language.md
        ./steering/github.md
        ./steering/agy.md
      ];

      sops.secrets."mcp_tokens/exa" = { };
      sops.secrets."mcp_tokens/tavily" = { };
      sops.secrets."mcp_tokens/brave" = { };
      sops.templates."websearch.json" = {
        path = "${config.home.homeDirectory}/.omo/websearch.json";
        content = ''
          {
            "strategy": "priority",
            "fallback": true,
            "auto": false,
            "providers": [
              {
                "provider": "z-ai",
                "apiKey": "${config.sops.placeholder."mcp_tokens/glm"}",
                "maxResults": 10
              },
              {
                "provider": "exa",
                "apiKey": "${config.sops.placeholder."mcp_tokens/exa"}",
                "maxResults": 10
              },
              {
                "provider": "tavily",
                "apiKey": "${config.sops.placeholder."mcp_tokens/tavily"}",
                "maxResults": 10
              },
              {
                "provider": "brave",
                "apiKey": "${config.sops.placeholder."mcp_tokens/brave"}",
                "maxResults": 10
              },
              {
                "provider": "duckduckgo-html",
                "maxResults": 10
              }
            ]
          }
        '';
      };
      # Vendored pi-direnv extension (see the file header for provenance);
      # senpi auto-discovers extensions in ~/.omo/agent/extensions/.
      home.file.".omo/agent/extensions/pi-direnv.ts".source = ./omo/pi-direnv.ts;
      home.file.".omo/omo.jsonc" = {
        force = true;
        text = builtins.toJSON {
          "$schema" =
            "https://raw.githubusercontent.com/code-yeongyu/oh-my-openagent/dev/assets/omo.schema.json";
          _migrations = [
            "2026-07-opencode-config-unification"
            "2026-07-codex-config-jsonc"
          ];
          git_master = {
            commit_footer = true;
            include_co_authored_by = true;
          };
          retry = {
            provider.minThroughputTokensPerSecond = 0;
            fallbackChains = {
              ${glm.model} = [
                deepseek
                opus
              ];
              ${glmFlash.model} = [
                deepseek
                opus
              ];
            };
          };
          task.team = {
            max_members = 8;
            max_parallel_members = 4;
            max_wall_clock_minutes = 120;
          };
          # Goal + browser engine live under the [opencode] scope; this is
          # the Native (senpi) edition, so they do not apply here.
          # browser_automation_engine.provider = "agent-browser";
          # goal = {
          #   enabled = true;
          #   default_max_iterations = 25;
          # };
          agents = {
            # Built-in agents
            explore = {
              models = [
                sonnet
                glmFlash
              ];
            };
            librarian = {
              models = [
                sonnet
                glmFlash
              ];
            };
            plan-consultant = {
              models = [
                opus
                glm
              ];
            };
            plan-reviewer = {
              models = [
                opus
                glm
              ];
            };
            # Custom agents
            oracle = {
              models = [
                opus
                glm
              ];
            };
            oracle-free = {
              models = [
                {
                  model = deepseek;
                  reasoning = "max";
                }
              ];
            };
          };
          categories = {
            # Built-in categories
            architect = {
              models = [
                opus
                glm
              ];
            };
            artistry = {
              models = [
                glmFlash
                opusMedium
              ];
            };
            deep-high = {
              models = [
                opus
                glm
              ];
            };
            deep-low = {
              models = [
                opusMedium
                deepseek
                glm
              ];
            };
            quick = {
              models = [
                deepseek
                glmFlash
                opusMedium
              ];
            };
            ultrabrain = {
              models = [
                opus
                deepseek
                glm
              ];
            };
            unspecified-high = {
              models = [
                opus
                deepseek
                glm
              ];
            };
            unspecified-low = {
              models = [
                deepseek
                glmFlash
                opusMedium
              ];
            };
            visual-engineering = {
              models = [
                deepseek
                opusMedium
              ];
            };
            writing = {
              models = [
                glmFlash
                opusMedium
              ];
            };
          };
        };
      };
    };
}
