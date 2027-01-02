# maki-firecrawl

Maki plugin providing `web_search` and `web_fetch` tools backed by Firecrawl.

## Install

Add to `~/.config/maki/init.lua`:

```lua
maki.pack.add({
  "https://github.com/fedes1to/maki-firecrawl",
})
```

## Configuration

- `FIRECRAWL_API_KEY` — required Firecrawl API key.
- `FIRECRAWL_BASE_URL` — optional base URL (default: `https://api.firecrawl.dev/v2`).

## License

MIT — see `LICENSE`.
