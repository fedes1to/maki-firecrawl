-- Firecrawl-backed web_search + web_fetch tools.
-- Modeled on the official @firecrawl/dsh-firecrawl integration.
-- Reads FIRECRAWL_BASE_URL and FIRECRAWL_API_KEY from the environment
-- (set in ~/.zshrc; defaults to the public Firecrawl API).

local DEFAULT_BASE = "https://api.firecrawl.dev/v2"

local function config()
  local base = maki.uv.os_getenv("FIRECRAWL_BASE_URL") or DEFAULT_BASE
  base = base:gsub("/+$", "")
  return { base = base, key = maki.uv.os_getenv("FIRECRAWL_API_KEY") or "" }
end

local function post(endpoint, payload)
  local cfg = config()
  if cfg.key == "" then
    return nil, "FIRECRAWL_API_KEY is not set"
  end
  local res, err = maki.net.request(cfg.base .. endpoint, {
    method = "POST",
    headers = {
      ["Authorization"] = "Bearer " .. cfg.key,
      ["Content-Type"] = "application/json",
    },
    body = maki.json.encode(payload),
    timeout = 60,
  })
  if err then
    return nil, err
  end
  if res.status < 200 or res.status >= 300 then
    return nil, ("Firecrawl HTTP %d: %s"):format(res.status, res.body)
  end
  local data, derr = maki.json.decode(res.body)
  if not data then
    return nil, "invalid JSON response: " .. tostring(derr)
  end
  return data
end

maki.api.register_tool({
  name = "web_search",
  description = "Search the web via Firecrawl. Returns results with url, title, and snippet.",
  kind = "search",
  permission = "net",
  schema = {
    type = "object",
    properties = {
      query = { type = "string", description = "Search query" },
      limit = { type = "integer", description = "Max results (default 5)" },
    },
    required = { "query" },
  },
  handler = function(input)
    local data, err = post("/search", {
      query = input.query,
      limit = input.limit or 5,
    })
    if not data then
      return { llm_output = "error: " .. tostring(err), is_error = true }
    end
    local d = data.data or {}
    local r = d.results or d
    local web = {}
    if type(r) == "table" then
      if r.web then web = r.web
      elseif r.news then web = r.news
      elseif #r > 0 then web = r end
    end
    if #web == 0 then
      return { llm_output = "No results" }
    end
    local lines = {}
    for i, r in ipairs(web) do
      lines[#lines + 1] = string.format(
        "%d. %s\n   %s\n   %s",
        i,
        r.title or "",
        r.url or "",
        r.description or r.snippet or r.markdown or ""
      )
    end
    return { llm_output = table.concat(lines, "\n\n") }
  end,
})

maki.api.register_tool({
  name = "web_fetch",
  description = "Fetch a URL and return its page content as markdown via Firecrawl (handles JS rendering, PDFs, anti-bot).",
  kind = "read",
  permission = "net",
  schema = {
    type = "object",
    properties = {
      url = { type = "string", description = "URL to fetch" },
    },
    required = { "url" },
  },
  handler = function(input)
    local data, err = post("/scrape", {
      url = input.url,
      formats = { "markdown" },
      onlyMainContent = true,
    })
    if not data then
      return { llm_output = "error: " .. tostring(err), is_error = true }
    end
    local d = data.data or {}
    local meta = d.metadata or {}
    local body = d.markdown or d.html or ""
    local header = string.format(
      "status=%s url=%s",
      tostring(meta.statusCode or "?"),
      tostring(meta.sourceURL or meta.url or input.url)
    )
    return { llm_output = header .. "\n\n" .. body }
  end,
})
