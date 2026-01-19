# MCP (Model Context Protocol) Setup Guide

This guide will help you set up and configure MCP clients to connect to your Red Hat Developer Hub instance.

## Prerequisites

- Red Hat Developer Hub 1.8 or later
- MCP plugins installed (already configured in `configs/dynamic-plugins.yaml`)
- MCP token configured (already set in `.env` file)

## MCP Token

Your MCP token is stored in the `.env` file:
```
MCP_TOKEN=21ab162474b4ff8c96f2935f05e5c7550aaf011af5e68cd2d71568a66cd0799f
```

**Important:** Keep this token secure. If you need to regenerate it, run:
```bash
openssl rand -hex 32
```

## Starting RHDH with MCP Support

1. Make sure your `.env` file exists and contains the `MCP_TOKEN`:
   ```bash
   # If .env doesn't exist, copy from env.sample and add the token
   cp env.sample .env
   # Edit .env and set MCP_TOKEN=your-token-here
   ```

2. Start RHDH:
   ```bash
   docker compose up -d
   # or
   podman compose up -d
   ```

3. Wait for RHDH to fully start and load plugins. You can check the logs:
   ```bash
   docker compose logs -f rhdh
   # or
   podman compose logs -f rhdh
   ```

4. Verify the MCP endpoint is available:
   ```bash
   curl -H "Authorization: Bearer 21ab162474b4ff8c96f2935f05e5c7550aaf011af5e68cd2d71568a66cd0799f" \
        http://localhost:7007/api/mcp-actions/v1
   ```

## Configuring MCP Clients

### Cursor

1. Open Cursor Settings → Tools and MCP → New MCP Server

2. Or manually edit `~/.cursor/mcp.json` (create if it doesn't exist):

   ```json
   {
     "mcpServers": {
       "backstage-actions": {
         "url": "http://localhost:7007/api/mcp-actions/v1",
         "headers": {
           "Authorization": "Bearer 21ab162474b4ff8c96f2935f05e5c7550aaf011af5e68cd2d71568a66cd0799f"
         }
       }
     }
   }
   ```

3. Restart Cursor to load the configuration.

4. You can now ask Cursor questions like:
   - "Fetch the beneficiary-management-api catalog entry"
   - "Find all catalog entries that contain metadata about transactions"
   - "Get the API entity that the 'beneficiary-management-api' component exposes"

### Continue.dev

1. If you have an `agent.yaml` configured for continue.dev, add the following to the bottom:

   ```yaml
   mcpServers:
     - name: backstage-actions
       type: streamable-http
       url: http://localhost:7007/api/mcp-actions/v1
       requestOptions:
         headers:
           Authorization: "Bearer 21ab162474b4ff8c96f2935f05e5c7550aaf011af5e68cd2d71568a66cd0799f"
   ```

2. Restart Continue.dev to load the configuration.

### Claude CLI

Run the following command (replace the token if different):

```bash
claude mcp add backstage_mcp "http://localhost:7007/api/mcp-actions/v1" \
  --transport http \
  -H "Authorization: Bearer 21ab162474b4ff8c96f2935f05e5c7550aaf011af5e68cd2d71568a66cd0799f"
```

Verify it's connected:
```bash
claude mcp list
```

## Available MCP Tools

Once connected, your MCP client will have access to:

1. **Software Catalog MCP Tool** - Query the entire software catalog, including detailed metadata
2. **TechDocs MCP Tool** - Retrieve documentation (TechDocs) associated with catalog entities

## Example Queries

### Query Catalog Entries
- "Fetch beneficiary management API catalog entry"
- "Find all catalog entries that contain metadata about transactions"
- "Get information about the 'beneficiary-management-api' component"

### Query Documentation
- "What percentage of entities in the catalog have documentation?"
- "How does the audio-to-text software template work?"
- "Get documentation for the beneficiary-management-api component"

### Complex Queries
- "Get the API entity that the 'beneficiary-management-api' component exposes (verbose: true), and from that, retrieve the OpenAPI spec. Then using the OpenAPI spec, construct a curl command to add a new beneficiary"

## Troubleshooting

### MCP endpoint not accessible
- Ensure RHDH is running: `docker compose ps` or `podman compose ps`
- Check if plugins loaded successfully: `docker compose logs rhdh | grep -i mcp`
- Verify the token in `.env` matches the one in your MCP client config

### Authentication errors
- Verify the `MCP_TOKEN` in `.env` matches the token in your MCP client configuration
- Check that `backend.auth.externalAccess` is configured in `configs/app-config.local.yaml`

### Plugins not loading
- Check `configs/dynamic-plugins.yaml` has the MCP plugins enabled
- Verify `backend.actions.pluginSources` includes both tools in `configs/app-config.local.yaml`
- Review container logs for plugin installation errors

## Security Notes

- The MCP token provides access to your catalog and documentation. Keep it secure.
- For production deployments, consider:
  - Using environment-specific tokens
  - Implementing token rotation
  - Restricting access to the MCP endpoint via network policies
  - Using HTTPS instead of HTTP

## References

- [MCP in Red Hat Developer Hub Article](https://developers.redhat.com/articles/2025/11/10/mcp-red-hat-developer-hub-chat-your-catalog#)
- [Model Context Protocol Documentation](https://modelcontextprotocol.io/)

