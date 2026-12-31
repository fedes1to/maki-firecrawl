# maki-firecrawl

Maki plugin providing `web_search` and `web_fetch` tools backed by Firecrawl.

## Install

Copy `firecrawl.lua` into `~/.config/maki/lua/` and add `require("firecrawl")` to `~/.config/maki/init.lua`.

## Configuration

- `FIRECRAWL_API_KEY` — required Firecrawl API key.
- `FIRECRAWL_BASE_URL` — optional base URL (default: `https://api.firecrawl.dev/v2`).

## License

MIT — see `LICENSE`.
