--- Performs additional setup after installation
--- Documentation: https://mise.jdx.dev/tool-plugin-development.html#postinstall-hook
--- @param ctx {rootPath: string, runtimeVersion: string, sdkInfo: table} Context
function PLUGIN:PostInstall(ctx)
    local sdkInfo = ctx.sdkInfo[PLUGIN.name]
    local path = sdkInfo.path

    local binary_name = "ovhcloud"
    if RUNTIME.osType:lower() == "windows" then
        binary_name = binary_name .. ".exe"
    end

    os.execute("mkdir -p " .. path .. "/bin")

    local srcFile = path .. "/" .. binary_name
    local destFile = path .. "/bin/" .. binary_name

    -- Move and make executable (only use chmod on non-Windows)
    if RUNTIME.osType:lower() == "windows" then
        local result = os.execute("mv " .. srcFile .. " " .. destFile)
        if result ~= 0 then
            error("Failed to install " .. PLUGIN.name .. " binary")
        end
    else
        local result = os.execute("mv " .. srcFile .. " " .. destFile .. " && chmod +x " .. destFile)
        if result ~= 0 then
            error("Failed to install " .. PLUGIN.name .. " binary")
        end
    end

    -- Verify installation works
    local testResult
    if RUNTIME.osType:lower() == "windows" then
        testResult = os.execute(destFile .. " version > NUL 2>&1")
    else
        testResult = os.execute(destFile .. " version > /dev/null 2>&1")
    end
    if testResult ~= 0 then
        error(PLUGIN.name .. " installation appears to be broken")
    end
end
