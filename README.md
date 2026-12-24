# Business Core Platform BOSN

A Dart-only package foundation for shared business-core functionality across
Dart and Flutter applications.

## API Hub: GitHub MCP Server

Connect Antigravity IDE or CLI to GitHub's MCP tools for repository workflows. The hosted server is the simplest option; a local Docker server is available when you need to run the server locally.

### Hosted server (recommended)

In Antigravity, open **MCP Servers → Manage MCP Servers → View raw config** and add the `github` entry to `mcpServers` in your MCP configuration file:

- Windows: `%USERPROFILE%\\.gemini\\config\\mcp_config.json`
- macOS/Linux: `~/.gemini/config/mcp_config.json`

```json
{
  "mcpServers": {
    "github": {
      "serverUrl": "https://api.githubcopilot.com/mcp/",
      "headers": {
        "Authorization": "Bearer YOUR_GITHUB_PAT"
      }
    }
  }
}
```

Replace the placeholder with a valid GitHub token. The Antigravity configuration also accepts `url` in place of `serverUrl`. Use only the permissions needed for your tasks; repository access and organization/user read permissions depend on the tools you enable and the resources you need to access.

**Keep credentials private.** This configuration contains a secret. Do not commit a real token to this repository, share it in chat, or include it in screenshots. Prefer an authentication flow that avoids storing a token in a tracked file. If a token may have been exposed, revoke it and create a replacement.

Restart Antigravity after saving the configuration. In the CLI, start `agy` from your project directory and run `/mcp` to check the connection. Available tools depend on the server and enabled toolsets; examples include repository search, reading files, and creating or updating files.

### Local Docker server (optional)

For local execution with the official image, configure Docker as the MCP server command. The OAuth setup below binds the callback port to loopback only:

```json
{
  "mcpServers": {
    "github": {
      "command": "docker",
      "args": [
        "run",
        "-i",
        "--rm",
        "-p",
        "127.0.0.1:8085:8085",
        "-e",
        "GITHUB_OAUTH_CALLBACK_PORT",
        "ghcr.io/github/github-mcp-server"
      ],
      "env": {
        "GITHUB_OAUTH_CALLBACK_PORT": "8085"
      }
    }
  }
}
```

Docker Desktop (or a compatible Docker installation) must be running and available on `PATH`. The official server can also be configured with a PAT, but OAuth is shown here to avoid putting a token directly in this config. Do not publish the callback port on a public interface.

### Troubleshooting

- **Server does not connect:** Check that the remote URL is exactly `https://api.githubcopilot.com/mcp/` and that the client is using Streamable HTTP, not legacy HTTP+SSE. Confirm you edited Antigravity's global config at `~/.gemini/config/mcp_config.json` (or its Windows equivalent).
- **Server is missing from the MCP list:** Validate the JSON syntax, make sure the entry is nested under `mcpServers`, then reload the MCP configuration or fully restart Antigravity.
- **Authentication fails:** Check that the token is valid, not expired or revoked, and has the minimum permissions required for the requested GitHub resources. Never paste the token into logs or issue reports.
- **Local Docker OAuth does not finish:** Confirm Docker is running, port `8085` is available, and the callback is bound to `127.0.0.1`. Inspect Antigravity's MCP manager connection logs for more detail.
- **Tools connect but cannot access a repository:** Verify the authenticated account has access to that repository and that the token/OAuth grant allows the requested operation.
- **No tools appear:** Review the MCP manager's server errors and enabled toolsets. Antigravity recommends keeping the total enabled tools under 50 for optimal performance.

If the issue persists, collect the client version, whether you use remote or Docker mode, a redacted config (remove all secrets), and the relevant connection-log message. No live MCP configuration or connection log was provided with this README request, so these steps are diagnostic guidance rather than confirmation of a specific failure.

### References

- [GitHub MCP Server](https://github.com/github/github-mcp-server)
- [Antigravity MCP installation guide](https://github.com/github/github-mcp-server/blob/main/docs/installation-guides/install-antigravity.md)
- [Antigravity MCP documentation](https://antigravity.google/docs/mcp)

## Supported platforms

The package declares support for the following pub.dev platforms:

- Android
- iOS
- macOS
- Web

It uses no Flutter SDK dependency or platform-specific APIs, so it can be
consumed by both Dart applications and Flutter applications. Flutter desktop
support is currently declared for macOS; Linux and Windows are not declared.

## Basecamp integration catalog

The package includes `assets/basecamp_integrations.json`, a JSON catalog
generated from the [Basecamp integrations directory data](https://github.com/basecamp/bc-integrations/blob/master/integrations.yml).
The catalog contains category and integration records for applications that
connect to Basecamp.

Catalog data can be linted with the platform-neutral Dart API:

```dart
import 'package:business_core_platform_bosn/business_core_platform_bosn.dart';

final result = lintBasecampCatalogJson(catalogJson);
if (!result.isValid) {
  for (final issue in result.issues) {
    print('${issue.path}: ${issue.message}');
  }
}
```

## Development

```sh
dart pub get
dart analyze
```
