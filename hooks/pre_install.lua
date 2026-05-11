-- Helper function for platform detection
local function get_platform_with_asset()
    -- RUNTIME object is provided by mise/vfox
    -- RUNTIME.osType: "Windows", "Linux", "Darwin"
    -- RUNTIME.archType: "amd64", "386", "arm64", etc.

    local os_name = RUNTIME.osType:lower()
    local arch = RUNTIME.archType

    -- Map to your tool's platform naming convention
    -- Adjust these mappings based on how your tool names its releases
    local platform_map = {
        ["darwin"] = {
            ["amd64"] = "Darwin_x86_64.tar.gz",
            ["arm64"] = "Darwin_arm64.tar.gz",
        },
        ["linux"] = {
            ["amd64"] = "Linux_x86_64.tar.gz",
            ["arm64"] = "Linux_arm64.tar.gz",
            ["386"] = "Linux_i386.tar.gz",
        },
        ["windows"] = {
            ["amd64"] = "Windows_x86_64.zip",
            ["arm64"] = "Windows_arm64.zip",
            ["386"] = "Windows_i386.zip",
        },
    }

    local os_map = platform_map[os_name]
    if os_map then
        return os_map[arch] or "Linux_x86_64.tar.gz" -- fallback
    end

    -- Default fallback
    return "Linux_x86_64.tar.gz"
end

-- Helper function to fetch checksum (if your releases provide checksums)
local function fetch_checksum(version)
    local base_url = "https://github.com/ovh/ovhcloud-cli/releases/download/v" .. version .. "/"
    -- https://github.com/ovh/ovhcloud-cli/releases/download/v0.11.0/ovhcloud-cli_0.11.0_checksums.txt
    local checksum_url = base_url .. "ovhcloud-cli_" .. version .. "_checksums.txt"
    local http = require("http")
    local resp, err = http.get({ url = checksum_url })
    if err ~= nil or resp.status_code ~= 200 then
        return nil -- Checksum not available
    end

    local checksums = {}
    for line in resp.body:gmatch("[^\r\n]+") do
        local sha, file = line:match("^(%w+)%s+(.+)$")
        if sha and file then
            checksums[file] = sha
        end
    end

    local platform_with_asset = get_platform_with_asset()
    local asset_filename = "ovhcloud-cli_" .. platform_with_asset
    return checksums[asset_filename] -- Return the checksum for the specific asset
end

--- Returns download information for a specific version
--- Documentation: https://mise.jdx.dev/tool-plugin-development.html#preinstall-hook
--- @param ctx {version: string, runtimeVersion: string} Context
--- @return table Version and download information
function PLUGIN:PreInstall(ctx)
    local version = ctx.version

    local platform_with_asset = get_platform_with_asset()
    local base_url = "https://github.com/ovh/ovhcloud-cli/releases/download/v" .. version .. "/"
    local url = base_url .. "ovhcloud-cli_" .. platform_with_asset

    local sha256 = fetch_checksum(version)

    return {
        version = version,
        url = url,
        sha256 = sha256, -- Optional but recommended for security
        note = "Downloading ovhcloud-cli " .. version,
    }
end
