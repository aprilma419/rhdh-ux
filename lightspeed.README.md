# Developer Lightspeed - DEPRECATED

> **⚠️ This documentation has been moved!**
>
> For the latest Developer Lightspeed setup instructions, please see:
>
> **[developer-lightspeed/README.md](developer-lightspeed/README.md)**
>
> Or visit the official repository:
> https://github.com/redhat-developer/rhdh-local/blob/main/developer-lightspeed/README.md

## Quick Start

Run the setup script from the root of the repository:

```bash
./setup-lightspeed.sh
```

Or use the official start script:

```bash
bash ./developer-lightspeed/scripts/start-lightspeed.sh
```

## What Changed

The Developer Lightspeed setup has been restructured:

- **New location**: All Lightspeed files are now in the `developer-lightspeed/` directory
- **New compose files**: Uses `developer-lightspeed/compose.yaml`, `compose-with-ollama.yaml`, and `compose-with-validation.yaml`
- **New environment variables**: Uses `LLM_SERVER_ID`, `LLM_SERVER_URL`, `LLM_SERVER_TOKEN` (see `default.env`)
- **Interactive setup**: Choose between Ollama or your own model, with or without question validation

For the complete documentation, see [developer-lightspeed/README.md](developer-lightspeed/README.md).
